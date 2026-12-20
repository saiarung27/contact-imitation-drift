# contact-imitation-drift

## Behavior cloning under impacts: square-root worst case, linear average, and when contacts chain

How far does an imitation-learned robot policy drift from its expert when the task involves contact (impacts with walls and objects)? This repository holds the problem statement, the prior-work clearance, proof drafts, the simulators (own exact-event models, MuJoCo, Drake, and a learned policy in robosuite) and every result produced so far, with the corrections made along the way.

**Status (2026-12-19): version 1.0.0 of the preprint in [paper/](paper/) was posted on Zenodo on December 19, 2026 and withdrawn the same day. Its DOI 10.5281/zenodo.25436185 (concept DOI 10.5281/zenodo.25436184) now resolves to a tombstone and should not be cited. This repository contains a corrected manuscript, version 1.0.1, which is not published.** The abstract-recursion results, the flat-wall event map, the curved-wall event bounds and the corner results are checked in Lean 4 under the hypotheses in their formal statements. The chunking constant and the sampling-straddle reduction are hand arguments. Proposition 3b is a one-step algebraic statement about the learner's own margin, and no multi-event no-chaining consequence is claimed from its sign alone, because the expert can take the larger kick. Several contacts use a summed event-bound hypothesis. For two orthogonal same-step walls Lean proves only that the velocity terms add, with separate apex deviations; no composition into the summed state bound is proved, and general non-positive coupling is not proved either. Curved-wall bounds are not composed with the abstract recursion in Lean. Nothing here is peer reviewed. Everything is simulation: no real robot was used. Prior-work clearance (Checks 1-11): Google Scholar, arXiv and the web were rerun on 2026-12-19, and Semantic Scholar and OpenAlex were checked on 2026-12-18. Verdict CLEAN at index level, see CLEARANCE.md. Read [CLAIMS.md](CLAIMS.md) before quoting any result.

## The problem

Recent theory explains why behavior cloning compounds error and why action chunking or noise injection fixes it, but only for smooth or incrementally stable dynamics. Contact breaks those assumptions, and contact-rich manipulation is where imitation policies fail in practice. Two groups point at this gap:

