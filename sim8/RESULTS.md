# Tight-slot wedging test (MuJoCo 3.3.2, tight solver), Dec 18, 2026

Setup (sim8/mjslot.py): 2D peg (x, z, tilt), half-width 0.15, half-length 0.40, mass 1, no gravity. Slot clearance 5 mm
per side (3% of the peg half-width), 45-degree chamfers of 3 cm, depth 1. PD on x, z (40, 10), compliant wrist (5, 1).
Expert: start 2 cm above the mouth with tilt 8 degrees and offset x0, target x = 0, tilt 0, z descending at 0.4 m/s.
Solver: Newton, elliptic cones, tolerance 1e-14, 1000 iterations, line-search tolerance 1e-10, dt 0.0005, solref 0.002.

1. Jamming [provenance: this item and item 3 rest on the boundary and floor checks (`floor8.py`, `dtcheck.py`, `finescan.py`, `slivers2.py`), which were not rerun in the historical Dec 19, 2026 rerun; no saved output in this repository maps items 1 and 3 to a rerun, unlike item 4's drift output]: with these settings the peg jams at the mouth only at friction 1.0 (none at 0.3 or 0.6). A jammed peg sits
   about 8.5 cm in, tilted about 16 degrees, and stays there 8 s after the target stops moving (creeps 1.7 mm).
2. MuJoCo artifact: with box-box contacts, a 1e-13 change in x0 moved the contact points by the full peg thickness in one
   step (edge lying flat on the chamfer face), giving isolated jam/insert flips at every scale (about 1-2% of points).
   Fixed by switching off box-box contacts and using corner spheres (radius 2e-4) on the peg and on the slot's corners.
3. Outcome map (x0 in +-4 mm): jam below about -2 mm, insert above about -1 mm, and a transition zone about 1 mm wide with
   interleaved jam and insert bands. The bands move when the time step is halved, the contact is softened or noslip is
   turned on, so band positions are not converged. No converged quantitative boundary is claimed
   here; `dtcheck.py` is the named check behind the coarse reading, and it was not rerun in the
   historical Dec 19, 2026 rerun.
4. Drift (drift8.py, 1000 starts, one-step action perturbation of size eps before contact, eps 1e-10 to 1e-2):
   - Outcome flips (jam vs insert): 0 of 1000 for eps <= 1e-6, then 0.4%, 3.2%, 10.2%, 35.3% at 1e-5, 1e-4, 1e-3, 1e-2.
     Each flip changes the depth by about 0.78 (the whole insertion), and the largest deviation is already
     0.783 at eps = 1e-5 (max_over_eps = 78322.878 in drift8_mu1.0_th8.0_T80.json), so the worst case is
     O(1) at each measured eps from 1e-5 to 1e-2, the top of the measured range: exponent 0 over that range. The flip percentages grow sublinearly over the measured range, by
     factors of about 8.0, 3.2 and 3.5 per decade of eps, below the factor of 10 for linear growth.
     A log-log fit of the flip percentages gives exponent 0.634, while the endpoint ratio, using the exact flip fractions 0.004 and 0.353, gives 0.649.
     Their mean contribution still scales roughly like eps^0.63 to eps^0.65, so it is worse than linear.
   - Median deviation divided by eps is about 0.13 only for eps <= 1e-5 in the saved data (0.134 at each eps from 1e-10 to 1e-5); the fitted median slope over the measured eps from 1e-10 to 1e-2 is 1.1.
   - Rattling: historical runs with no saved output in this repository, not rerun, reported about 2% of inserted starts leaving the mouth tilted about 3.7 degrees
     and bouncing between the slot walls about 20 times, with gain growing about 3x per bounce to 1e8 to 1e11, so the deviation would saturate near 1e-3, below the 5 mm clearance per side,
     for eps above about 1e-13. Those rattling numbers are not verified here.
   - Slopes over the measured eps from 1e-10 to 1e-2: mean 0.64, median 1.11, max 0.33. Mean D/eps in the saved data rises from 28 at 1e-2 to 8e4 at 1e-10. No claim that the mean is linear below about 1e-13 with a constant near 1e9 is verified here; that reading came from the historical rattling runs above.
5. Reading: jamming adds outcome flips with an O(1) jump over the measured eps range 1e-5 to 1e-2 (worst case exponent 0 over that range). Over the measured range the flip percentages grow sublinearly in eps, with a fitted exponent of 0.634 and an endpoint exponent of 0.649. Because each flip has size about 0.78, the mean contribution is worse than linear, and no linear-in-eps mean contribution is claimed from these runs. The historical rattling reports, not verified here, described repeated full impacts multiplying sensitivity exponentially in the number of bounces; that would not contradict the averaged theorem as stated, whose constant max(2L, 1) A0 eps is event-independent, but would mean its hypotheses fail for those runs or that L is enormous for this system. No real robot; one geometry, one compliance setting, one friction value that jams.

Files: boundary.py, divergence.py, jumpstep.py and slivers.py (with boundary_mu1.0_th8.0_T80.json, divergence.npy,
slivers_random.npy) were run on the first, box-box version of mjslot.py and document the artifact in item 2; mjslot.py
now holds the corrected version, so rerunning them gives different numbers.

## Notes added in this repository

- **Kept as a record, from the buggy first model:** `boundary.py`, `divergence.py`, `jumpstep.py`, `slivers.py` and their outputs `boundary_mu1.0_th8.0_T80.json`, `divergence.npy`, `slivers_random.npy`. They ran on the box-box contact version of `mjslot.py` that item 2 describes. Do not use their numbers; rerunning them against the current `mjslot.py` gives different results.
- `geomcheck.py` and `probe.py` are small helper checks, kept as produced.
- **Historical rerun Dec 19, 2026 (MuJoCo 3.3.2, numpy 2.5.3, Python 3.13), on the code and saved outputs as they then stood.** `python3 drift8.py 1.0 8.0 -0.004 0.004 1000 80` in a clean copy took 591 s; every array in `drift8_mu1.0_th8.0_T80.npz` is identical and the JSON differs only in `slope_mean` and `slope_median`, by a relative 2e-16 (floating-point rounding in the fit). The boundary and floor checks (`floor8.py`, `dtcheck.py`, `finescan.py`, `slivers2.py`) were not rerun in that historical Dec 19, 2026 rerun, and that rerun is not a claim about the current reproduce script, which does not rerun sim8. The rattling numbers above are historical runs with no saved output in this repository, not rerun and not verified here. Setup: `../requirements-robosuite.txt` (MuJoCo 3.3.2).
