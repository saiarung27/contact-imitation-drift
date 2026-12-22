# Exact-contact simulator: results (Dec 18, 2026)

Setup: 1D mass under PD control tracking smooth "taps" toward a hard wall at x=1. Wall impacts are
resolved exactly (closed-form parabola per substep, quadratic for crossing time, Newton restitution E,
plastic resting rule). In the seeded exact-event runs below (e1, e2, e3, the margin map, close
contacts, two walls and diag_band) the learner is the expert's next k actions from its current
state + iid N(0, eps^2) per action (controlled policy error, not a trained network); that
description does not cover the friction map, which uses uniform error in [-eps, eps], or
lemma1_check.py, which is a deterministic overshoot sweep with no action noise. Code: exact_sim.py, experiments.py,
margin_map.py, diag_outlier.py. Outputs: e1.json, e2.json, e3.json, margin_map.json.


> **Correction, Dec 18 ~14:30 UTC.** Simulator v1 missed impacts shallower than about 1e-5 (it only checked
> whether the end of each substep was past the wall). Fixed in exact_sim.py (v1 kept as exact_sim_v1_buggy.py,
> its outputs in v1_buggy_outputs/). The sim2 experiments then in this file (e1, e2, e3 and the margin map) were rerun with the fixed simulator; that rerun did not cover the later sim3-sim8 experiments. Conclusions are unchanged; corrected numbers:
> margin-map peak max Dx/eps 1.3, 3.3, 9.7 (E=0) and 1.9, 5.2, 14.9 (E=0.5) at eps 1e-3, 1e-4, 1e-5
> [wrong: these read only the printed every-other margins; see the correction of Dec 18 ~18:30 UTC in section 1];
> e2 mean Dx/eps for N_g = 1..4: 2.00, 2.98, 3.64, 4.10 (E=0), 2.95, 4.49, 5.53, 6.23 (E=0.5), worst Dx/eps 9.8 -> 11.3 (two taps already 11.3)
> and 14.9 -> 17.2 from 1 to 4 taps, final-state summaries nearly unchanged (N_g <= 3 within 1e-10 relative of N_g = 0; at N_g = 4 the mean differs by about 1.7e-6 in Dx/eps units, about 1.3e-5 relative at E=0, k=1, quantiles up to about 1.6e-4 relative); e3, grazing window at eps = 1e-5 and E = 0: mean Dx/eps 2.01 (k = 1), 4.30 (k = 10 fixed),
> 3.32 (k = 10 restart), worst robust velocity deviation/eps 112.5 with or without restart
> (deviation about 1.12e-3). At E = 0.5, same window and eps, the k = 10 mean is 6.42 fixed
> and 4.94 restarted, and the worst robust velocity deviation/eps is 169.9 either way.
> e1 (+-2% margins) unchanged.
> Lemma check (lemma1_check.py): jump/sqrt(h) drifts from 0.088 (E=0) and 0.132 (E=0.5) at h = 1e-9
> (ratio 1.50 = (1+0.5)/(1+0)) to 0.083 and 0.124 at h = 1e-6, so it is not constant over
> h = 1e-9..1e-6; the fitted exponent for h <= 1e-5 is 0.475 against the predicted 0.5. The drift
> is the one-step-after-impact reading moving away from the graze at larger h, as stated in the
> manuscript, Section 8.1.

## Metric fix
Between the two impacts, when one run has bounced and the other has not, the equal-time velocity
difference is about (1+E) times the impact speed. That reading is approximate, because the two
impact speeds and the acceleration over the gap between the impacts also enter. After both runs
have impacted, that term is gone and the remaining velocity difference is the small one the event
bound describes. The between-impacts difference is arbitrarily small for a small impact speed.
It is a timing artifact, not a post-impact deviation. In e1.json, with margins spread over
+-2 percent, the largest equal-time velocity difference over episodes is, at E = 0 and k = 1,
0.236, 0.177, 0.172 and 0.172 at eps = 1e-2, 1e-3, 1e-4 and 1e-5. It is not 0.172 at every eps
or in every run: at E = 0 and k = 10 it reaches 0.246 at eps = 1e-2, and at E = 0.5 it ranges
from 0.382 at k = 10 and eps = 1e-2 down to about 0.258 at the smallest eps values in that file.
Reported metrics: Dx = sup_t |x_l - x_e|, and dv_robust = sup_t |v_l - v_e| skipping steps within one
step of an impact in either run. All numbers below are D/eps.

