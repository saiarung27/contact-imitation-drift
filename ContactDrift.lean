import ContactDrift.Grazing
import ContactDrift.WorstCase
import ContactDrift.Average
import ContactDrift.Several

/-!
# Entry point

Prints the main statements and the axioms each one depends on. `audit/verify.sh` checks that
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
| Proposition 1b | `prop1b`, `prop1b_not_vanishing` |
| Proposition 3 (close events halve the exponent) | `halving_lower`, `halving_upper` |
| Proposition 3b (sign of the coupling) | `prop3b_nonpos`, `prop3b_pos` |
| Theorem 2, key bound | `lintegral_G_le_kappa` |
| Theorem 2 | `theorem2` |
| Corollary (imitation gap) | `imitation_gap` |
| Theorem 1G (several frictionless contacts per step), PROOF_GENERAL.md | `theorem1_multi` |
| Theorem 2G with corners (Proposition 4, average case), PROOF_GENERAL.md | `theorem2_multi`, corner bound `measure_abs_le_le` |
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
