import ContactDrift.Average

/-!
# Several contacts per step and corners (`proof/PROOF_GENERAL.md`)

The recursion arguments of Theorems 1 and 2 never use the dimension. What changes in `n`
dimensions with several frictionless constraints is the event bound, which is assumed here in
summed form rather than derived:

* several constraints can graze in one step, each with its own margin `m_i` and constant `K_i`,
  so the assumed bound carries `∑ᵢ Kᵢ G(mᵢ, D)`. The worst-case statement `theorem1_multi` uses
  exactly that bound, with no corner term, together with (A), (S), (I) and the spacing condition;
* the average-case statement `theorem2_multi` additionally carries finitely many corner terms.
  Modelling a corner by a window `|s_k| ≤ L_k D` and a jump size `J_k` inside it is a hypothesis
  of that theorem, as is the summed bound itself; neither is derived from the geometry here. It
  also assumes (A), (S) and (I), anti-concentration for each margin, a bounded density for each
  corner gap, and the spacing threshold with the corner terms included.

So the event bound assumed for `theorem2_multi` is
`δ_{t+1} ≤ ρ̄ D + ∑ᵢ Kᵢ G(mᵢ, D) + ∑ₖ J_k · 1{|s_k| ≤ L_k D}`,
while `theorem1_multi` assumes the same bound without the corner sum.

Where the ingredients are proved: for each flat wall under constant
acceleration in any dimension, `FlatWall.event_bound_v` and
`FlatWall.event_bound_q` give velocity and position bounds with separate
apex deviations and, for position, further terms not bounded by the
incoming deviation alone; they are ingredients, not the summed bound.
That two walls in one step add their velocity terms, with separate apex
deviations, holds for orthogonal normals under the hypotheses of
`FlatWall.two_walls_add` (`0 < a₁`, `0 < a₂`, `⟪ν₂, g⟫ = -a₂`,
`⟪ν₁, ν₂⟫ = 0`); `FlatWall.event_bound_two_orthogonal` is the algebraic
bound on the resulting velocity expression, has no orthogonality
hypothesis of its own, and is an ingredient only together with
`two_walls_add`. With positive coupling the wall-2 term is
`√((H₂ + γ √(H₁⁺) + β H₁⁺)⁺)` with `γ > 0`. The positive parts matter
because `H₁` can be negative. At an exact second graze, as `H₁` decreases
to `0` through positive values, it is of order `H₁^(1/4)` and is not
`O(√(H₁⁺))` (`FlatWall.wall2_not_sqrt`). The same fourth-root order holds
when `H₂` is of order `√(H₁⁺)` with a positive combined coefficient. For
fixed `H₂ > 0` the term instead tends to `√(H₂⁺)` as `H₁ → 0`.
That term alone does not construct a failure of the summed bound, and
none is claimed here. No composition into the summed
state bound is proved, even for orthogonal normals. The summed form is
not proved for general non-positive coupling either: the claim that
non-positive coupling suffices appeared in version 1.0.0, was withdrawn
with it, and remains unproved, with no counterexample claimed here
(manuscript, Section 6). In the theorems below the summed bound is a
hypothesis. The corner hypotheses are exactly the finitely many window and jump-size pairs
`|s_k| ≤ L_k D` and `J_k` in `theorem2_multi`, together with a bounded density for each corner
gap and the spacing threshold with those terms in `L`; they are modelling hypotheses, not
derived from corner geometry here. The corner jump bound `J_k ≤ 2 ‖v‖` (unit normals, restitution
in `[0, 1]`) for a given impact sequence is `FlatWall.corner_jump_le`, which does not by itself
supply those window, jump-size or density hypotheses. The curved-wall event bounds are
`Curved.Setting.event_bound` and `event_bound_one`, under their own
explicit conditions and with no composition into the recursion proved
here.

## Correction to the hand statement of Proposition 4

