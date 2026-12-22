#!/usr/bin/env bash
# Run from the repository root with "lake env bash audit/verify.sh".
# Adapted from oeis-a403066 audit/verify.sh.
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir -p "$work/ContactDrift"
export LEAN_PATH="$work:${LEAN_PATH:-}"
lean --version

echo "Source scan: no sorry, admit, axiom or native_decide"
if grep -nE '\b(sorry|admit|native_decide)\b|^\s*axiom\s' ContactDrift.lean ContactDrift/*.lean audit/Replay.lean; then
    echo "FAIL: found sorry, admit, axiom or native_decide" >&2
    exit 1
fi

for unit in Basic SqrtBound Grazing WorstCase Average Several FlatWall Corner CurvedApex CurvedGap CurvedStep CurvedB Obstacle; do
    echo "Checking ContactDrift.$unit"
    lean -DwarningAsError=true -o "$work/ContactDrift/$unit.olean" "ContactDrift/$unit.lean"
done
lean -DwarningAsError=true -o "$work/ContactDrift.olean" ContactDrift.lean | tee "$work/check.log"

echo "Axiom check"
n=$(grep -cE "depends on axioms|does not depend on any axioms" "$work/check.log" || true)
[ "$n" -eq 104 ] || { echo "FAIL: expected exactly 104 axiom reports, got $n" >&2; exit 1; }
if grep -F "depends on axioms" "$work/check.log" \
    | grep -vE "depends on axioms: \[(propext|Classical\.choice|Quot\.sound)(, (propext|Classical\.choice|Quot\.sound))*\]$"; then
    echo "FAIL: a theorem depends on a nonstandard axiom" >&2
    exit 1
fi
if grep -F "sorryAx" "$work/check.log"; then
    echo "FAIL: sorryAx" >&2
    exit 1
fi
echo "All $n axiom reports use only propext, Classical.choice, Quot.sound (or no axioms)."

lean --run audit/Replay.lean
