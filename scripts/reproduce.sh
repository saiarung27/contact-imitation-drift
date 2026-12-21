#!/usr/bin/env bash
# Reproduce the checks and simulation experiments.
#   scripts/reproduce.sh quick   proof checks + sim3 self-tests + unit tests (seconds)
#   scripts/reproduce.sh full    quick, plus reruns the listed core simulators (sim, sim2, sim3 and the sim4 self-test) in a scratch copy and compares them against the saved outputs. It does not rerun sim4 experiment A, sim5, sim6, sim7 or sim8.
# Comparisons: JSON numbers within the stated relative tolerance and 1e-9
# absolute (see same() below); structure, keys and strings exact, and
# booleans must match booleans, but a number stored as an integer on one
# side and as a float on the other is compared by value within those
# tolerances, not required to match in type or exactly.
# The rounding-level sim3 diagnostics expert_vs_free / free_violation are
# checked only against loose bounds, not for equality (see same/same_log).
# The run header prints the commit and whether the working tree is dirty,
# so evidence recorded from a dirty tree cannot be mistaken for evidence
# about the named commit alone. The script refuses to run with
# PYTHONOPTIMIZE set, so assertions in the checks cannot be silently
# disabled by python -O.
set -euo pipefail
if [ -n "${PYTHONOPTIMIZE:-}" ]; then
  echo "error: PYTHONOPTIMIZE is set; unset it so check assertions cannot be disabled" >&2
  exit 2
fi
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-quick}"
case "$MODE" in
  quick|full) ;;
  *) echo "usage: scripts/reproduce.sh [quick|full]" >&2; exit 2 ;;
esac
cd "$ROOT"
# Tie the run to a commit, a clean-or-dirty working tree and an
# environment in the output, so a passing run recorded in LOG.md can be
# checked against what produced it.
echo "== reproduce $MODE"
echo "commit: $(git -C "$ROOT" rev-parse HEAD 2>/dev/null || echo unknown)"
if git -C "$ROOT" rev-parse --is-inside-work-tree > /dev/null 2>&1; then
  # A failed git status must never read as a clean tree: report the state
  # as unknown and refuse to run, so the header cannot certify evidence
  # about a tree whose state was not actually checked.
  if ! status_out="$(git -C "$ROOT" status --porcelain 2>/dev/null)"; then
    echo "working tree: unknown (git status failed)"
    echo "error: git status failed in $ROOT; refusing to run with an unknown working-tree state" >&2
    exit 2
  fi
  if [ -n "$status_out" ]; then
    echo "working tree: dirty"
  else
    echo "working tree: clean"
  fi
else
  echo "working tree: unknown (not a git checkout)"