- Block, Jadbabaie, Pfrommer, Simchowitz, Tedrake, NeurIPS 2023 ([arXiv 2307.14619](https://arxiv.org/abs/2307.14619)), Sec. 3.4 (limitations): stabilizing systems with contact dynamics is an outstanding challenge, and a stability approach that extends to non-smooth systems is future work. (An earlier version of this README quoted their Discussion on "discontinuities (or even non-smoothness)"; that sentence could not be found in arXiv v5 on 2026-12-19, so the quote was removed.)
- Zhang, Pfrommer, Pan, Matni, Simchowitz, ICLR 2026 ([arXiv 2507.09061](https://arxiv.org/abs/2507.09061)), Sec. 7: they believe their results extend to piecewise notions and leave a sharp characterization of the role of smoothness as open.

Full statement, setting and what counts as an answer: [PROBLEM.md](PROBLEM.md).

## What we found so far (see CLAIMS.md for evidence and caveats)

For a robot whose closed loop is exponentially stable between impacts, with per-step action error of size eps:

1. **Worst case is order sqrt(eps), and that is tight**, when contact events are spaced at least about log(1/eps)/(2 log(1/rho)) steps apart and no impact falls within O(D) of a sampling instant of a feedback loop that reads velocity (sampling straddles, item 12 below). A single grazing touch forces it, for any chunk size.
2. **In the abstract recursion, at a fixed spacing, adversarially chosen exact-graze margins keep the worst case from shrinking at all** after about log2 log(1/eps) events (Proposition 1b). Whether a physical geometry realizes those margins is separate.
3. **The average stays order eps** at a fixed, eps-independent spacing that also satisfies rho^(tau-1)(rhobar + K kappa) <= 1/2, if each contact's margin has a bounded density given the incoming deviation (assumption AC; holds when part of the contact geometry is unseen by the policy, can fail for vision policies whose error correlates with geometry). Fixed spacing alone is not enough.
4. **Contacts separated enough to satisfy the eps-dependent worst-case spacing condition do not compound** beyond the uniform post-event bound J1. That is a uniform bound, not domination by the largest actual jump. This is not a claim about every fixed spacing.
5. **One-step sign statement:** Proposition 3b compares two expressions for the learner's next margin. With non-positive coupling, the learner's own square-root term does not enter that margin. The statement does not compare the learner's kick with the expert's, and the deviation depends on the difference between those kicks. An expert margin of order sqrt(eps) with a learner margin tuned to zero gives an expert kick of order eps^(1/4), so negative coupling alone does not keep the worst case at O(sqrt(eps)). The simulations use exact expert grazes and learner overshoots. In that tested case, one wall with overdamped control does not chain (fitted exponents per tap from 0.499 to 0.540), while two opposite walls with close spacing halve the exponent per tap (0.50, 0.28, 0.13, 0.06, 0.01 against 0.5, 0.25, 0.125, 0.0625, 0.031). The 2D peg-in-hole check (`sim3/`) gives coupling +0.215 for alternating walls and -0.226 for the same wall at 0.5 s, exponents of 0.50, 0.25, 0.13, 0.07 and 0.04 with alternating walls, and 0.50 to 0.51 on every tap with one wall. Averages are linear in every setup.
6. **Chunks hurt at a graze.** Restarting the chunk right after impact trims the mean and p90 by 20-25%. The worst velocity deviation divided by eps is unchanged at 112.5, so that velocity statistic does not improve.
7. **Several frictionless contacts**: the abstract theorems extend when the summed event bound is assumed. The average case also needs anti-concentration for each margin, a density for each corner gap, event spacing, and rho^(tau-1)L <= 1/2 with the corner terms included in L. Each flat-wall term is proved. For two orthogonal walls in one step, Lean proves that the velocity terms add, with a separate apex deviation for each wall; composing them into the summed state bound is not proved. The summed bound is not proved for general non-positive same-step coupling either, and positive coupling gives an H^(1/4) term. Curved-wall event bounds are proved under explicit differentiability, Lipschitz, curvature (a_L > 0), speed, window and staying-in-region conditions, with no Lean composition theorem into the abstract recursion. **Corners**: worst case O(1) (explicit wedge), corner jump at most 2|v|, average linear under the corner density and spacing threshold. **Friction**: one 1D stick-slip simulation shows no square-root effect; no theorem.
8. **A rigid tilting peg with Coulomb friction** (`sim4/`, 24 configurations) shows the same pattern as 1D and 2D: friction (mu 0.3) and tilt changed nothing measurable.
9. **Soft contact in real engines caps the effect rather than removing it.** Drake (`sim6/`): deviation ~ h^1.5 for grazes shallower than a/k, then, in the stiff setting k = 1e8, an intermediate square-root range with local slope 0.50 to 0.55, rising to about 0.71 to 0.74 at the largest margins tried. Those slope ranges are not claimed at k = 1e6 or 1e4. Here a is the acceleration away from the wall and k is the contact stiffness per unit mass. MuJoCo (`sim5/`): exactly zero force below a depth close to a/k, then the same h^1.5 onset and, at k = 1e8, the same intermediate square-root range. The velocity jump is of order sqrt(a h); propagated over a time tau it gives D of order tau sqrt(a h). At the crossover h ~ a/k, D is of order tau a/sqrt(k), so with eps of order h the gain D/eps is of order tau sqrt(k) and a cancels.
10. **A learned chunked policy in robosuite NutAssemblySquare** (`sim7/`, simulation only): with tight solver settings the typical window is linear (slope of the median 1.01). Separately, 18% of windows have D/eps > 1 at eps 1e-6, rising to 40% at 3e-5 and 0% at 1e-2; and jumps of about 10 to 100 micrometres appear nearly independently of eps. Those are different statistics, not one claim about the same windows. The worst case is worse than square root (slope of the max 0.46) and the mean is not linear (0.52). This fits chained, closely spaced contacts, but **the cause of the jumps is not explained**. Robosuite's default solver settings add a numerical floor that dominates small perturbations (largest D/eps 560 at eps 1e-6 over 40 windows; mean 55.4, median 0.046, so 560 is a maximum, not a typical value). **The diffusion policy trained here failed all 30 evaluation runs**, so only the chunked MLP was measured.
11. **A tight slot that jams** (`sim8/`, MuJoCo, 5 mm clearance, friction 1.0, the only tested value that jams): jam-or-insert flips are absent for eps up to 1e-6, then appear in 0.4%, 3.2%, 10% and 35% of 1000 starts at eps 1e-5 to 1e-2. Each flip moves the peg by about 0.78, so the worst case does not shrink with eps (exponent 0). The flip percentages grow sublinearly, by factors of about 8.0, 3.2 and 3.5 per decade of eps against a factor of 10 for linear growth. Their mean contribution is still worse than linear, scaling roughly like eps^0.65 over the measured range because each flip moves the peg by about 0.78. The median stays linear. About 2% of inserted starts (not all starts) rattle between the walls about 20 times, with the sensitivity growing about 3x per bounce (to 1e8 to 1e11), so for those runs the deviation reaches the clearance scale for any eps above about 1e-13. The interleaved jam and insert bands near the boundary move with the time step and contact softness, so their positions are not converged.

12. **Sampling straddles.** When a sampling instant of a loop that reads velocity falls between the expert's and learner's impacts, the held inputs differ by feedback gain times impact speed: worst case O(1), average linear if the impact phase has a density and the corner spacing threshold holds (hand reduction to the corner term, shown in the 1D model). This is why finding 1 needs impacts away from sampling instants.

### What is credited to prior work, not claimed

- The square-root jump at a grazing impact: Nordmark (1991); di Bernardo, Budd, Champneys & Kowalczyk (2008), discontinuity mappings. Many-DOF version: Fredriksson & Nordmark (1997).
- sqrt(eps)-sized responses to noise near grazing: Simpson, Hogan & Kuske ([arXiv 1207.2703](https://arxiv.org/abs/1207.2703)); Simpson & Kuske ([arXiv 1502.02724](https://arxiv.org/abs/1502.02724)).
- Propagation of the square-root term through later impact iterates: Simpson & Ghosh ([arXiv 2602.22797](https://arxiv.org/abs/2602.22797)); Ghosh & Simpson ([arXiv 2510.16218](https://arxiv.org/abs/2510.16218)).
- Anti-concentration ("directional smoothness") to tame discontinuities in learning, and the corner technique: Block, Simchowitz & Tedrake ([arXiv 2301.11187](https://arxiv.org/abs/2301.11187)).

The new part, as far as the clearance found, is the imitation-learning statement: the tight worst case and its spacing condition, the linear average under per-event anti-concentration and the spacing threshold, no compounding across events separated enough for the worst-case condition, the one-step sign statement, with no multi-event consequence claimed from the sign alone, and the chunking constant (hand argument). Details and queries: [CLEARANCE.md](CLEARANCE.md).

### Open gaps

- **Only partly machine-checked.** Lean checks the abstract recursion, flat-wall and curved-wall event bounds and corner results under their formal hypotheses. Not checked in Lean: physical realization of Proposition 1b margins, the chunking constant, any multi-event consequence of the one-step sign statement, the sampling-straddle reduction, friction, assumption AC on real data, and composition of curved-wall event bounds with the abstract recursion.
- **Sampling straddles.** In a sampled-data loop that reads velocity, an impact that falls between the learner's and the expert's sampling instants makes the controller read one run before its impact and the other after. The jump is then of the order of the feedback gain times the impact speed, not sqrt(eps): the worst case is O(1), as at a corner, and the average stays linear when the impact phase has a density and the corner spacing threshold holds (Lean's `theorem2_multi` corner term; the reduction is a hand argument). Found by diagnosing the m = 1e-3 band of the 1D margin map (`sim2/diag_band.py`); the square-root worst case of Theorem 1 holds only away from such straddles.
- **No real robot.** Every result is simulation. The one learned policy is a small chunked MLP (no transformer or CVAE) trained on 173 scripted demonstrations, 50% success; the diffusion policy never succeeded.
- **The robosuite jumps are unexplained.** One examined jump is a 1e-5 m slip of the nut in the grasp within one control step; MuJoCo's multiccd flag did not remove it. Which contact event causes each jump was not isolated.
- **Toy models.** 1D wall, 2D point peg and a rigid tilting peg in a chamfered hole, scripted expert, Gaussian action error. The 2D model is close to the 1D one (diagonal controller, 5 degree chamfer couples the axes weakly), so it confirms the 1D results rather than adding new physics; a point peg cannot jam or wedge. In the rigid-peg runs the expert never tilts, so tilt comes only from the learner's error.
- **Clearance is index-level.** Titles and abstracts (CLEARANCE.md, checks 1-11). Check 11 reran Google Scholar, arXiv and the web on 2026-12-19, including the sampling-straddle claim; Semantic Scholar and OpenAlex were checked on 2026-12-18. Indexes lag by weeks, so a posting in the last few weeks could be missed. Scoop risk is high: the posing groups say they expect the extension.
- **Rattling has no bound.** No bound on the number of bounces or the growth per bounce is claimed, and the jam-or-insert band positions in `sim8/` are not converged.
- **Not covered:** jamming in a rigid Coulomb model (non-unique), other slot geometries and compliances, a non-diagonal controller, chaining isolated in robosuite, lift-off from persistent contact, Zeno chatter, single wall under a lightly damped (ringing) controller (sign unresolved), checking assumption AC on real manipulation data.

## Lean formalization

Lean 4.19.0 with mathlib `v4.19.0` (commit `c44e0c8`), pinned in [lean-toolchain](lean-toolchain) and [lake-manifest.json](lake-manifest.json), the same pins as [oeis-a403066](https://github.com/saiarung27/oeis-a403066). Source in [ContactDrift/](ContactDrift/); the entry point [ContactDrift.lean](ContactDrift.lean) prints every main statement and its axioms.

| Hand proof ([PROOF_1D.md](proof/PROOF_1D.md)) | Lean theorem | File |
|---|---|---|
| Lemma 1: velocity and position jump at a grazing impact (constant acceleration), with the hybrid run checked against Newton's law and the wall | `Grazing.jump_v`, `Grazing.jump_x`, `Grazing.vHit_tImpact`, `Grazing.xHit_nonpos` | [Grazing.lean](ContactDrift/Grazing.lean) |
| Theorem 1, lower bound: a graze is not Lipschitz | `Grazing.grazing_not_lipschitz`, `Grazing.outgoing_ge` | [Grazing.lean](ContactDrift/Grazing.lean) |
| Lemma 1 + Lemma 2 give the square-root term of (B), with K = 2 (1+E) sqrt(2a) | `Grazing.event_bound` | [Grazing.lean](ContactDrift/Grazing.lean) |
| Lemma 2 | `lemma2` | [SqrtBound.lean](ContactDrift/SqrtBound.lean) |
| Theorem 1, upper bound, and its order sqrt(eps) | `theorem1`, `theorem1_sqrt` | [WorstCase.lean](ContactDrift/WorstCase.lean) |
| Spacing condition of Theorem 1 (about log(1/eps)/(2 log(1/rho)) steps) | `spacing_of_log`, `spacing_of_sqrt`, `log_div_sqrt` | [WorstCase.lean](ContactDrift/WorstCase.lean) |
| Proposition 1b (abstract recursion only; physical margin realization not proved): at a fixed spacing the worst case reaches an eps-independent level after about log2 log2(1/eps) events | `prop1b`, `prop1b_not_vanishing` | [WorstCase.lean](ContactDrift/WorstCase.lean) |
| Proposition 3: close events halve the Holder exponent (lower and upper bound) | `halving_lower`, `halving_upper` | [WorstCase.lean](ContactDrift/WorstCase.lean) |
| Proposition 3b: sign of the impact-to-next-margin coupling (one-step statement) | `prop3b_nonpos`, `prop3b_pos` | [WorstCase.lean](ContactDrift/WorstCase.lean) |
| Theorem 2, key bound E[G(m, D) given D] <= kappa D | `integral_G_le`, `lintegral_G_le_kappa` | [Average.lean](ContactDrift/Average.lean) |
| Theorem 2 | `theorem2` | [Average.lean](ContactDrift/Average.lean) |
| Corollary: imitation gap O(T eps) | `imitation_gap` | [Average.lean](ContactDrift/Average.lean) |
| Theorem 1G ([PROOF_GENERAL.md](proof/PROOF_GENERAL.md)): several frictionless contacts per step under the summed event-bound hypothesis (for orthogonal same-step walls the velocity terms add with separate apex deviations; the summed state bound is not composed) | `theorem1_multi` | [Several.lean](ContactDrift/Several.lean) |
| Theorem 2G with corners (Proposition 4, average case): several contacts plus corner jumps under the summed-bound hypothesis, densities, and rho^(tau-1)L <= 1/2 | `theorem2_multi`, corner bound `measure_abs_le_le`, `lintegral_cornerJump_le` | [Several.lean](ContactDrift/Several.lean) |
| n-D grazing map, flat wall, constant acceleration, any dimension: hybrid run checked (first contact, Newton's law, derivatives, stays admissible), exact outgoing state, event bound for two different states (velocity and position), Lipschitz inputs | `FlatWall.inner_qF_tImpact`, `FlatWall.vH_tImpact`, `FlatWall.inner_qH_nonpos`, `FlatWall.qH_eq_qOut`, `FlatWall.event_bound_v`, `FlatWall.event_bound_q`, `FlatWall.apexHeight_lipschitz` | [FlatWall.lean](ContactDrift/FlatWall.lean) |
| Two walls grazed in one step: exact change of wall 2's apex height after the wall-1 impact; terms add for orthogonal normals; not even order sqrt when the coupling is positive | `FlatWall.wall2_after_wall1`, `FlatWall.two_walls_add`, `FlatWall.event_bound_two_orthogonal`, `FlatWall.wall2_not_sqrt`, `FlatWall.coupling_sign` | [FlatWall.lean](ContactDrift/FlatWall.lean) |
| Corner jump bound J_c <= 2 abs(v) for any impact order and number; exact effect of swapping two impacts (zero iff orthogonal normals) | `FlatWall.corner_jump_le`, `FlatWall.newton_comm`, `FlatWall.norm_newton_comm_le` | [FlatWall.lean](ContactDrift/FlatWall.lean) |
| Proposition 4, worst case O(1): explicit 135 degree wedge, two runs 2 eta apart, velocities (-1/2, 1/2) apart afterwards for every eta | `Corner.corner_O1` and the run checks `runA_*`, `runB_*` | [Corner.lean](ContactDrift/Corner.lean) |
| Curved walls, part 1: a graze seen backwards from its apex, curvature in [a_L, a_U]; two runs: impact times and speeds differ by at most K abs(sqrt H1 - sqrt H2) + C e | `Curved.ApexRun.impact_time_compare`, `Curved.ApexRun.impact_speed_compare`, `Curved.ApexRun.sqrt_h_gap` | [CurvedApex.lean](ContactDrift/CurvedApex.lean) |
| Curved walls, part 2: along a trajectory the impact exists and is the first contact; apex times within e1 / a_L; trajectory-level comparison | `Curved.Gap.impact_exists`, `Curved.Gap.first_contact`, `Curved.Gap.apex_time_compare`, `Curved.Gap.impact_compare` | [CurvedGap.lean](ContactDrift/CurvedGap.lean) |
| Curved walls, part 3: Gronwall drift, Newton impact map in any metric (g1(R z) = -E g1(z)), no second contact, step-map event bound when both runs impact and when one does | `Curved.Setting.drift`, `Curved.Setting.g₁_reset`, `Curved.Setting.no_second_contact`, `Curved.Setting.event_bound`, `Curved.Setting.event_bound_one` | [CurvedStep.lean](ContactDrift/CurvedStep.lean) |
| Curved walls, part 4, with a G term: with gap curvature >= a_L >= 0 each apex is the maximum of its run's gap; if g is L_g-Lipschitz on U the apex heights differ by at most L_g delta', so abs(sqrt H1 - sqrt H2) <= 2 G(m, L_g delta') and both curved event bounds hold with that term in place of the square-root gap. Composing those bounds into the abstract recursion is a separate modelling step | `Curved.Gap.le_apex_all`, `Curved.Setting.apex_height_compare`, `Curved.Setting.apex_sqrt_compare`, `Curved.Setting.event_bound_B`, `Curved.Setting.event_bound_one_B` | [CurvedB.lean](ContactDrift/CurvedB.lean) |
| A curved instance: straight-line motion past a round obstacle in any dimension satisfies all the conditions, including the Lipschitz gap (L_g = 2Q) | `Curved.Obstacle.setting`, `Curved.Obstacle.setting_g_lip` | [Obstacle.lean](ContactDrift/Obstacle.lean) |

**What the formal statements assume.** Theorems 1 and 2 and Propositions 1b, 3 and 3b are stated for the abstract recursion (A), (B), (S) of PROOF_1D.md Section 3, with the positivity, measurability and window hypotheses in the formal statements, with event steps a fixed set and margins arbitrary. Assumption (AC) is stated as a conditional law: the joint law of (incoming deviation, margin) is the deviation's law composed with a Markov kernel whose every measure has density at most p >= 0 on [-M, M] with M > 0; corner gaps likewise need p_k >= 0 and S_k > 0. Means are lower Lebesgue integrals, so no integrability side conditions are added. Lemma 1 is proved only in the constant-acceleration model; the general smooth case is the cited discontinuity mapping. Proposition 1b is proved inside the abstract model: (A), (B), (S) alone cannot give a bound that vanishes with eps at a fixed spacing. The several-contact and corner theorems take the event bound delta <= rhobar D + sum_i K_i G(m_i, D) + sum_k J_k 1{abs(s_k) <= L_k D} as a hypothesis, with (AC) for each margin and the same kind of conditional density bound for each corner's impact-time gap. Its ingredients are proved separately in the flat-wall model (FlatWall.lean): each square-root term, the corner jump J_k <= 2 abs(v), and that the velocity terms of two walls in one step add when their normals are orthogonal, each with its own apex deviation. Positive coupling does not add (Correction 5), and non-positive coupling alone does not prove the summed form either. Even for orthogonal normals, no composition into the summed state bound is proved; the addition is an ingredient only. Proposition 3b is a one-step algebraic statement about the learner's own margin. It does not compare the learner's kick with the expert's, so no multi-event no-chaining consequence is claimed from a non-positive sign alone. For curved walls the event bound itself is proved (CurvedStep.lean): two free runs start delta apart, graze a wall whose gap curvature stays in [a_L, a_U], impact with Newton's law (any mass metric) and fly on; their states afterwards differ by an explicit expression whose time and speed terms carry sqrt(H2) coefficients, so a clean linear reading needs H2 bounded. Its conditions are explicit: differentiability and Lipschitz bounds on a region U, curvature -g2 in [a_L,a_U] with a_L > 0 along the runs, speed and apex-window bounds, and the runs staying in U. No Lean theorem composes this bound with the abstract recursion. The proof compares the two trajectories with Gronwall (mathlib) instead of differentiating the flow, so it needs no smooth dependence on initial conditions.

**Corrections found by the formalization** (Corrections 3, 4 and 5 in [LOG.md](LOG.md)):

- Theorem 1 states sup delta <= J = 2 rhobar A0 eps + K sqrt(2 A0 eps). Before the first event the deviation can reach (A0 - 1) eps, which exceeds J when rhobar and K are small. The Lean bound is max(J, A0 eps), which is what the hand proof's own last line says. Still order sqrt(eps).
- Theorem 2 states E delta_t <= 2 (rhobar + K kappa) A0 eps. For the same reason the Lean bound is max(2 (rhobar + K kappa), 1) A0 eps. The two agree when rhobar + K kappa >= 1/2. Still order eps.
- The key bound of Theorem 2 holds for every D > 0 from the single estimate G <= D / sqrt|m|; the hand proof's split into D <= M and D > M is not needed.
- Proposition 4 bounds the mean corner jump by 2 p_s L_s J_c D, which holds only while L_s D stays inside the window where the gap's density is at most p_s. With that window [-S, S], the bound valid for every D is (2 p_s + 1/S) L_s J_c D (Correction 4 in [LOG.md](LOG.md)). Still linear in D.
- Two constraints grazed in the same step do not simply add their terms. The hand draft said they do, and version 1.0.0, posted on December 19, 2026 and withdrawn the same day, claimed the summed bound for non-positive coupling. That claim is false. In the flat-wall model the wall-1 impulse changes wall 2's apex height by gamma sqrt(H_1+) + beta H_1+, exactly. When the normals are orthogonal, gamma and beta are both zero and the velocity terms add, each with its own apex deviation. Composing those terms into the summed state bound is still not proved. When gamma > 0, as in a channel or between two fingers, the wall-2 square root at an exact graze is of order H_1^(1/4) and no bound C sqrt(H_1) holds (Correction 5). This is Proposition 3b inside one step.

**Recheck.** With elan installed:

```
lake exe cache get
lake env bash audit/verify.sh
```

[audit/verify.sh](audit/verify.sh) scans the source for `sorry`, `admit` and `axiom`, compiles every module afresh with warnings as errors, checks that each of the 104 printed axiom lists is a subset of `propext`, `Classical.choice`, `Quot.sound`, and replays all 432 project declarations in the Lean kernel ([audit/Replay.lean](audit/Replay.lean)). The latest run is in [audit/verified.txt](audit/verified.txt). [GitHub Actions](.github/workflows/verify.yml) reruns it on pushes to main and on pull requests. The replay uses the same Lean kernel, so it is a second check of the proof objects, not an independent human review.

## Repository layout

| Path | What it is |
|---|---|
| [PROBLEM.md](PROBLEM.md) | Problem statement, sources, setting |
| [paper/](paper/) | Manuscript (`main.tex`, `main.pdf`, `refs.bib`, figures, `NUMBERS.md`, license mapping) |
| [CITATION.cff](CITATION.cff) | Citation metadata for the corrected, unpublished manuscript |
| [ContactDrift/](ContactDrift/), [ContactDrift.lean](ContactDrift.lean) | Lean 4 formalization (see [Lean formalization](#lean-formalization)) |
| [audit/](audit/) | Lean audit: `verify.sh`, kernel replay, run log |
| `lakefile.toml`, `lean-toolchain`, `lake-manifest.json` | Pinned Lean 4.19.0 and mathlib |
| [CLEARANCE.md](CLEARANCE.md) | Prior-work ledger: dates, queries, sources, verdicts, unchecked items |
| [CLAIMS.md](CLAIMS.md) | Claim-to-evidence map with status of each result |
| [LOG.md](LOG.md) | Dated research log, including corrections |
| [proof/PROOF_1D.md](proof/PROOF_1D.md) | 1D theorems and hand proofs (Lemmas 1-2, Theorems 1-2, Props 1b, 3, 3b, chunking); Lean versions in `ContactDrift/` |
| [proof/PROOF_GENERAL.md](proof/PROOF_GENERAL.md) | n-D, several contacts, corners (Prop 4), friction check |
| `proof/*.py`, `*.log` | Symbolic and recursion checks |
| [sim/](sim/RESULTS.md) | First toy simulator (fixed-step contact, BC with a random-feature learner) |
| [sim2/](sim2/RESULTS.md) | Event-accurate vectorized simulator and all experiments, including closely spaced contacts |
| `sim2/exact_sim_v1_buggy.py`, `sim2/v1_buggy_outputs/` | Kept on purpose: the version that missed shallow impacts, and its outputs |
| [sim3/](sim3/RESULTS.md) | 2D chamfered peg-in-hole simulator: self-tests, impact-to-next-contact coupling, closely spaced contacts. `peg2d_v1_buggy.py` is the version with a false-hit bug, kept on purpose |
| [sim4/](sim4/RESULTS.md) | Rigid tilting peg with Coulomb friction in the same hole (24 configurations) |
| [sim5/](sim5/RESULTS.md) | Grazing in MuJoCo 4.2.0: zero-force dead zone, onset, square-root law |
| [sim6/](sim6/RESULTS.md) | Grazing in Drake 1.60 (compliant point contact) |
| [sim7/](sim7/RESULTS.md) | Learned chunked policy in robosuite NutAssemblySquare: demos, trained weights (2.4 MB and 7.9 MB), drift runs, diagnostics |
| [sim8/](sim8/RESULTS.md) | Tight slot with jamming in MuJoCo 3.3.2: outcome map, drift over 1000 starts, rattling. `boundary.py`, `divergence.py`, `jumpstep.py`, `slivers.py` ran on a buggy first contact model and are kept only as a record |
| `tests/` | Fast pytest checks |
| `scripts/reproduce.sh` | Reruns checks and experiments |

## Reproduce

Tested on Python 3.13 with numpy 2.5 and sympy 1.14.

The core checks need only `requirements.txt`. `sim5/` and `sim6/` need `requirements-engines.txt`; `sim7/` and `sim8/` need `requirements-robosuite.txt` in its own virtual environment (MuJoCo 3.3.2, because 4.2.0 breaks robosuite 1.5.2). The torch version used for training was not recorded.

```
python3 -m pip install -r requirements.txt
python3 -m pytest -q            # about 5 s
scripts/reproduce.sh quick      # proof checks, sim3 self-tests and tests, under 15 s
scripts/reproduce.sh full       # listed core simulator runs only; writes outputs into a scratch copy and diffs them
```

The reproduce script compares the outputs it regenerates with the saved outputs. JSON floats are compared within 1e-9 relative, because last-digit floating-point differences vary across machines, while structure, keys, strings and integers must match exactly. The listed sim2 and sim3 logs are compared as text after removing printed run times, which are not results. The lemma and recursion checks assert the numerical values quoted from them, so a changed number fails the script instead of only changing its printed output. The historical clean-copy reruns below matched exactly on the build machine. CI runs the Lean audit only.

On 2026-12-18 these saved outputs were regenerated from a clean copy and matched exactly (all runs are seeded): `proof/tighten_checks.log`, every `sim/*.json` except `sim/grazing_exact.json`, an older three-case run that is not reproduced, and `sim2/{e1,e2,e3,margin_map,friction_map}.json`. The printed numbers of `symbolic_checks.py`, `recursion_check.py` and `sim2/lemma1_check.py` match those quoted in the proofs. `sim/run1.json` was produced with `python3 contact_bc.py 3` (3 seeds), not the default 5. The 2D peg-in-hole outputs (`sim3/peg2d_selftest.log`, `peg2d_coupling.json` and `.log`, `peg2d_close.json`) were rerun from a clean copy and matched exactly; `peg2d_close.log` matched except the run times it prints. The rigid-peg runs (`sim4/expA_close_{both,one}.json`) were rerun from a clean copy and matched exactly (logs differ only in run times). On 2026-12-19 more outputs were rerun from a clean copy and matched: the 1D close-contact runs (`sim2/close_*`, `two_walls`, `coupling_crosscheck`; logs and json identical) and the new `sim2/diag_band.log`; all of `sim5/` (MuJoCo 4.2.0) and `sim6/` (Drake 1.60), with logs identical except printed run times and json identical; and `sim8/drift8_mu1.0_th8.0_T80` (MuJoCo 3.3.2; arrays identical, two fitted slopes equal to a relative 2e-16). Not rerun: `sim7/` (robosuite; the torch version used for training was not recorded, and training takes long) and the `sim8/` rattling, boundary and floor checks.

## Process

Research workflow follows [research-checklist-pipeline](https://github.com/saiarung27/research-checklist-pipeline) (gates: search, shortlist, clear, freeze, solve, verify).

Use of AI tools: AI tools assisted the author with the literature search, simulation code, the Lean formalization and drafting. The author directed the work, reviewed the results and is responsible for the content. Statements marked LEAN are checked by the Lean kernel.

Author: Sai Arun Gunuganti.

## License

Code is MIT and the manuscript and written record are CC BY 4.0, with the file-by-file mapping in [paper/LICENSE.md](paper/LICENSE.md); the root [LICENSE](LICENSE) is the MIT text GitHub detects. To cite, see [CITATION.cff](CITATION.cff).
