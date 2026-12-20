# sim3: 2D chamfered peg-in-hole (Dec 18, 2026)

A check of the 1D results in a 2D insertion task. It adds a check, not new physics (see Limits).

## Model (`peg2d.py`)

- Point peg, unit mass, frictionless, descending at constant speed into a hole with two chamfered walls (5 degrees, V-shaped, narrowing downward).
- PD tracking (KP 40, KD 10) of a reference with lateral taps toward the walls; expert action = reference plus feedback on position and velocity error.
- Exact event times: within each substep the motion is a parabola, so each wall gap is an exact quadratic in time; first crossings are solved for, with a vertex check.
- Newton impacts along the wall normal, restitution E = 0 or 0.5; a resting/sliding rule when the peg stays on a wall. Corners are not modelled (the V apex is far below the region used).
- Because the wall normals are tilted, an impact changes both lateral and vertical velocity.

## Self-tests (`peg2d_selftest.py`, log `peg2d_selftest.log`)

Free step exact (error 0); impulse gives normal velocity -1.0 and tangential 0.7 as expected; tuned expert grazes with violation below 1e-17; square-root law: position change / sqrt(overshoot) = 0.207 over overshoots 1e-10 to 1e-4, fitted exponent 0.507.

## Bug found and fixed before any result was used

v1 (kept as `peg2d_v1_buggy.py`) could, from rounding of the normal velocity after an impact (-1e-17 instead of 0), report a false hit at the end of a substep and snap the run back onto the wall. That made the average deviation independent of the noise level. v2 handles a run sitting on the wall by the sign of its slope. No v1 numbers are used anywhere.

## Coupling from impact to the next margin (`peg2d_coupling.py`)

Tap 2 overshoot per unit tap-1 deviation:

| Walls | 0.5 s | 1.0 s | 4.0 s |
|---|---|---|---|
| Alternating (both walls) | +0.215 | +0.031 | 0.000 |
| Same wall | -0.226 | -0.032 | 0.000 |

Same for E = 0 and 0.5, linear over offsets 1e-8 to 1e-4. Those are the measured coupling signs in this tested setup, negative on the same wall and positive on alternating walls, and the magnitudes match the 1D runs. Proposition 3b is a one-step statement about the learner's own margin; it neither predicts nor is confirmed by these signs, and no multi-event consequence is claimed from it.

## Close contacts (`peg2d_close.py`, five taps, eps 1e-4 to 1e-8)

- **Exact grazes, alternating walls:** exponent of the worst deviation per tap 0.50, 0.25, 0.13, 0.07, 0.04 (0.5 s, E = 0) and 0.50, 0.28, 0.15, 0.08, 0.04 (1.0 s, E = 0); E = 0.5 similar. The exponent halves per tap, as predicted.
- **Exact grazes, same wall:** 0.50 to 0.51 on every tap. No chaining.
- **4 s spacing, either setup:** 0.50 to 0.51 on every tap.
- **Average case (tap amplitudes spread +-2%):** exponent of the mean deviation 1.00 to 1.13 in every setup; mean dev/eps 0.4 to 1.7. Linear.

**Caveat.** With alternating walls at 0.5 s and 1.0 s, rounding error in the expert's tuned grazes (about 1e-16) itself grows tap by tap (expert-with-walls minus free run: 5e-9, 2e-5, 8e-4, 7e-3 at 0.5 s), so the later "exact grazes" are slightly past grazing. That is the chaining effect acting on rounding error. Single-wall experts stay within 1e-8 of the free run.

## Limits

With a diagonal controller and a 5 degree chamfer, the two axes couple only weakly, so this model is close to the 1D lateral model. Not covered: friction at the walls, peg orientation (a point peg cannot jam or wedge), a non-diagonal controller.

## Reproduce

`python3 peg2d_selftest.py`, `python3 peg2d_coupling.py`, `python3 peg2d_close.py` (the last took 8 minutes on one core). Each writes into the current folder, so run them in a copy. All runs are seeded.

On 2026-12-18 all three were rerun from a clean copy: `peg2d_selftest.log`, `peg2d_coupling.json`/`.log` and `peg2d_close.json` matched exactly; `peg2d_close.log` matched except the run times it prints.
