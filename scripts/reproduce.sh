#!/usr/bin/env bash
# Reproduce the checks and experiments.
#   scripts/reproduce.sh quick   proof checks + tests (seconds)
#   scripts/reproduce.sh full    also reruns the listed core simulators (sim, sim2, sim3 and the sim4 self-test) in a scratch copy and diffs against saved outputs. It does not rerun sim4 experiment A, sim5, sim6, sim7 or sim8.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="${1:-quick}"
case "$MODE" in
  quick|full) ;;
  *) echo "usage: scripts/reproduce.sh [quick|full]" >&2; exit 2 ;;
esac
cd "$ROOT"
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

SCR="$ROOT/scratch"; rm -rf "$SCR"; mkdir -p "$SCR"
cp -r sim sim2 sim3 sim4 "$SCR/"
same() {  # compare JSON payloads numerically, ignoring text before the first '{'
  # Floats are compared within 1e-9 relative: last-digit BLAS differences vary
  # across numpy builds and machines, and exact equality would fail on those
  # alone. Structure, keys, strings and integers must match exactly.
  python3 - "$1" "$2" "${3:-1e-9}" <<'PY'
import json, math, sys
REL = float(sys.argv[3])
def load(f):
    t = open(f).read(); return json.loads(t[t.index('{'):])
def close(a, b):
    if isinstance(a, float) or isinstance(b, float):
        return isinstance(a, (int, float)) and isinstance(b, (int, float)) and math.isclose(a, b, rel_tol=REL, abs_tol=1e-9)
    if isinstance(a, dict):
        # expert_vs_free / free_violation are rounding-level diagnostics amplified
        # tap by tap; their values vary across BLAS builds and are not results.
        return isinstance(b, dict) and a.keys() == b.keys() and all(
            close(a[k], b[k]) for k in a if k not in ("expert_vs_free", "free_violation"))
    if isinstance(a, list):
        return isinstance(b, list) and len(a) == len(b) and all(close(x, y) for x, y in zip(a, b))
    return a == b
a, b = (load(f) for f in sys.argv[1:3])
ok = close(a, b)
print(("SAME  " if ok else "DIFF  ") + sys.argv[2]); sys.exit(0 if ok else 1)
PY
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
# Compare the listed logs as text, removing only printed run times.
same_log() {
  local a b
  a="$(mktemp)"; b="$(mktemp)"
  sed -E 's/done in [0-9]+s/done/; s/, [0-9]+s\)/)/; s/max free violation [0-9.e+-]+/max free violation X/; s/expert vs free [0-9.e+-]+/expert vs free X/' "$1" > "$a"
  sed -E 's/done in [0-9]+s/done/; s/, [0-9]+s\)/)/; s/max free violation [0-9.e+-]+/max free violation X/; s/expert vs free [0-9.e+-]+/expert vs free X/' "$2" > "$b"
  if diff -q "$a" "$b" > /dev/null; then echo "SAME  $2"; rm -f "$a" "$b";
  else echo "DIFF  $2"; diff "$a" "$b" | head -20; rm -f "$a" "$b"; exit 1; fi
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
# BLAS builds, so these two comparisons use 1e-3 relative (see README).
same peg2d_coupling.json "$ROOT/sim3/peg2d_coupling.json" 1e-3
same peg2d_close.json "$ROOT/sim3/peg2d_close.json" 1e-3
same_log coupling.out "$ROOT/sim3/peg2d_coupling.log"
same_log close.out "$ROOT/sim3/peg2d_close.log"
echo "== sim4 (rigid peg, friction) self-tests, ~70 s"
cd "$SCR/sim4"
python3 rigidpeg_selftest.py > selftest.out
diff selftest.out "$ROOT/sim4/rigidpeg_selftest.log" && echo "sim4/rigidpeg_selftest.log reproduced"
echo "Not run here: sim4/expA_close.py both|one (~52 min each), sim5 and sim6 (engine setups), sim7 (robosuite) and sim8 (MuJoCo 3.3.2 slot runs). See README Reproduce and paper Table 1 for what was rerun from a clean copy."