The hand proof bounds the mean corner jump by `2 p_s L_s J_c D`, from a density at most `p_s`
of the gap "near zero". That holds while `L_s D` stays inside the window where the density bound
holds. With the density bound on `[-S, S]`, with `S > 0`, the bound valid for every
`D ≥ 0`, when `p_s, L_s, J_c ≥ 0`, is `(2 p_s + 1/S) L_s J_c D`
(`measure_abs_le_le`), the same shape as the `1/√M` term of `κ`. It is not a bound
for negative `D` or for negative constants.
-/

namespace ContactDrift

open MeasureTheory ProbabilityTheory Real Set

/-! ### Theorem 1 with several contacts per step -/

/-- **Theorem 1G (worst case, several frictionless contacts).** Under (A), (S) and (I), the spacing
condition, and the summed event bound `δ_{t+1} ≤ ρ̄ D + ∑ᵢ Kᵢ G(mᵢ, D)` assumed as a hypothesis
(with no corner term in this statement), Theorem 1 holds with `K = ∑ᵢ Kᵢ`. -/
theorem theorem1_multi (ev : ℕ → Prop) (δ : ℕ → ℝ) {n : ℕ} (m : ℕ → Fin n → ℝ)
    {ρ b ρbar ε : ℝ} {K : Fin n → ℝ} {τ : ℕ}
    (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hK : ∀ i, 0 ≤ K i)
    (hε : 0 ≤ ε)
    (hδ0 : δ 0 ≤ b / (1 - ρ) * ε)
    (hA : ∀ t, ¬ ev t → δ (t + 1) ≤ ρ * δ t + b * ε)
    (hB : ∀ t, ev t → δ (t + 1) ≤ ρbar * (δ t + ε) + ∑ i, K i * G (m t i) (δ t + ε))
    (hS : ∀ i t, ev i → ev t → i < t → i + τ ≤ t)
    (hτ : ρ ^ (τ - 1) * J1 ρ b ρbar (∑ i, K i) ε ≤ A0 ρ b * ε) :
    ∀ t, δ t ≤ max (J1 ρ b ρbar (∑ i, K i) ε) (A0 ρ b * ε) ∧
      (ev t → δ t + ε ≤ 2 * A0 ρ b * ε) := by
  refine theorem1 ev δ (fun _ => 0) hρ0 hρ1 hb hρbar (Finset.sum_nonneg fun i _ => hK i) hε hδ0
    hA ?_ hS hτ
  intro t ht
  refine (hB t ht).trans ?_
  rw [G_zero_left, Finset.sum_mul]
  apply add_le_add_left
  apply Finset.sum_le_sum
  intro i _
  exact mul_le_mul_of_nonneg_left (G_le_sqrt _ _) (hK i)

/-! ### The corner term -/

/-- The corner jump: `J_c` if the expert's impact-time gap `y` is within `L_s D` of zero (so the
impact order can differ), `0` otherwise. -/
noncomputable def cornerJump (Jc Ls y D : ℝ) : ℝ := if |y| ≤ Ls * D then Jc else 0

/-- The corner constant `κ_C = (2 p_s + 1/S) L_s`. -/
noncomputable def kappaC (ps S Ls : ℝ) : ℝ := (2 * ps + 1 / S) * Ls

lemma cornerJump_nonneg {Jc : ℝ} (hJc : 0 ≤ Jc) (Ls y D : ℝ) : 0 ≤ cornerJump Jc Ls y D := by
  unfold cornerJump
  split_ifs
  · exact hJc
  · exact le_rfl

lemma measurable_cornerJump (Jc Ls : ℝ) :
    Measurable (fun q : ℝ × ℝ => cornerJump Jc Ls q.2 q.1) := by
  unfold cornerJump
  exact Measurable.ite
    (measurableSet_le (continuous_abs.measurable.comp measurable_snd)
      (measurable_const.mul measurable_fst))
    measurable_const measurable_const

