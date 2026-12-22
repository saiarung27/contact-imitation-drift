# Contact-dynamics imitation: first toy results (Dec 18, 2026)

Status: exploratory. Toy 1D system, numpy only, 3-5 seeds. Nothing here is a theorem.

Files: contact_bc.py (systems, expert, smooth learner, BC with chunk length k), grazing_exact.py
(exact-event hard wall), grazing_tap.py (grazing sensitivity on a tap motion), bc_tap.py (BC on the
tap task). Raw outputs: run1.json, grazing_exact_e*.json, grazing_tap_e*.json, bc_tap.json. `grazing_exact.json` is an older three-case run kept as a record. It is not reproduced by `scripts/reproduce.sh`, and no number here depends on it.
Run: `python3 grazing_tap.py 0.5`, `python3 bc_tap.py 5` (timing depends on the machine; about 30 s on 4 cores in the original run).

## 1. In this toy open-loop tap, the measured gain grows at grazing contact
Perturb one action by delta three steps before the hand reaches the wall; record the largest
velocity change after contact, divided by delta.

| delta | 1e-2 | 1e-3 | 1e-4 | 1e-5 |
|---|---|---|---|---|
| grazing, restitution 0.5 | 1.4 | 4.7 | 15 | 45 |
| grazing, plastic (0.0) | 0.81 | 3.0 | 9.7 | 30 |
| clear miss | 0.37 | 0.37 | 0.37 | 0.37 |
| clear hit, margin 1e-4 (0.5) | 1.0 | 3.9 | 3.2 | 3.1 |

Over delta = 1e-2 to 1e-5 in this table, the grazing ratio grows by roughly sqrt(10) per decade,
consistent with a velocity change proportional to delta^(1/2) in this toy model, so that model map
is not Lipschitz at the exact graze. That is the classical grazing-impact singularity (Nordmark
1991; di Bernardo et al. 2008) seen in this setup. It is a sanity check, not new math, and not a
claim that incremental stability fails in every grazing system. Below 1e-6 the ratio
drops back to 0.37 because the tuned amplitude leaves a tiny margin.

Other open-loop observations in the saved exact-event runs: in the clear-hit case the
velocity change per unit delta is 1.5815 with a plastic wall (restitution 0) at every tested
delta from 1e-3 to 1e-8, and with restitution 0.5 the velocity changes range over
0.065-0.088 over the same deltas (`grazing_exact_e0.0.json`, `grazing_exact_e0.5.json`).
An earlier pressing/chatter reading was not saved with a defined measure and is not
reported here.

## 2. Behavior cloning with chunking under contact (closed loop, smooth learner)
Mean over 200 starts of the worst position deviation from the expert, 5 seeds, 20 demos.

| task | k=1 | k=2 | k=5 | k=10 | k=20 |
|---|---|---|---|---|---|
| tap, no wall (amp 1.1x graze) mean | 0.373 | 0.251 | 0.033 | 0.022 | 0.046 |
| tap, hard wall (same amp) mean | 0.406 | 0.183 | 0.040 | 0.043 | 0.055 |
| tap, no wall 95th pct | 0.374 | 0.256 | 0.045 | 0.033 | 0.069 |
| tap, hard wall 95th pct | 0.409 | 0.200 | 0.098 | 0.122 | 0.108 |

Read: in this toy BC setup, the chunked rows have much lower mean deviation than k=1, with or without contact (k=1 is unstable for this smooth learner with or
without a wall, the known Pitfalls effect). With a hard wall the worst 5% of chunked rollouts are
about 2.2x worse than without it at k = 5 and about 3.6x worse at k = 10, but 0.78x at k = 2 and
1.58x at k = 20, so a 2-4x reading holds only for k = 5 and k = 10. The mean does not barely
move at both: with the hard wall it is about 1.22x the no-wall mean at k = 5 (0.040 vs 0.033)
and about 1.96x, roughly double, at k = 10 (0.043 vs 0.022), though both stay far below the
k = 1 means. Contact makes the error heavy-tailed in this toy setup.
Caveats: the coarse simulator used for BC blurs the grazing law below delta about 1e-4; at the
exact grazing amplitude the coarse model barely touches the wall, so the "graze" BC rows in
bc_tap.json equal the no-wall rows and say nothing. The hit-fraction column there is a bug
(always 0 for the hard wall) and should be ignored.

## 3. Working conjecture at the time (superseded Dec 20, 2026)
At the time this suggested replacing EISS by an incremental bound that is linear away from contact
and Hölder-1/2 within a window around each near-grazing contact onset, with compounding per
near-grazing contact event. That conjecture is superseded as stated: the proved statements are about
the abstract recursion under (A), (B), (S) and (I), with (AC) and the spacing threshold for the
mean upper bound, no compounding beyond the uniform bound is claimed only across events separated enough for Theorem 1, the halving
statement is conditional, with c, C, eps > 0, x_0 >= eps for the lower bound and 0 <= x_0 <= eps
for the upper bound, together with its step inequalities at every step (the recursion alone does
not imply them; for |m| >= c > 0, G(m, D) equals D/sqrt|m| only when D <= |m| and equals sqrt(D) when D > |m|, with G(m, D) <= D/sqrt(c) in both cases, and K = 0 gives no square-root term), and
action chunking is open. See CLAIMS.md.

## Next steps
1. Event-accurate vectorized simulator so the BC study resolves the grazing regime.
2. Sweep the contact margin across demos (mix of hit and miss) and test the per-contact-event
   scaling and contact-aligned chunk boundaries.
3. Try to prove the chunking bound for continuous piecewise-affine dynamics first (likely a
   direct extension of Thm 1), then the impact case with a Hölder-1/2 window.
