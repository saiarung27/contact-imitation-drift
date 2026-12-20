# Contact-dynamics imitation: first toy results (Dec 18, 2026)

Status: exploratory. Toy 1D system, numpy only, 3-5 seeds. Nothing here is a theorem.

Files: contact_bc.py (systems, expert, smooth learner, BC with chunk length k), grazing_exact.py
(exact-event hard wall), grazing_tap.py (grazing sensitivity on a tap motion), bc_tap.py (BC on the
tap task). Raw outputs: run1.json, grazing_exact_e*.json, grazing_tap_e*.json, bc_tap.json. `grazing_exact.json` is an older three-case run kept as a record. It is not reproduced by `scripts/reproduce.sh`, and no number here depends on it.
Run: `python3 grazing_tap.py 0.5`, `python3 bc_tap.py 5` (about 30 s on 4 cores).

## 1. The stability assumption breaks exactly at grazing contact (open loop)
Perturb one action by delta three steps before the hand reaches the wall; record the largest
velocity change after contact, divided by delta.

| delta | 1e-2 | 1e-3 | 1e-4 | 1e-5 |
|---|---|---|---|---|
| grazing, restitution 0.5 | 1.4 | 4.7 | 15 | 45 |
| grazing, plastic (0.0) | 0.81 | 3.0 | 9.7 | 30 |
| clear miss | 0.37 | 0.37 | 0.37 | 0.37 |
| clear hit, margin 1e-4 (0.5) | 1.0 | 3.9 | 3.2 | 3.1 |

Grazing ratio grows about sqrt(10) per decade: velocity change ~ delta^(1/2), so the open-loop
map is not Lipschitz there. Incremental stability (EISS), which Zhang et al. (arXiv 2507.09061)
Theorem 1 needs, fails at grazing. This reproduces the classical grazing-impact singularity
(Nordmark 1991; di Bernardo et al. 2008). It is a sanity check, not new math. Below 1e-6 the ratio
drops back to 0.37 because the tuned amplitude leaves a tiny margin.

Other open-loop facts: firm pressing with a plastic wall absorbs perturbations completely (gain 0,
matching Zhu & Zhang arXiv 2612.05635, "contact constraints can damp deviations"). Firm pressing
with restitution 0.5 chatters, and velocity changes of 0.07-0.09 appear for any delta down to 1e-8.

## 2. Behavior cloning with chunking under contact (closed loop, smooth learner)
Mean over 200 starts of the worst position deviation from the expert, 5 seeds, 20 demos.

| task | k=1 | k=2 | k=5 | k=10 | k=20 |
|---|---|---|---|---|---|
| tap, no wall (amp 1.1x graze) mean | 0.373 | 0.251 | 0.033 | 0.022 | 0.046 |
| tap, hard wall (same amp) mean | 0.406 | 0.183 | 0.040 | 0.043 | 0.055 |
| tap, no wall 95th pct | 0.374 | 0.256 | 0.045 | 0.034 | 0.069 |
| tap, hard wall 95th pct | 0.409 | 0.200 | 0.098 | 0.122 | 0.109 |

Read: chunking still helps a lot with contact (k=1 is unstable for this smooth learner with or
without a wall, the known Pitfalls effect). But with a hard wall the worst 5% of chunked rollouts
are 2-4x worse than without it, while the mean barely moves. Contact makes the error heavy-tailed.
Caveats: the coarse simulator used for BC blurs the grazing law below delta about 1e-4; at the
exact grazing amplitude the coarse model barely touches the wall, so the "graze" BC rows in
bc_tap.json equal the no-wall rows and say nothing. The hit-fraction column there is a bug
(always 0 for the hard wall) and should be ignored.

## 3. Working conjecture (my reasoning, unproven)
Replace EISS by an incremental bound that is linear away from contact and Hölder-1/2 within a
window around each near-grazing contact onset. Then the chunked imitation gap should compound per
near-grazing contact event, roughly eps -> eps^(1/2) per event, instead of per step, and chunk
boundaries placed at contact onsets (closing the loop right after contact) should beat fixed-length
chunks. Both statements are testable in this toy before any proof.

## Next steps
1. Event-accurate vectorized simulator so the BC study resolves the grazing regime.
2. Sweep the contact margin across demos (mix of hit and miss) and test the per-contact-event
   scaling and contact-aligned chunk boundaries.
3. Try to prove the chunking bound for continuous piecewise-affine dynamics first (likely a
   direct extension of Thm 1), then the impact case with a Hölder-1/2 window.