/-- **Corner key bound.** If the gap's law has density at most `p_s` on `[-S, S]`, the chance
that the impact order can flip is `μ {|y| ≤ L_s d} ≤ (2 p_s + 1/S) L_s d` for every `d ≥ 0`. -/
lemma measure_abs_le_le {μ : Measure ℝ} [IsProbabilityMeasure μ] {ps S Ls d : ℝ} (hps : 0 ≤ ps)
    (hS : 0 < S) (hLs : 0 ≤ Ls) (hd : 0 ≤ d)
    (hμ : μ.restrict (Icc (-S) S) ≤ ENNReal.ofReal ps • volume.restrict (Icc (-S) S)) :
    μ {y | |y| ≤ Ls * d} ≤ ENNReal.ofReal (kappaC ps S Ls * d) := by
  set r := Ls * d with hr
  have hr0 : 0 ≤ r := mul_nonneg hLs hd
  have hset : {y : ℝ | |y| ≤ r} = Icc (-r) r := by
    ext y
    simp [abs_le]
  have hk : kappaC ps S Ls * d = 2 * ps * r + r / S := by
    unfold kappaC
    rw [hr]
    field_simp
    ring
  rw [hset, hk]
  have hrS0 : 0 ≤ r / S := div_nonneg hr0 hS.le
  rcases le_or_lt r S with hrS | hrS
  · have hsub : Icc (-r) r ⊆ Icc (-S) S := Icc_subset_Icc (by linarith) hrS
    calc μ (Icc (-r) r) = μ.restrict (Icc (-S) S) (Icc (-r) r) := by
          rw [Measure.restrict_apply measurableSet_Icc, inter_eq_left.2 hsub]
      _ ≤ (ENNReal.ofReal ps • volume.restrict (Icc (-S) S)) (Icc (-r) r) := hμ _
      _ = ENNReal.ofReal ps * ENNReal.ofReal (2 * r) := by
          rw [Measure.smul_apply, Measure.restrict_apply measurableSet_Icc,
            inter_eq_left.2 hsub, Real.volume_Icc, smul_eq_mul, show r - -r = 2 * r by ring]
      _ = ENNReal.ofReal (2 * ps * r) := by
          rw [← ENNReal.ofReal_mul hps]
          congr 1
          ring
      _ ≤ ENNReal.ofReal (2 * ps * r + r / S) := ENNReal.ofReal_le_ofReal (by linarith)
  · have h1 : 1 < r / S := (one_lt_div hS).2 hrS
    have h2 : 0 ≤ 2 * ps * r := by positivity
    calc μ (Icc (-r) r) ≤ 1 := prob_le_one
      _ = ENNReal.ofReal 1 := ENNReal.ofReal_one.symm
      _ ≤ ENNReal.ofReal (2 * ps * r + r / S) := ENNReal.ofReal_le_ofReal (by linarith)

/-- The mean corner jump given the incoming deviation: `≤ J_c κ_C d`. -/
lemma lintegral_cornerJump_le {μ : Measure ℝ} [IsProbabilityMeasure μ] {Jc Ls ps S d : ℝ}
    (hJc : 0 ≤ Jc) (hps : 0 ≤ ps) (hS : 0 < S) (hLs : 0 ≤ Ls) (hd : 0 ≤ d)
    (hμ : μ.restrict (Icc (-S) S) ≤ ENNReal.ofReal ps • volume.restrict (Icc (-S) S)) :
    ∫⁻ y, ENNReal.ofReal (cornerJump Jc Ls y d) ∂μ ≤ ENNReal.ofReal (Jc * kappaC ps S Ls * d) := by
  have hs : MeasurableSet {y : ℝ | |y| ≤ Ls * d} :=
    measurableSet_le continuous_abs.measurable measurable_const
  have hind : (fun y => ENNReal.ofReal (cornerJump Jc Ls y d))
      = Set.indicator {y | |y| ≤ Ls * d} (fun _ => ENNReal.ofReal Jc) := by
    funext y
    unfold cornerJump
    by_cases h : |y| ≤ Ls * d <;> simp [h, Set.indicator]
  rw [hind, lintegral_indicator_const hs, mul_assoc, ENNReal.ofReal_mul hJc]
  gcongr
  exact measure_abs_le_le hps hS hLs hd hμ

/-! ### Theorem 2 with several contacts and corners -/

