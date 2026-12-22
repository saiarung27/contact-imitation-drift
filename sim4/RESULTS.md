# sim4: rigid tilting peg with Coulomb friction (Dec 18, 2026)

Same chamfered hole and tap protocol as `sim3/`, but the peg is a rigid body that can tilt, and the walls have Coulomb friction.

## Model (`rigidpeg.py`, `setupA.py`)

- Rigid peg (position and tilt angle), exact event times, Newton impacts with restitution E and Coulomb friction mu (stick or slide decided per impact), resting and sliding contact.
- Deviation measured as sqrt(|dp|^2 + (B dtheta)^2), with the angle scaled by the peg half-length B.
- `setupA.py` imports the chamfered-hole geometry and the expert from `../sim3/peg2d.py`. In this repo copy that import path was changed from an absolute working-folder path to a path relative to the file; nothing else was edited.

## Self-tests (`rigidpeg_selftest.py`)

Free flight exact; energy kept at E = 1, mu = 0; stick gives zero contact velocity; slide gives |Pt|/Pn = mu; tuned expert grazes with violation below 1e-16; square-root law with fitted exponent 0.506 (mu = 0) and 0.505 (mu = 0.3). The output saved here (`rigidpeg_selftest.log`) was produced by the repo's clean rerun; the research thread did not save one.

## Experiment A (`expA_close.py`, logs `expA_close_{both,one}.log`)

24 configurations: alternating walls or one wall, mu 0 or 0.3, E 0 or 0.5, tap spacing 0.5, 1.0 or 4.0 s. Exponent of the worst deviation per tap over eps 1e-4 to 1e-8 ("exact grazes"), and of the mean deviation with tap amplitudes spread +-2%.

- **Alternating walls, 0.5 s:** 0.50, 0.25, 0.12, 0.06, 0.03 (all four mu, E combinations within 0.01).
- **Alternating walls, 1.0 s:** 0.51, 0.29 to 0.32, 0.17 to 0.19, 0.10 to 0.13, 0.06 to 0.10. Still shrinking, more slowly than halving.
- **One wall, any spacing, and 4 s spacing:** 0.48 to 0.52 on every tap. No chaining observed in these setups.
- **Average case:** mean-deviation exponent 1.00 to 1.10 in all 24 configurations, close to the linear reading; that is a fitted exponent range, not a proof of exact linearity.
- The fitted exponents with friction and tilt stayed in the ranges above, the same ranges as without them in these 24 configurations. That is not a claim that friction or tilt changed no deviation at all.

**Caveat.** The tuned expert never tilts (maximum 0.00 degrees), so tilt is only excited by the learner's own error. No tight-slot wedging test was run.

## Reproduce

`python3 rigidpeg_selftest.py`; `python3 expA_close.py both` and `python3 expA_close.py one` (each took about 52 minutes on one core). Outputs are written to the current folder, so run in a copy.

On 2026-12-18 both experiment-A runs were repeated from a clean copy of the repo: the json files matched byte for byte and the logs matched except the run times they print.