## 1. Mean vs worst case as eps shrinks (e1, margin_map)
- Away from grazing in these runs (clear miss, or margin much larger than eps), D/eps is roughly constant over the measured eps range: Dx about 0.4, dv about 4.6 (k=1). That is a measured-range reading, not an exact constant.
- Margin map (one tap, margin m = relative amplitude above grazing, 200 seeds per m):
  amplification sits in a measured window around m=0 whose width is not uniformly about 0.1*eps: the stated windows are about |m| < 1e-4 at eps=1e-3, |m| < 3e-5 at eps=1e-4 and |m| < 5e-6 at eps=1e-5. Only those measured windows are claimed.
  Peak max Dx/eps inside the window: E=0: 1.3, 3.6, 11.1; E=0.5: 2.2, 5.6, 16.9 for eps=1e-3,1e-4,1e-5
  [pre-fix v1 numbers, superseded].
  **Correction, Dec 18 ~18:30 UTC (from the full margin_map.json, all 50 margins).** Peak max Dx/eps near grazing
  (|m| <= 3.2e-4): E=0: 1.27, 3.47, 10.18; E=0.5: 2.18, 5.46, 15.52 for eps=1e-3,1e-4,1e-5. That is x2.5-2.9 per
  decade, close to sqrt(10), i.e. worst-case D ~ sqrt(eps) (Holder-1/2), as the grazing square-root law predicts.
  The figures 1.3, 3.3, 9.7 / 1.9, 5.2, 14.9 quoted in the note above came from the printed rows only
  (margin_map.py prints every other margin). The full map also has a second band at m = 5.623e-4 and 1e-3. Only at m = 1e-3 is the absolute
  worst of 200 runs roughly constant over eps = 1e-3, 1e-4, 1e-5, shrinking only slightly (at
  E = 0, from 1.565e-3 to 1.370e-3; max Dx/eps 1.56, 13.91, 137.04 for E=0 and 2.23, 20.75,
  205.40 for E=0.5, mean 3.14 at E=0, eps=1e-5). At m = 5.623e-4 and E=0 the absolute worst is
  1.322e-3, 1.027e-4 and 7.835e-5 at the same eps values, a drop by a factor of about 17, so it is
  not roughly constant there. The control step is 0.05 s and the physics substep is 5 ms; 1e-3 and
  5.623e-4 are margins, not steps. Diagnosed Dec 19 (`diag_band.py`, `diag_band.log`):
  a sampling straddle, not a later graze. At m = 1e-3 the expert's impact falls just after a control-sampling
  instant (step 62); the learner's falls just before it in every run above 1.6 eps (104, 92, 4 of 200 at
  eps = 1e-3, 1e-4, 1e-5), so the policy reads one run before its impact and the other after (impact speed
  0.0516) and the held actions differ by FB_V x 0.0516; that alone predicts 1.24e-3 against 1.37e-3 observed.
  At m = 5.623e-4, eps = 1e-5, both runs impact in step 62 but in adjacent 5 ms physics substeps, where exact_sim
  holds the PD acceleration (velocity enters through KD). Shifting the task by 1 ms relative to the sampling
  grid removes the diagnosed peaks at the diagnosed points (largest Dx/eps outside the grazing window 1.54 at eps=1e-4, 1.14 at eps=1e-5).
- With margins spread uniformly over +-2% (20000 episodes): medians and means stay near their measured values proportional to eps over this range
  (mean Dx/eps 0.40-0.42 for E=0 k=1 across eps=1e-2..1e-5; 0.40-0.58 for E=0.5), while p999 and max grow
  as eps shrinks (max Dx stays ~1.4e-3 for E=0, ~3.2e-3 for E=0.5, set by the episode closest to grazing).
- Reading: in this 1D model, the mean over margins with bounded density is O(eps) as an upper
  bound over the measured range, consistent with Theorem 2 under (A), (B), (S), (I), (AC) and the
  spacing threshold. The abstract worst case is O(sqrt(eps)) as an upper bound for eps <= 1 under
  Theorem 1's spacing condition, and the constant-acceleration graze shows that rate is tight
  there, so no O(eps) worst-case bound holds for that event map. Those are the scoped statements;
  the simulation alone does not prove them.

## 2. Number of grazing touches (e2: 4 taps, N_g inside the grazing window, eps=1e-5)