/-- **Theorem 2G with corners (average case).** Under (A), (S) and (I), assume each event step
satisfies the summed bound with finitely many corner terms,
`δ_{t+1} ≤ ρ̄ D + ∑ᵢ Kᵢ G(mᵢ, D) + ∑ₖ J_k · 1{|s_k| ≤ L_k D}`; the summed bound, the corner
windows and the jump sizes are modelling hypotheses, not derived here. Each margin `mᵢ` satisfies
anti-concentration given `D` with density at most `pᵢ` on `[-Mᵢ, Mᵢ]`, and each corner gap `s_k`
has, given `D`, a density at most `p_k` on `[-S_k, S_k]`, with the measurability and positivity
hypotheses in the statement. With
`L = ρ̄ + ∑ᵢ Kᵢ κ(pᵢ, Mᵢ) + ∑ₖ J_k (2 p_k + 1/S_k) L_k` and spacing `ρ^(τ-1) L ≤ 1/2`, the mean
deviation satisfies `E δ_t ≤ max (2 L, 1) A₀ ε` for every `t`. -/
theorem theorem2_multi {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω) [IsProbabilityMeasure P]
    (ev : ℕ → Prop) (δ : ℕ → Ω → ℝ) {n nc : ℕ} (m : ℕ → Fin n → Ω → ℝ)
    (sgap : ℕ → Fin nc → Ω → ℝ)
    {ρ b ρbar ε : ℝ} {K p M : Fin n → ℝ} {Jc Ls ps S : Fin nc → ℝ} {τ : ℕ}
    (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hε : 0 ≤ ε)
    (hK : ∀ i, 0 ≤ K i) (hp : ∀ i, 0 ≤ p i) (hM : ∀ i, 0 < M i)
    (hJc : ∀ k, 0 ≤ Jc k) (hLs : ∀ k, 0 ≤ Ls k) (hps : ∀ k, 0 ≤ ps k) (hSpos : ∀ k, 0 < S k)
    (hδmeas : ∀ t, Measurable (δ t)) (hmmeas : ∀ t i, Measurable (m t i))
    (hsmeas : ∀ t k, Measurable (sgap t k)) (hδnn : ∀ t ω, 0 ≤ δ t ω)
    (hδ0 : ∀ᵐ ω ∂P, δ 0 ω ≤ b / (1 - ρ) * ε)
    (hA : ∀ t, ¬ ev t → ∀ᵐ ω ∂P, δ (t + 1) ω ≤ ρ * δ t ω + b * ε)
    (hB : ∀ t, ev t → ∀ᵐ ω ∂P, δ (t + 1) ω ≤ ρbar * (δ t ω + ε)
      + ∑ i, K i * G (m t i ω) (δ t ω + ε)
      + ∑ k, cornerJump (Jc k) (Ls k) (sgap t k ω) (δ t ω + ε))
    (hAC : ∀ t, ev t → ∀ i, ∃ κ : Kernel ℝ ℝ, IsMarkovKernel κ ∧
      (∀ d, (κ d).restrict (Icc (-M i) (M i))
        ≤ ENNReal.ofReal (p i) • volume.restrict (Icc (-M i) (M i))) ∧
      P.map (fun ω => (δ t ω + ε, m t i ω)) = (P.map (fun ω => δ t ω + ε)).compProd κ)
    (hACc : ∀ t, ev t → ∀ k, ∃ κ : Kernel ℝ ℝ, IsMarkovKernel κ ∧
      (∀ d, (κ d).restrict (Icc (-S k) (S k))
        ≤ ENNReal.ofReal (ps k) • volume.restrict (Icc (-S k) (S k))) ∧
      P.map (fun ω => (δ t ω + ε, sgap t k ω)) = (P.map (fun ω => δ t ω + ε)).compProd κ)
    (hS : ∀ i t, ev i → ev t → i < t → i + τ ≤ t)
    (hτ : ρ ^ (τ - 1) * (ρbar + ∑ i, K i * kappa (p i) (M i)
      + ∑ k, Jc k * kappaC (ps k) (S k) (Ls k)) ≤ 1 / 2) :
    ∀ t, ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P ≤ ENNReal.ofReal
      (max (2 * (ρbar + ∑ i, K i * kappa (p i) (M i) + ∑ k, Jc k * kappaC (ps k) (S k) (Ls k))) 1
        * A0 ρ b * ε) := by
  have hκi : ∀ i, 0 ≤ kappa (p i) (M i) := fun i => kappa_nonneg (hp i)
  have hκC : ∀ k, 0 ≤ kappaC (ps k) (S k) (Ls k) := fun k => by
    unfold kappaC; have := hps k; have := hSpos k; have := hLs k; positivity
  have hsum : ∀ i ∈ Finset.univ, 0 ≤ K i * kappa (p i) (M i) :=
    fun i _ => mul_nonneg (hK i) (hκi i)
  have hsumC : ∀ k ∈ Finset.univ, 0 ≤ Jc k * kappaC (ps k) (S k) (Ls k) :=
    fun k _ => mul_nonneg (hJc k) (hκC k)
  have hL : 0 ≤ ρbar + ∑ i, K i * kappa (p i) (M i) + ∑ k, Jc k * kappaC (ps k) (S k) (Ls k) := by
    have := Finset.sum_nonneg hsum
    have := Finset.sum_nonneg hsumC
    positivity
  refine mean_envelope P ev δ hρ0 hρ1 hb hε hL hδnn hδ0 hA ?_ hS hτ
  intro t h
  have hDmeas : Measurable (fun ω => δ t ω + ε) := (hδmeas t).add_const ε
  have hDmeas' : Measurable (fun ω => ENNReal.ofReal (δ t ω + ε)) :=
    ENNReal.measurable_ofReal.comp hDmeas
  have hDnn : ∀ ω, 0 ≤ δ t ω + ε := fun ω => by linarith [hδnn t ω]
  set X := ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P with hX
  -- each grazing contact
  have hGi : ∀ i, ∫⁻ ω, ENNReal.ofReal (K i * G (m t i ω) (δ t ω + ε)) ∂P
      ≤ ENNReal.ofReal (K i * kappa (p i) (M i)) * X := by
    intro i
    obtain ⟨κ, hκM, hκd, hlaw⟩ := hAC t h i
    haveI := hκM
    have hEG := lintegral_comp_kernel_le P hDmeas (hmmeas t i) hDnn κ hlaw
      (g := fun q => ENNReal.ofReal (G q.2 q.1))
      (ENNReal.measurable_ofReal.comp (measurable_G.comp measurable_swap)) (hκi i)
      (fun d _ => lintegral_G_le_kappa (hp i) (hM i) (hκd d) d)
    simp_rw [ENNReal.ofReal_mul (hK i)]
    rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top, mul_assoc]
    exact mul_le_mul_left' hEG _
  -- each corner
  have hCk : ∀ k, ∫⁻ ω, ENNReal.ofReal (cornerJump (Jc k) (Ls k) (sgap t k ω) (δ t ω + ε)) ∂P
      ≤ ENNReal.ofReal (Jc k * kappaC (ps k) (S k) (Ls k)) * X := by
    intro k
    obtain ⟨κ, hκM, hκd, hlaw⟩ := hACc t h k
    haveI := hκM
    exact lintegral_comp_kernel_le P hDmeas (hsmeas t k) hDnn κ hlaw
      (g := fun q => ENNReal.ofReal (cornerJump (Jc k) (Ls k) q.2 q.1))
      (ENNReal.measurable_ofReal.comp (measurable_cornerJump (Jc k) (Ls k))) (hsumC k (by simp))
      (fun d hd => lintegral_cornerJump_le (hJc k) (hps k) (hSpos k) (hLs k) hd (hκd d))
  have hGimeas : ∀ i, Measurable (fun ω => ENNReal.ofReal (K i * G (m t i ω) (δ t ω + ε))) :=
    fun i => ENNReal.measurable_ofReal.comp
      ((measurable_G.comp ((hmmeas t i).prodMk hDmeas)).const_mul (K i))
  have hCmeas : ∀ k, Measurable
      (fun ω => ENNReal.ofReal (cornerJump (Jc k) (Ls k) (sgap t k ω) (δ t ω + ε))) :=
    fun k => ENNReal.measurable_ofReal.comp
      ((measurable_cornerJump (Jc k) (Ls k)).comp (hDmeas.prodMk (hsmeas t k)))
  have hCsum : Measurable (fun ω =>
      ∑ k, ENNReal.ofReal (cornerJump (Jc k) (Ls k) (sgap t k ω) (δ t ω + ε))) :=
    Finset.measurable_sum _ (fun k _ => hCmeas k)
  calc ∫⁻ ω, ENNReal.ofReal (δ (t + 1) ω) ∂P
      ≤ ∫⁻ ω, (ENNReal.ofReal ρbar * ENNReal.ofReal (δ t ω + ε)
          + ∑ i, ENNReal.ofReal (K i * G (m t i ω) (δ t ω + ε))
          + ∑ k, ENNReal.ofReal (cornerJump (Jc k) (Ls k) (sgap t k ω) (δ t ω + ε))) ∂P := by
        apply lintegral_mono_ae
        filter_upwards [hB t h] with ω hω
        have h1 : 0 ≤ ρbar * (δ t ω + ε) := mul_nonneg hρbar (hDnn ω)
        have h2 : ∀ i ∈ Finset.univ, 0 ≤ K i * G (m t i ω) (δ t ω + ε) :=
          fun i _ => mul_nonneg (hK i) (G_nonneg (hDnn ω))
        have h3 : ∀ k ∈ Finset.univ, 0 ≤ cornerJump (Jc k) (Ls k) (sgap t k ω) (δ t ω + ε) :=
          fun k _ => cornerJump_nonneg (hJc k) _ _ _
        rw [← ENNReal.ofReal_mul hρbar, ← ENNReal.ofReal_sum_of_nonneg h2,
          ← ENNReal.ofReal_sum_of_nonneg h3,
          ← ENNReal.ofReal_add h1 (Finset.sum_nonneg h2),
          ← ENNReal.ofReal_add (add_nonneg h1 (Finset.sum_nonneg h2)) (Finset.sum_nonneg h3)]
        exact ENNReal.ofReal_le_ofReal hω
    _ = ENNReal.ofReal ρbar * X + ∑ i, ∫⁻ ω, ENNReal.ofReal (K i * G (m t i ω) (δ t ω + ε)) ∂P
          + ∑ k, ∫⁻ ω, ENNReal.ofReal (cornerJump (Jc k) (Ls k) (sgap t k ω) (δ t ω + ε)) ∂P := by
        rw [lintegral_add_right _ hCsum, lintegral_add_left (hDmeas'.const_mul _),
          lintegral_const_mul _ hDmeas', lintegral_finset_sum _ (fun i _ => hGimeas i),
          lintegral_finset_sum _ (fun k _ => hCmeas k)]
    _ ≤ ENNReal.ofReal ρbar * X + ∑ i, ENNReal.ofReal (K i * kappa (p i) (M i)) * X
          + ∑ k, ENNReal.ofReal (Jc k * kappaC (ps k) (S k) (Ls k)) * X :=
        add_le_add (add_le_add le_rfl (Finset.sum_le_sum fun i _ => hGi i))
          (Finset.sum_le_sum fun k _ => hCk k)
    _ = ENNReal.ofReal (ρbar + ∑ i, K i * kappa (p i) (M i)
          + ∑ k, Jc k * kappaC (ps k) (S k) (Ls k)) * X := by
        rw [← Finset.sum_mul, ← Finset.sum_mul, ← add_mul, ← add_mul,
          ← ENNReal.ofReal_sum_of_nonneg hsum, ← ENNReal.ofReal_sum_of_nonneg hsumC,
          ← ENNReal.ofReal_add hρbar (Finset.sum_nonneg hsum),
          ← ENNReal.ofReal_add (add_nonneg hρbar (Finset.sum_nonneg hsum))
            (Finset.sum_nonneg hsumC)]

end ContactDrift