fi
echo "date: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
python3 -c "import platform, sys; print('python:', sys.version.split()[0], platform.platform())"
python3 -c "import numpy, sympy; print('numpy:', numpy.__version__, 'sympy:', sympy.__version__)" 2>/dev/null || echo "numpy/sympy: not importable"
echo "== proof checks"
(cd proof && python3 symbolic_checks.py && python3 recursion_check.py)
(cd proof && python3 tighten_checks.py | diff - tighten_checks.log && echo "tighten_checks.log reproduced")
echo "== sim3 self-tests"
SELF="$(mktemp -d)"; cp sim3/*.py "$SELF/"
(cd "$SELF" && python3 peg2d_selftest.py > selftest.out && diff selftest.out "$ROOT/sim3/peg2d_selftest.log" && echo "sim3/peg2d_selftest.log reproduced")
rm -r "$SELF"
echo "== tests"
python3 -m pytest -q
[ "$MODE" = "full" ] || exit 0

# Scratch copy in a fresh mktemp directory, removed on exit. Never
# rm -rf a fixed path such as "$ROOT/scratch": that could be the user's
# own directory with their files in it.
SCR="$(mktemp -d "${TMPDIR:-/tmp}/contact-reproduce.XXXXXX")"
trap 'rm -rf "$SCR"' EXIT
cp -r sim sim2 sim3 sim4 "$SCR/"
same() {  # compare JSON payloads numerically; any text before or after the JSON fails
  # Numbers are compared with math.isclose(rel_tol=REL, abs_tol=1e-9): REL
  # is 1e-9 by default (1e-3 for the two sim3 comparisons, see below) and
  # the absolute tolerance is always 1e-9, so values near zero need not
  # agree to 1e-9 relative. Last-digit BLAS differences vary across numpy
  # builds and machines, and exact equality would fail on those alone.
  # Structure, keys and strings must match exactly, and booleans must
  # match booleans (in Python bool is a subclass of int, so True would
  # otherwise compare equal to 1); a number stored as an integer on one
  # side and as a float on the other is compared by value within the
  # tolerances above, not required to match in type or exactly.
  # The sim3 diagnostics expert_vs_free / free_violation are rounding-level
  # quantities amplified tap by tap; they are not compared for equality, but
  # both sides must satisfy loose bounds (0 <= expert_vs_free <= 0.02,
  # |free_violation| <= 1e-12 entrywise; in the log check the printed
  # maximum must satisfy 0 <= max free violation <= 1e-12, and nan/inf
  # fail both checks), so a gross change still fails.
  python3 - "$1" "$2" "${3:-1e-9}" <<'EOF_PY'
import json, math, sys
REL = float(sys.argv[3])
def load(f):
    # The whole file must be one JSON object. Warnings or other text
    # before or after it fail the comparison instead of being skipped,
    # so a run that printed a warning cannot pass as a clean match.
    t = open(f).read().strip()
    if not t.startswith('{'):
        raise ValueError(f"{f}: output does not start with a JSON object")
    def no_duplicates(pairs):
        obj = {}
        for k, v in pairs:
            if k in obj:
                raise ValueError(f"{f}: duplicate key {k!r}")
            obj[k] = v
        return obj
    def no_constant(name):
        raise ValueError(f"{f}: non-finite constant {name}")
    return json.loads(t, object_pairs_hook=no_duplicates,
                      parse_constant=no_constant)
def is_number(x):
    return isinstance(x, (int, float)) and not isinstance(x, bool)
def is_finite_number(x):
    # A literal such as 1e999 parses to inf. Inf on both sides must not
    # compare equal, and a huge integer must not overflow the finite
    # check or the closeness check. Either case fails the comparison.
    if not is_number(x):
        return False
    try:
        return math.isfinite(x)
    except OverflowError:
        return False
def close(a, b):
    if isinstance(a, bool) or isinstance(b, bool):
        return isinstance(a, bool) and isinstance(b, bool) and a == b
    if is_number(a) or is_number(b):
        if not (is_finite_number(a) and is_finite_number(b)):
            return False
        try:
            return math.isclose(a, b, rel_tol=REL, abs_tol=1e-9)
        except OverflowError:
            return False
    if isinstance(a, dict):
        if not (isinstance(b, dict) and a.keys() == b.keys()):
            return False
        for k in a:
            if k == "expert_vs_free":
                if not all(is_finite_number(x) and 0 <= x <= 0.02
                           for x in (a[k], b[k])):
                    return False
            elif k == "free_violation":
                for x in (a[k], b[k]):
                    vals = x if isinstance(x, list) else [x]
                    if not all(is_finite_number(v) and abs(v) <= 1e-12
                               for v in vals):
                        return False
            elif not close(a[k], b[k]):
                return False
        return True
    if isinstance(a, list):
        return isinstance(b, list) and len(a) == len(b) and all(close(x, y) for x, y in zip(a, b))
    return a == b
a, b = (load(f) for f in sys.argv[1:3])
ok = close(a, b)
print(("SAME  " if ok else "DIFF  ") + sys.argv[2]); sys.exit(0 if ok else 1)
EOF_PY
}
echo "== sim (toy, fixed-step)"
cd "$SCR/sim"
rm -f grazing.json grazing_exact_e0.0.json grazing_exact_e0.5.json grazing_tap_e0.0.json grazing_tap_e0.5.json run1.json bc_tap.json
python3 grazing.py > o_grazing; same o_grazing "$ROOT/sim/grazing.json"
for e in 0.0 0.5; do python3 grazing_exact.py $e > o_ge$e; same o_ge$e "$ROOT/sim/grazing_exact_e$e.json"; done
for e in 0.0 0.5; do python3 grazing_tap.py $e > o_gt$e; same o_gt$e "$ROOT/sim/grazing_tap_e$e.json"; cp o_gt$e grazing_tap_e$e.json; done
python3 contact_bc.py 3 > o_run1; same o_run1 "$ROOT/sim/run1.json"
python3 bc_tap.py 5 > o_bctap; same o_bctap "$ROOT/sim/bc_tap.json"
echo "== sim2 (exact events)"
cd "$SCR/sim2"
rm -f e1.json e2.json e3.json margin_map.json
python3 experiments.py e1 > e1.out & p1=$!
python3 experiments.py e2 > e2.out & p2=$!
python3 experiments.py e3 > e3.out & p3=$!
python3 margin_map.py > margin_map.out & p4=$!
wait $p1; wait $p2; wait $p3; wait $p4
for f in e1 e2 e3 margin_map; do same $f.json "$ROOT/sim2/$f.json"; done
# Compare the listed logs as text after removing printed run times and the
# rounding-level sim3 diagnostics (max free violation / expert vs free).
# Those diagnostics are not removed unchecked: both logs' values must first
# satisfy the same loose bounds as in same() above.
same_log() {
  local a b
  # The bounds check must fail the comparison explicitly: do not rely on
  # set -e propagating a failing command inside a function.
  python3 - "$1" "$2" <<'EOF_PY' || return 1
import math, re, sys
# The value pattern must also match nan/inf (either sign, any case) and
# signed or capital-E scientific notation: a value the pattern misses
# would escape the bounds check and could then pass the text diff below
# unchanged on both sides. float() parses nan/inf, and the explicit
# isfinite / sign checks make every such value fail here.
NUM = r"[-+]?(?:nan|inf(?:inity)?|[0-9]*\.?[0-9]+(?:[eE][-+]?[0-9]+)?)"
for f in sys.argv[1:3]:
    t = open(f).read()
    for v in re.findall(r"max free violation (" + NUM + r")", t, re.IGNORECASE):
        x = float(v)
        assert math.isfinite(x) and 0 <= x <= 1e-12, (f, "free violation", v)
    for v in re.findall(r"expert vs free (" + NUM + r")", t, re.IGNORECASE):
        x = float(v)
        assert math.isfinite(x) and 0 <= x <= 0.02, (f, "expert vs free", v)
EOF_PY
  a="$(mktemp)"; b="$(mktemp)"
  # Strip exactly the values the bounds check above validates (same
  # pattern, including nan/inf/signed forms), so nothing unchecked is
  # removed before the diff and nothing checked is left to diff.
  num='[-+]?([Nn][Aa][Nn]|[Ii][Nn][Ff]([Ii][Nn][Ii][Tt][Yy])?|[0-9]*\.?[0-9]+([eE][-+]?[0-9]+)?)'
  sed -E "s/done in [0-9]+s/done/; s/, [0-9]+s\)/)/; s/max free violation $num/max free violation X/; s/expert vs free $num/expert vs free X/" "$1" > "$a"
  sed -E "s/done in [0-9]+s/done/; s/, [0-9]+s\)/)/; s/max free violation $num/max free violation X/; s/expert vs free $num/expert vs free X/" "$2" > "$b"
  if diff -q "$a" "$b" > /dev/null; then echo "SAME  $2"; rm -f "$a" "$b";
  else echo "DIFF  $2"; diff "$a" "$b" | head -20; rm -f "$a" "$b"; return 1; fi
}
for f in e1 e2 e3 margin_map; do same_log $f.out "$ROOT/sim2/$f.log"; done
rm -f fm.json; python3 friction_map.py fm.json > fm.out; same fm.json "$ROOT/sim2/friction_map.json"; same_log fm.out "$ROOT/sim2/friction_map.log"
python3 lemma1_check.py
echo "== sim2 close contacts and the margin-map band diagnosis (~3 min)"
for f in close_coupling close_coupling_underdamped coupling_crosscheck close_contacts close_contacts_underdamped two_walls diag_band; do
  rm -f $f.json
  python3 $f.py > $f.out
  diff -q $f.out "$ROOT/sim2/$f.log" > /dev/null && echo "SAME  sim2/$f.log" || { echo "DIFF  sim2/$f.log"; exit 1; }
  if [ -f "$ROOT/sim2/$f.json" ]; then same $f.json "$ROOT/sim2/$f.json"; fi
done
echo "== sim3 (2D peg-in-hole)"
cd "$SCR/sim3"
rm -f peg2d_coupling.json peg2d_close.json
python3 peg2d_coupling.py > coupling.out & p1=$!
python3 peg2d_close.py > close.out & p2=$!
wait $p1; wait $p2
# sim3 at eps=1e-8 amplifies rounding differences to about 3e-4 relative across
# BLAS builds, so these two comparisons use 1e-3 relative (abs_tol stays 1e-9;
# see README).
same peg2d_coupling.json "$ROOT/sim3/peg2d_coupling.json" 1e-3
same peg2d_close.json "$ROOT/sim3/peg2d_close.json" 1e-3
same_log coupling.out "$ROOT/sim3/peg2d_coupling.log"
same_log close.out "$ROOT/sim3/peg2d_close.log"
echo "== sim4 (rigid peg, friction) self-tests, ~70 s"
cd "$SCR/sim4"
python3 rigidpeg_selftest.py > selftest.out
diff selftest.out "$ROOT/sim4/rigidpeg_selftest.log" && echo "sim4/rigidpeg_selftest.log reproduced"
echo "Not run here: sim4/expA_close.py both|one (~52 min each), sim5 and sim6 (engine setups), sim7 (robosuite) and sim8 (MuJoCo 3.3.2 slot runs). See README Reproduce and paper Table 1 for what was rerun from a clean copy."
