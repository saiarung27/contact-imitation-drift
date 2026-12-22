# sim3: 2D chamfered peg-in-hole (Dec 18, 2026)

A check of the 1D results in a 2D insertion task. It adds a check, not new physics (see Limits).

## Model (`peg2d.py`)

- Point peg, unit mass, frictionless, descending at constant speed into a hole with two chamfered walls (5 degrees, V-shaped, narrowing downward).
- PD tracking (KP 40, KD 10) of a reference with lateral taps toward the walls; expert action = reference plus feedback on position and velocity error.
- Exact event times: within each substep the motion is a parabola, so each wall gap is an exact quadratic in time; first crossings are solved for, with a vertex check.
- Newton impacts along the wall normal, restitution E = 0 or 0.5; a resting/sliding rule when the peg stays on a wall. Corners are not modelled (the V apex is far below the region used).
- Because the wall normals are tilted, an impact changes both lateral and vertical velocity.

## Self-tests (`peg2d_selftest.py`, log `peg2d_selftest.log`)

Free step exact (error 0); impulse gives normal velocity -1.0 and tangential 0.7 as expected; tuned expert grazes with violation below 1e-17; square-root law: position change / sqrt(overshoot) is 0.207 at the smallest overshoots and rises to 0.232 at overshoot 9.90e-5, over offsets 1e-10 to 1e-4, with fitted exponent 0.507. The ratio is not constant over that range.

## Bug found and fixed before any result was used

v1 (kept as `peg2d_v1_buggy.py`) could, from rounding of the normal velocity after an impact (-1e-17 instead of 0), report a false hit at the end of a substep and snap the run back onto the wall. That made the average deviation independent of the noise level. v2 handles a run sitting on the wall by the sign of its slope. No v1 numbers are used for the manuscript or CLAIMS results. Historical mentions of the v1 bug and its qualitative effect remain in the repository record, labelled as superseded.

## Coupling from impact to the next margin (`peg2d_coupling.py`)

Tap 2 overshoot per unit tap-1 deviation:

| Walls | 0.5 s | 1.0 s | 4.0 s |
|---|---|---|---|
| Alternating (both walls) | +0.215 | +0.031 | 0.000 |
| Same wall | -0.226 | -0.032 | 0.000 |

Same for E = 0 and 0.5, linear over offsets 1e-8 to 1e-4. Those are the measured coupling signs in this tested setup, negative on the same wall and positive on alternating walls, and the magnitudes match the 1D runs. Proposition 3b is a one-step statement about the learner's own margin; it neither predicts nor is confirmed by these signs, and no multi-event consequence is claimed from it.

## Close contacts (`peg2d_close.py`, five taps, eps 1e-4 to 1e-8)

- **Exact grazes, alternating walls:** exponent of the worst deviation per tap 0.50, 0.25, 0.13, 0.07, 0.04 (0.5 s, E = 0) and 0.50, 0.28, 0.15, 0.08, 0.04 (1.0 s, E = 0); E = 0.5 similar. The fitted exponents roughly halve per tap in this tested setup; that is an observation, not a consequence of Proposition 3b, and the conditional halving proposition does not by itself predict it.
- **Exact grazes, same wall:** 0.498 to 0.515 on every tap. No chaining observed in this setup.
- **4 s spacing, either setup:** 0.498 to 0.515 on every tap.
- **Average case (tap amplitudes spread +-2%):** exponent of the mean deviation 1.00 to 1.13 in every setup; mean dev/eps 0.391 to 3.657 over the full saved table. Linear in exponent.

**Caveat.** With alternating walls, rounding-level error in the expert's tuned grazes is amplified tap by tap in the saved log (expert-versus-free deviation 6.5e-3 at 0.5 s, E = 0, and 1.3e-3 at 1.0 s, E = 0), so the later "exact grazes" are slightly past grazing. The per-tap intermediate values quoted in earlier drafts are not in the saved output and are not claimed here.

## Limits

With a diagonal controller and a 5 degree chamfer, the two axes couple only weakly, so this model is close to the 1D lateral model. Not covered: friction at the walls, peg orientation (a point peg cannot jam or wedge), a non-diagonal controller.

## Reproduce

`python3 peg2d_selftest.py`, `python3 peg2d_coupling.py`, `python3 peg2d_close.py` (the last took 8 minutes on one core). Each writes into the current folder, so run them in a copy. The runs that use random inputs are seeded, including the self-test, whose random input uses default_rng(0); the deterministic sweeps have no random input to seed.

Historical rerun, 2026-12-18, on the code and saved outputs as they then stood: all three were rerun from a clean copy and `peg2d_selftest.log`, `peg2d_coupling.json`/`.log` and `peg2d_close.json` matched exactly; `peg2d_close.log` matched except the run times it prints. That exact-match statement is dated historical evidence, not a claim about the current reproduce script, which compares the sim3 JSON within 1e-3 relative and 1e-9 absolute and checks the rounding-level `expert_vs_free` / `free_violation` diagnostics only against loose bounds (see ../README.md, Reproduce, and ../LOG.md for the latest full-run evidence).
