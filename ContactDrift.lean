import ContactDrift.Grazing
import ContactDrift.WorstCase
import ContactDrift.Average
import ContactDrift.Several
import ContactDrift.FlatWall
import ContactDrift.Corner
import ContactDrift.CurvedStep
import ContactDrift.CurvedB
import ContactDrift.Obstacle

/-!
# Entry point

Prints 36 statements with `#check` and 104 axiom reports with `#print axioms`. It does not
print every declaration in the formalization. `audit/verify.sh` checks that
every printed axiom list is a subset of `[propext, Classical.choice, Quot.sound]` (no `sorryAx`,
no project axioms).

| Hand proof (`proof/PROOF_1D.md`) | Lean |
|---|---|
| Lemma 1 (square-root jump, constant acceleration) | `Grazing.jump_v`, `Grazing.jump_x` |
| Theorem 1, lower bound (tightness at a graze) | `Grazing.grazing_not_lipschitz` |
| Lemma 1 + Lemma 2 give the square-root term of (B) | `Grazing.event_bound` |
| Lemma 2 | `lemma2` |
| Theorem 1 (worst case, upper bound) | `theorem1`, `theorem1_sqrt` |
| Theorem 1 spacing condition | `spacing_of_log`, `spacing_of_sqrt` |
| Proposition 1b (fixed spacing, with `K > 0` and `0 < ρ < 1`) | `prop1b`, `prop1b_not_vanishing` |
| Proposition 3 (conditional square-root iteration bounds, with `c, C, ε > 0`, `x₀ ≥ ε` for the lower bound and `0 ≤ x₀ ≤ ε` for the upper bound, together with their step inequalities; the recursion alone does not imply those inequalities) | `halving_lower`, `halving_upper` |
| Proposition 3b (one-step algebraic sign statement for the learner's own next margin; no multi-event consequence, in either direction, is claimed from the sign alone) | `prop3b_nonpos`, `prop3b_pos` |
| Theorem 2, key bound | `lintegral_G_le_kappa` |
| Theorem 2 | `theorem2` |
| Corollary (imitation gap: pointwise cost bound `|cL - cE| ≤ Lc * δ`, measurability and non-negativity of `δ`, per-step mean bound for a single `Cε`; reading `Cε` as `C * ε` needs `C, ε ≥ 0`; Lipschitz cost alone is not the hypothesis) | `imitation_gap` |
| Theorem 1G (worst case, several frictionless contacts per step, no corner term; under (A), (S), (I), the summed event bound assumed in place of (B) and the worst-case spacing condition; the summed bound is not proved for general non-positive coupling, whose version 1.0.0 claim is withdrawn and unproved with no counterexample claimed here), PROOF_GENERAL.md | `theorem1_multi` |
| Theorem 2G with corners (Proposition 4, average case; under (A), (S), (I), the summed event bound with finitely many hypothesised corner terms, (AC) for each margin, bounded corner-gap densities and `ρ^(τ-1)L ≤ 1/2` with the corner terms in `L`), PROOF_GENERAL.md | `theorem2_multi`, corner bound `measure_abs_le_le`, `lintegral_cornerJump_le` |
| n-D grazing map, flat wall, constant acceleration: velocity/position bound ingredients, not (B) itself and not composed into it | `FlatWall.event_bound_v`, `FlatWall.event_bound_q` |
| Two walls in one step: velocity terms add for orthogonal normals under the hypotheses of `two_walls_add`, with separate apex deviations and no composition into the summed state bound (`event_bound_two_orthogonal` is the algebraic bound on that expression, with no orthogonality hypothesis of its own); summed bound not proved for general non-positive coupling (version 1.0.0 claim withdrawn and unproved, no counterexample claimed here); with positive coupling the wall-2 term `√((H₂ + γ √(H₁⁺) + β H₁⁺)⁺)`, `γ > 0`, with the positive parts kept because `H₁` can be negative, is of order `H₁^(1/4)` and not `O(√(H₁⁺))` at an exact second graze (`H₂ = 0`) as `H₁` decreases to `0` through positive values, the same fourth-root order holds when `H₂` is of order `√(H₁⁺)` with a positive combined coefficient, and for fixed `H₂ > 0` it tends to `√(H₂⁺)` as `H₁ → 0`, with no construction showing the summed bound itself fails claimed from that term alone | `FlatWall.two_walls_add`, `FlatWall.event_bound_two_orthogonal`, `FlatWall.wall2_not_sqrt` |
| Corner jump bound `J_c ≤ 2 ‖v‖` for unit normals with `E_i ∈ [0, 1]`; exact swap formula for Euclidean Newton impacts (algebraic, no unit-normal hypothesis), vanishing for normals orthogonal in the Euclidean inner product (sufficient, not necessary; no mass-metric swap formula claimed) | `FlatWall.corner_jump_le`, `FlatWall.newton_comm` |
| Proposition 4, worst case `O(1)` (explicit 135° wedge; runs `2η` apart, velocities `(-1/2, 1/2)` apart at every time `t > 1 + η`, for every `η ∈ (0, 1)`) | `Corner.corner_O1` |
| Curved walls, state-dependent forces, mass matrices: impact speeds and times of two grazes | `Curved.Gap.impact_compare` |
| Curved walls: step-map event bounds. Both runs impact, with apex, curvature and window bounds for both runs, post-impact free trajectories, speed bound `M` for the second free run and post-impact runs, and error terms proportional to `e √H₂` at the explicit time and speed coefficients: `event_bound`. Only the first run impacts, with no `e` term, no `M`, and no apex, curvature or no-impact hypothesis for the second run: `event_bound_one`. No sampling-straddle condition is a hypothesis of either | `Curved.Setting.event_bound`, `Curved.Setting.event_bound_one` |
| Curved walls with a G term: apex heights within `L_g δ'` and square-root gap `≤ 2 G(m, L_g δ')` under the apex and curvature hypotheses of those lemmas, with `δ' = δ e^{L_F (b-a)}` and `L_F` stored as `Setting.K`. The both-impact G form carries the `e` dependence and speed bound `M`; the one-impact G form adds a second apex with `H₂ ≤ 0` and curvature bounds along the second run, with no `e` term and no `M` | `Curved.Setting.apex_height_compare`, `Curved.Setting.apex_sqrt_compare`, `Curved.Setting.event_bound_B`, `Curved.Setting.event_bound_one_B` |
| A curved structural instance: round obstacle setting and Lipschitz gap on `R/2 ≤ ‖q‖ ≤ Qm`, `‖v‖ ≤ Vm`, in any dimension. The region is empty unless `R/2 ≤ Qm`, and the structural setting alone does not supply a bouncing instance or the event-bound hypotheses | `Curved.Obstacle.setting`, `Curved.Obstacle.setting_g_lip` |
-/

open ContactDrift

#check @lemma2
#check @Grazing.jump_v
#check @Grazing.jump_x
#check @Grazing.grazing_not_lipschitz
#check @Grazing.event_bound
#check @theorem1
#check @theorem1_sqrt
#check @spacing_of_sqrt
#check @prop1b
#check @prop1b_not_vanishing
#check @halving_lower
#check @prop3b_nonpos
#check @prop3b_pos
#check @lintegral_G_le_kappa
#check @theorem2
#check @imitation_gap
#check @mean_envelope
#check @theorem1_multi
#check @measure_abs_le_le
#check @theorem2_multi
#check @FlatWall.event_bound_v
#check @FlatWall.event_bound_q
#check @FlatWall.wall2_after_wall1
#check @FlatWall.two_walls_add
#check @FlatWall.wall2_not_sqrt
#check @FlatWall.corner_jump_le
#check @FlatWall.newton_comm
#check @Corner.corner_O1
#check @Curved.Gap.impact_compare
#check @Curved.Setting.event_bound
#check @Curved.Setting.event_bound_one
#check @Curved.Setting.apex_height_compare
#check @Curved.Setting.event_bound_B
#check @Curved.Setting.event_bound_one_B
#check @Curved.Obstacle.setting
#check @Curved.Obstacle.setting_g_lip

#print axioms ContactDrift.lemma2
#print axioms ContactDrift.Grazing.xFree_tImpact
#print axioms ContactDrift.Grazing.vHit_tImpact
#print axioms ContactDrift.Grazing.xFree_neg_of_lt
#print axioms ContactDrift.Grazing.hasDerivAt_xHit
#print axioms ContactDrift.Grazing.hasDerivAt_vHit
#print axioms ContactDrift.Grazing.xHit_nonpos
#print axioms ContactDrift.Grazing.jump_v
#print axioms ContactDrift.Grazing.jump_x
#print axioms ContactDrift.Grazing.outgoing_difference
#print axioms ContactDrift.Grazing.grazing_not_lipschitz
#print axioms ContactDrift.Grazing.outgoing_ge
#print axioms ContactDrift.Grazing.event_bound
#print axioms ContactDrift.theorem1
#print axioms ContactDrift.theorem1_sqrt
#print axioms ContactDrift.spacing_of_log
#print axioms ContactDrift.spacing_of_sqrt
#print axioms ContactDrift.log_div_sqrt
#print axioms ContactDrift.halving_lower
#print axioms ContactDrift.halving_upper
#print axioms ContactDrift.prop1b
#print axioms ContactDrift.prop1b_not_vanishing
#print axioms ContactDrift.prop3b_nonpos
#print axioms ContactDrift.prop3b_pos
#print axioms ContactDrift.integral_G_le
#print axioms ContactDrift.lintegral_G_le_kappa
#print axioms ContactDrift.theorem2
#print axioms ContactDrift.imitation_gap
#print axioms ContactDrift.lintegral_comp_kernel_le
#print axioms ContactDrift.mean_envelope
#print axioms ContactDrift.event_mean_single
#print axioms ContactDrift.theorem1_multi
#print axioms ContactDrift.measure_abs_le_le
#print axioms ContactDrift.lintegral_cornerJump_le
#print axioms ContactDrift.theorem2_multi
#print axioms ContactDrift.FlatWall.inner_qF_tImpact
#print axioms ContactDrift.FlatWall.inner_qF_neg_of_lt
#print axioms ContactDrift.FlatWall.inner_qF_nonpos
#print axioms ContactDrift.FlatWall.inner_vF_tImpact
#print axioms ContactDrift.FlatWall.vH_tImpact
#print axioms ContactDrift.FlatWall.hasDerivAt_qH
#print axioms ContactDrift.FlatWall.hasDerivAt_vH
#print axioms ContactDrift.FlatWall.inner_qH_nonpos
#print axioms ContactDrift.FlatWall.qH_eq_qOut
#print axioms ContactDrift.FlatWall.qOut_eq_qF_of_nonpos
#print axioms ContactDrift.FlatWall.event_bound_v
#print axioms ContactDrift.FlatWall.event_bound_q
#print axioms ContactDrift.FlatWall.apexHeight_lipschitz
#print axioms ContactDrift.FlatWall.apexTime_lipschitz
#print axioms ContactDrift.FlatWall.wall2_after_wall1
#print axioms ContactDrift.FlatWall.wall2_unchanged_of_orthogonal
#print axioms ContactDrift.FlatWall.two_walls_add
#print axioms ContactDrift.FlatWall.event_bound_two_orthogonal
#print axioms ContactDrift.FlatWall.wall2_not_sqrt
#print axioms ContactDrift.FlatWall.coupling_sign
#print axioms ContactDrift.FlatWall.norm_newton_le
#print axioms ContactDrift.FlatWall.norm_impacts_le
#print axioms ContactDrift.FlatWall.corner_jump_le
#print axioms ContactDrift.FlatWall.newton_comm
#print axioms ContactDrift.FlatWall.newton_comm_of_orthogonal
#print axioms ContactDrift.FlatWall.norm_newton_comm_le
#print axioms ContactDrift.Corner.runA_admissible
#print axioms ContactDrift.Corner.continuous_runA
#print axioms ContactDrift.Corner.runA_deriv₁
#print axioms ContactDrift.Corner.runA_deriv₂
#print axioms ContactDrift.Corner.runA_deriv₃
#print axioms ContactDrift.Corner.runA_impact₁
#print axioms ContactDrift.Corner.runA_slide_no_impact
#print axioms ContactDrift.Corner.runA_impact₂
#print axioms ContactDrift.Corner.runA_leaves
#print axioms ContactDrift.Corner.runB_admissible
#print axioms ContactDrift.Corner.continuous_runB
#print axioms ContactDrift.Corner.runB_deriv₁
#print axioms ContactDrift.Corner.runB_deriv₂
#print axioms ContactDrift.Corner.runB_impact
#print axioms ContactDrift.Corner.runB_leaves
#print axioms ContactDrift.Corner.corner_O1
#print axioms ContactDrift.Curved.ApexRun.sqrt_h_gap
#print axioms ContactDrift.Curved.ApexRun.β_diff
#print axioms ContactDrift.Curved.ApexRun.h_diff
#print axioms ContactDrift.Curved.ApexRun.impact_time_compare
#print axioms ContactDrift.Curved.ApexRun.impact_speed_compare
#print axioms ContactDrift.Curved.Gap.impact_exists
#print axioms ContactDrift.Curved.Gap.first_contact
#print axioms ContactDrift.Curved.Gap.apex_time_compare
#print axioms ContactDrift.Curved.Gap.impact_compare
#print axioms ContactDrift.Curved.Setting.g_reset
#print axioms ContactDrift.Curved.Setting.g₁_reset
#print axioms ContactDrift.Curved.Setting.drift
#print axioms ContactDrift.Curved.Setting.no_second_contact
#print axioms ContactDrift.Curved.Setting.reset_diff
#print axioms ContactDrift.Curved.Setting.event_bound
#print axioms ContactDrift.Curved.Setting.event_bound_one
#print axioms ContactDrift.Curved.Obstacle.setting
#print axioms ContactDrift.Curved.Obstacle.norm_inversion_sub
#print axioms ContactDrift.Curved.Obstacle.curvature
#print axioms ContactDrift.Curved.Gap.le_apex_all
#print axioms ContactDrift.Curved.Setting.dist_le_driftB
#print axioms ContactDrift.Curved.Setting.apex_height_compare
#print axioms ContactDrift.Curved.Setting.apex_sqrt_compare
#print axioms ContactDrift.Curved.Setting.stepX_mono
#print axioms ContactDrift.Curved.Setting.event_bound_B
#print axioms ContactDrift.Curved.Setting.event_bound_one_B
#print axioms ContactDrift.Curved.Obstacle.setting_g_lip