> **Superseded numbers.** The values in this section are from the earlier run and are kept only as a record. The corrected e2 values are in the correction note at the top of this file: mean Dx/eps for one to four taps is 2.00, 2.98, 3.64 and 4.10 at E = 0, k = 1 and eps = 1e-5, and worst Dx/eps rises from 9.8 to 11.3, with two taps already at 11.3.
- Mean Dx/eps (E=0, k=1) for N_g=0..4: 0.47, 1.99, 3.14, 4.02, 4.69; max 0.84, 11.1, 13.1, 13.1, 13.1.
  E=0.5: mean 0.47, 2.85, 4.65, 6.03, 7.06; max 0.84, 16.8, 20.1, 20.1, 20.1.
- Final-state deviation is nearly identical for every N_g in this superseded run (mean 0.13, max 0.59 at k=1, rounded): each jump decays before the next tap. In the corrected e2.json it is not literally identical: N_g <= 3 agree with N_g = 0 to below 1e-10 relative, while at N_g = 4 the mean differs by about 1.7e-6 in Dx/eps units (about 1.3e-5 relative, E=0, k=1) and quantiles by up to about 1.6e-4 relative.
- Reading (superseded as stated Dec 20, 2026): in this tested setup the worst case does not grow
  with the number of taps. That is not a general no-compounding claim and not domination by the
  largest actual jump; the proved statement bounds every post-event deviation by the uniform bound
  J1 only for events separated enough to satisfy Theorem 1's eps-dependent spacing condition.

## 3. Chunking and restarting chunks at contact (e3, eps=1e-5)

> **Superseded numbers.** The values in this section are from the earlier run and are kept only as a record. The corrected e3 values are in the correction note at the top of this file: in the grazing window at eps = 1e-5 and E = 0, mean Dx/eps is 2.01 for k = 1, 4.30 for fixed k = 10 and 3.32 for restarted k = 10, and the worst robust velocity deviation divided by eps is 112.5 with or without restarting. At E = 0.5 the k = 10 mean is 6.42 fixed and 4.94 restarted, and that worst velocity statistic is 169.9 either way.
- Inside the grazing window, chunks hurt: mean Dx/eps 1.94 (k=1) vs 4.38 (k=10 fixed); max dv 33 vs 131.
- Restarting the chunk right after an impact lowers the mean and p90 by about 20-25% (k=10: mean 4.38 -> 3.45,
  p90 11.6 -> 8.6) but leaves p99 and max velocity deviation unchanged, because the damage is done in the
  open-loop steps before the impact. It does not recover k=1 performance.
- With +-2% margins the difference between fixed and restarted chunks is small.

## 4. Outliers in the bouncy case
Largest E=0.5 outliers at margins ~1% are not primary grazes: the rebound's second impact grazes
(diag_outlier.py: expert 2 impacts, learner 4). So "margin" has to be counted per impact event,
secondary bounces included. Consistent with the per-event picture, not a bug.

## Next proof step (proposed)

> **Superseded as stated (Dec 20, 2026).** This was an early proposal, kept as a record. The proved statements are about the abstract recursion under (A), (B), (S) and (I), with (AC) and the spacing threshold for the average; see CLAIMS.md. Item (c) in particular is not established: action chunking is open, because replacing eps by a chunk constant would need decay, spacing and anti-concentration rechecked inside a chunk.
For a hybrid system with one unilateral constraint, exponentially stable closed loop between impacts,
and per-step action error eps:
(a) worst case: sup deviation <= C sqrt(eps), tight (lower bound from a grazing orbit);
(b) if each impact event's margin has density <= rho near 0, E[sup deviation] <= C eps (1 + N rho sqrt(eps))
    for N events, so expectation-type BC bounds (Zhang et al. ICLR 2026 style) survive contact;
(c) chunking constant grows with k through the open-loop window before an impact.
Start with the 1D wall (Nordmark map + EISS between impacts), then a Lean statement of the 1D sqrt lemma.

## Caveats
1D toy, one wall, scripted expert. Synthetic Gaussian per-action error describes the seeded
exact-event runs in this file (e1, e2, e3, margin map, close contacts, two walls, diag_band);
it is not blanket: the friction map uses uniform error in [-eps, eps] and lemma1_check.py is a
deterministic overshoot sweep with no action noise. "Margin density" is an assumption about the
task distribution that needs checking in real contact tasks. Quick prior-work search for this exact
angle (Dec 18, 2026) found no match; closest is smoothing work (Suh et al. 2022; Li & Chou, arXiv 2602.09368),
which bounds smoothing error for planning, not imitation error.
