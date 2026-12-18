import ContactDrift.WorstCase

/-!
# Average case: Theorem 2 and its corollary

Theorem 2 of `proof/PROOF_1D.md`. At a fixed event spacing `τ` that does not depend on `ε`, the
mean deviation stays of order `ε`, provided each event margin, given the incoming deviation, has
a density at most `p` on `[-M, M]` (assumption (AC)).

## How (AC) is stated

The hand proof's (AC) says: conditional on the incoming deviation `D_j`, the margin `m_j` has a
density at most `p` on `[-M, M]`. Here that is written with a Markov kernel `κ` (a regular
conditional law of `m_j` given `D_j`): the joint law of `(D_j, m_j)` is the law of `D_j`
composed with `κ`, and every `κ d` is at most `p` times Lebesgue measure on `[-M, M]`. Action
errors and everything else stay arbitrary; only this conditional law is constrained.

Event steps are a fixed set `ev`, as in the hand proof. Expectations are lower Lebesgue integrals
of `ENNReal.ofReal δ`, which equal the ordinary means for nonnegative deviations and need no
integrability side conditions.

## Corrections to the hand statement

* The hand proof states `E δ_t ≤ 2 (ρ̄ + K κ) A₀ ε` for all `t`. Before the first event the mean
  can reach `(A₀ - 1) ε`, which is larger when `ρ̄ + K κ < 1/2`. The Lean statement uses
  `max (2 (ρ̄ + K κ), 1) A₀ ε`; the two agree when `ρ̄ + K κ ≥ 1/2`.
* The key bound `E[G(m, D) | D] ≤ κ D` is proved for every `D > 0` by the single estimate
  `G ≤ D / √|m|`, so the hand proof's case split `D ≤ M` / `D > M` is not needed.
-/

namespace ContactDrift

open MeasureTheory ProbabilityTheory Real Set

/-- `κ = 4 p √M + 1 / √M`. -/
noncomputable def kappa (p M : ℝ) : ℝ := 4 * p * √M + 1 / √M

lemma kappa_nonneg {p M : ℝ} (hp : 0 ≤ p) : 0 ≤ kappa p M := by
  unfold kappa; positivity

lemma measurable_G_left (D : ℝ) : Measurable (fun m => G m D) :=
  measurable_G.comp (by fun_prop : Measurable fun m : ℝ => (m, D))

lemma intervalIntegrable_G {D : ℝ} (hD : 0 ≤ D) (a b : ℝ) :
    IntervalIntegrable (fun m => G m D) volume a b := by
  rw [intervalIntegrable_iff]
  refine Measure.integrableOn_of_bounded (M := √D) ?_
    (measurable_G_left D).aestronglyMeasurable ?_
  · exact measure_Ioc_lt_top.ne
  · filter_upwards with m
    rw [Real.norm_eq_abs, abs_of_nonneg (G_nonneg hD)]
    exact G_le_sqrt m D

/-- The integral of the event gain over `[-M, M]`: `∫_{-M}^{M} G(m, D) dm ≤ 4 D √M`. -/
theorem integral_G_le {D M : ℝ} (hD : 0 ≤ D) (hM : 0 < M) :
    ∫ m in (-M)..M, G m D ≤ 4 * D * √M := by
  have hI := intervalIntegrable_G hD
  have hsplit := intervalIntegral.integral_add_adjacent_intervals (hI (-M) 0) (hI 0 M)
  have hneg : ∫ m in (-M)..0, G m D = ∫ m in (0 : ℝ)..M, G m D := by
    have := intervalIntegral.integral_comp_neg (a := 0) (b := M) (fun m => G m D)
    simp only [G_neg, neg_zero] at this
    exact this.symm
  have hne : ∀ᵐ m ∂(volume.restrict (Icc (0 : ℝ) M)), m ≠ 0 := by
    apply ae_restrict_of_ae
    rw [ae_iff]
    simp
  have hright : ∫ m in (0 : ℝ)..M, G m D ≤ ∫ m in (0 : ℝ)..M, D * m ^ (-(1 / 2 : ℝ)) := by
    apply intervalIntegral.integral_mono_ae_restrict hM.le (hI 0 M)
    · exact (intervalIntegral.intervalIntegrable_rpow' (by norm_num)).const_mul D
    · filter_upwards [hne, ae_restrict_mem measurableSet_Icc] with m hm0 hmI
      have hmpos : 0 < m := lt_of_le_of_ne hmI.1 (Ne.symm hm0)
      calc G m D ≤ D / √|m| := G_le_div hm0
        _ = D * m ^ (-(1 / 2 : ℝ)) := by
          rw [abs_of_pos hmpos, Real.sqrt_eq_rpow, Real.rpow_neg hmpos.le, div_eq_mul_inv]
  have hcalc : ∫ m in (0 : ℝ)..M, D * m ^ (-(1 / 2 : ℝ)) = 2 * D * √M := by
    rw [intervalIntegral.integral_const_mul, integral_rpow (Or.inl (by norm_num))]
    have h1 : -(1 / 2 : ℝ) + 1 = 1 / 2 := by norm_num
    rw [h1, Real.zero_rpow (by norm_num), Real.sqrt_eq_rpow]
    ring
  linarith

/-- The same integral as a lower Lebesgue integral over `[-M, M]`. -/
theorem lintegral_Icc_G_le {D M : ℝ} (hD : 0 ≤ D) (hM : 0 < M) :
    ∫⁻ m in Icc (-M) M, ENNReal.ofReal (G m D) ≤ ENNReal.ofReal (4 * D * √M) := by
  have hint : IntegrableOn (fun m => G m D) (Icc (-M) M) := by
    rw [integrableOn_Icc_iff_integrableOn_Ioc]
    exact (intervalIntegrable_iff_integrableOn_Ioc_of_le (by linarith)).1
      (intervalIntegrable_G hD _ _)
  rw [← ofReal_integral_eq_lintegral_ofReal hint (ae_of_all _ (fun m => G_nonneg hD))]
  apply ENNReal.ofReal_le_ofReal
  rw [integral_Icc_eq_integral_Ioc, ← intervalIntegral.integral_of_le (by linarith)]
  exact integral_G_le hD hM

/-- **Key bound of Theorem 2.** If the law `μ` of the margin is a probability measure with
density at most `p` on `[-M, M]`, then `E[G(m, D)] ≤ κ D` with `κ = 4 p √M + 1 / √M`, for every
`D` (for `D < 0` both sides are `0`). -/
theorem lintegral_G_le_kappa {μ : Measure ℝ} [IsProbabilityMeasure μ] {p M : ℝ} (hp : 0 ≤ p)
    (hM : 0 < M)
    (hμ : μ.restrict (Icc (-M) M) ≤ ENNReal.ofReal p • volume.restrict (Icc (-M) M)) (D : ℝ) :
    ∫⁻ m, ENNReal.ofReal (G m D) ∂μ ≤ ENNReal.ofReal (kappa p M * D) := by
  rcases lt_or_le D 0 with hD | hD
  · have h0 : ∀ m, ENNReal.ofReal (G m D) = 0 := fun m =>
      ENNReal.ofReal_eq_zero.2 ((G_le_sqrt m D).trans (Real.sqrt_eq_zero'.2 hD.le).le)
    simp [h0]
  have hI : MeasurableSet (Icc (-M) M) := measurableSet_Icc
  have hsM : 0 < √M := Real.sqrt_pos.2 hM
  rw [← lintegral_add_compl _ hI]
  have h1 : ∫⁻ m in Icc (-M) M, ENNReal.ofReal (G m D) ∂μ
      ≤ ENNReal.ofReal p * ENNReal.ofReal (4 * D * √M) := by
    calc ∫⁻ m in Icc (-M) M, ENNReal.ofReal (G m D) ∂μ
        ≤ ∫⁻ m, ENNReal.ofReal (G m D) ∂(ENNReal.ofReal p • volume.restrict (Icc (-M) M)) :=
          lintegral_mono' hμ le_rfl
      _ = ENNReal.ofReal p * ∫⁻ m in Icc (-M) M, ENNReal.ofReal (G m D) := by
          rw [lintegral_smul_measure, smul_eq_mul]
      _ ≤ ENNReal.ofReal p * ENNReal.ofReal (4 * D * √M) := by
          gcongr
          exact lintegral_Icc_G_le hD hM
  have h2 : ∫⁻ m in (Icc (-M) M)ᶜ, ENNReal.ofReal (G m D) ∂μ ≤ ENNReal.ofReal (D / √M) := by
    calc ∫⁻ m in (Icc (-M) M)ᶜ, ENNReal.ofReal (G m D) ∂μ
        ≤ ∫⁻ m in (Icc (-M) M)ᶜ, ENNReal.ofReal (D / √M) ∂μ := by
          apply setLIntegral_mono measurable_const
          intro m hm
          apply ENNReal.ofReal_le_ofReal
          have hm' : M < |m| := by
            simp only [mem_compl_iff, mem_Icc, not_and_or, not_le] at hm
            rcases hm with h | h
            · rw [abs_of_neg (by linarith)]; linarith
            · rw [abs_of_pos (by linarith)]; exact h
          have hm0 : m ≠ 0 := by
            intro h; rw [h, abs_zero] at hm'; linarith
          calc G m D ≤ D / √|m| := G_le_div hm0
            _ ≤ D / √M := div_le_div_of_nonneg_left hD hsM (Real.sqrt_le_sqrt hm'.le)
      _ = ENNReal.ofReal (D / √M) * μ (Icc (-M) M)ᶜ := setLIntegral_const _ _
      _ ≤ ENNReal.ofReal (D / √M) * 1 := by gcongr; exact prob_le_one
      _ = ENNReal.ofReal (D / √M) := mul_one _
  calc ∫⁻ m in Icc (-M) M, ENNReal.ofReal (G m D) ∂μ
        + ∫⁻ m in (Icc (-M) M)ᶜ, ENNReal.ofReal (G m D) ∂μ
      ≤ ENNReal.ofReal p * ENNReal.ofReal (4 * D * √M) + ENNReal.ofReal (D / √M) :=
        add_le_add h1 h2
    _ = ENNReal.ofReal (kappa p M * D) := by
      rw [← ENNReal.ofReal_mul hp, ← ENNReal.ofReal_add (by positivity) (by positivity)]
      congr 1
      unfold kappa
      ring

/-- **Theorem 2 (average case).** Under (A), (B), (S) and (AC), at a fixed spacing with
`ρ^(τ-1) (ρ̄ + K κ) ≤ 1/2` (no dependence on `ε`), the mean deviation satisfies
`E δ_t ≤ max (2 (ρ̄ + K κ), 1) A₀ ε` for every `t`. The constant does not depend on `ε`, on the
horizon, or on the number of events. -/
theorem theorem2 {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω) [IsProbabilityMeasure P]
    (ev : ℕ → Prop) (δ m : ℕ → Ω → ℝ) {ρ b ρbar K ε p M : ℝ} {τ : ℕ}
    (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hK : 0 ≤ K) (hε : 0 ≤ ε)
    (hp : 0 ≤ p) (hM : 0 < M)
    (hδmeas : ∀ t, Measurable (δ t)) (hmmeas : ∀ t, Measurable (m t))
    (hδnn : ∀ t ω, 0 ≤ δ t ω)
    (hδ0 : ∀ᵐ ω ∂P, δ 0 ω ≤ b / (1 - ρ) * ε)
    (hA : ∀ t, ¬ ev t → ∀ᵐ ω ∂P, δ (t + 1) ω ≤ ρ * δ t ω + b * ε)
    (hB : ∀ t, ev t → ∀ᵐ ω ∂P,
      δ (t + 1) ω ≤ ρbar * (δ t ω + ε) + K * G (m t ω) (δ t ω + ε))
    (hAC : ∀ t, ev t → ∃ κ : Kernel ℝ ℝ, IsMarkovKernel κ ∧
      (∀ d, (κ d).restrict (Icc (-M) M) ≤ ENNReal.ofReal p • volume.restrict (Icc (-M) M)) ∧
      P.map (fun ω => (δ t ω + ε, m t ω)) = (P.map (fun ω => δ t ω + ε)).compProd κ)
    (hS : ∀ i t, ev i → ev t → i < t → i + τ ≤ t)
    (hτ : ρ ^ (τ - 1) * (ρbar + K * kappa p M) ≤ 1 / 2) :
    ∀ t, ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P
      ≤ ENNReal.ofReal (max (2 * (ρbar + K * kappa p M)) 1 * A0 ρ b * ε) := by
  set s := b / (1 - ρ) * ε with hs_def
  set κc := kappa p M with hκc_def
  have hκ0 : 0 ≤ κc := kappa_nonneg hp
  set L := ρbar + K * κc with hL_def
  have hL : 0 ≤ L := by positivity
  have h1ρ : 0 < 1 - ρ := by linarith
  have hs : 0 ≤ s := by positivity
  have hbε : b * ε = (1 - ρ) * s := by rw [hs_def]; field_simp
  have hA0 : A0 ρ b * ε = s + ε := A0_mul ρ b ε
  set J := L * (2 * (s + ε)) with hJ_def
  have hJ : 0 ≤ J := by positivity
  have hτ' : ρ ^ (τ - 1) * J ≤ s + ε := by
    calc ρ ^ (τ - 1) * J = (ρ ^ (τ - 1) * L) * (2 * (s + ε)) := by rw [hJ_def]; ring
      _ ≤ 1 / 2 * (2 * (s + ε)) := mul_le_mul_of_nonneg_right hτ (by positivity)
      _ = s + ε := by ring
  have hev := envelope_event (ev := ev) hρ0 hρ1.le hs hJ hε hS hτ'
  have hBnn := envelope_nonneg (ev := ev) (J := J) hρ0 hρ1.le hs hJ
  have main : ∀ t, ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P ≤ ENNReal.ofReal (envelope ev ρ s J t) := by
    intro t
    induction t with
    | zero =>
      calc ∫⁻ ω, ENNReal.ofReal (δ 0 ω) ∂P ≤ ∫⁻ _, ENNReal.ofReal s ∂P :=
            lintegral_mono_ae (hδ0.mono fun ω h => ENNReal.ofReal_le_ofReal h)
        _ = ENNReal.ofReal (envelope ev ρ s J 0) := by
            rw [lintegral_const, measure_univ, mul_one, envelope_zero]
    | succ t ih =>
      by_cases h : ev t
      · rw [envelope_succ_of_ev h]
        obtain ⟨κ, hκM, hκd, hlaw⟩ := hAC t h
        haveI := hκM
        set B := envelope ev ρ s J t with hB_def
        have hX : 0 ≤ B + ε := by linarith [hBnn t]
        have hD : B + ε ≤ 2 * (s + ε) := hev t h
        have hDmeas : Measurable (fun ω => δ t ω + ε) := (hδmeas t).add_const ε
        have hDmeas' : Measurable (fun ω => ENNReal.ofReal (δ t ω + ε)) :=
          ENNReal.measurable_ofReal.comp hDmeas
        -- mean incoming deviation
        have hED : ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P ≤ ENNReal.ofReal (B + ε) := by
          calc ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P
              = ∫⁻ ω, (ENNReal.ofReal (δ t ω) + ENNReal.ofReal ε) ∂P := by
                congr 1; funext ω; rw [ENNReal.ofReal_add (hδnn t ω) hε]
            _ = ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P + ENNReal.ofReal ε := by
                rw [lintegral_add_right _ measurable_const, lintegral_const, measure_univ, mul_one]
            _ ≤ ENNReal.ofReal B + ENNReal.ofReal ε := by gcongr
            _ = ENNReal.ofReal (B + ε) := (ENNReal.ofReal_add (hBnn t) hε).symm
        -- mean event gain, through the conditional law (AC)
        have hpair : Measurable (fun ω => (δ t ω + ε, m t ω)) := hDmeas.prodMk (hmmeas t)
        have hGmeas : Measurable (fun q : ℝ × ℝ => ENNReal.ofReal (G q.2 q.1)) :=
          ENNReal.measurable_ofReal.comp (measurable_G.comp measurable_swap)
        have hEG : ∫⁻ ω, ENNReal.ofReal (G (m t ω) (δ t ω + ε)) ∂P
            ≤ ENNReal.ofReal κc * ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P := by
          calc ∫⁻ ω, ENNReal.ofReal (G (m t ω) (δ t ω + ε)) ∂P
              = ∫⁻ q, ENNReal.ofReal (G q.2 q.1) ∂(P.map (fun ω => (δ t ω + ε, m t ω))) :=
                (lintegral_map hGmeas hpair).symm
            _ = ∫⁻ q, ENNReal.ofReal (G q.2 q.1)
                  ∂((P.map (fun ω => δ t ω + ε)).compProd κ) := by rw [hlaw]
            _ = ∫⁻ d, ∫⁻ y, ENNReal.ofReal (G y d) ∂(κ d) ∂(P.map (fun ω => δ t ω + ε)) :=
                Measure.lintegral_compProd hGmeas
            _ ≤ ∫⁻ d, ENNReal.ofReal (κc * d) ∂(P.map (fun ω => δ t ω + ε)) :=
                lintegral_mono fun d => lintegral_G_le_kappa hp hM (hκd d) d
            _ = ∫⁻ ω, ENNReal.ofReal (κc * (δ t ω + ε)) ∂P :=
                lintegral_map (ENNReal.measurable_ofReal.comp (measurable_const.mul measurable_id))
                  hDmeas
            _ = ENNReal.ofReal κc * ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P := by
                simp_rw [ENNReal.ofReal_mul hκ0]
                rw [lintegral_const_mul _ hDmeas']
        calc ∫⁻ ω, ENNReal.ofReal (δ (t + 1) ω) ∂P
            ≤ ∫⁻ ω, (ENNReal.ofReal ρbar * ENNReal.ofReal (δ t ω + ε)
                + ENNReal.ofReal K * ENNReal.ofReal (G (m t ω) (δ t ω + ε))) ∂P := by
              apply lintegral_mono_ae
              filter_upwards [hB t h] with ω hω
              have hDω : 0 ≤ δ t ω + ε := by linarith [hδnn t ω]
              rw [← ENNReal.ofReal_mul hρbar, ← ENNReal.ofReal_mul hK,
                ← ENNReal.ofReal_add (mul_nonneg hρbar hDω) (mul_nonneg hK (G_nonneg hDω))]
              exact ENNReal.ofReal_le_ofReal hω
          _ = ENNReal.ofReal ρbar * ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P
                + ENNReal.ofReal K * ∫⁻ ω, ENNReal.ofReal (G (m t ω) (δ t ω + ε)) ∂P := by
              rw [lintegral_add_left (hDmeas'.const_mul _), lintegral_const_mul _ hDmeas',
                lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
          _ ≤ ENNReal.ofReal ρbar * ENNReal.ofReal (B + ε)
                + ENNReal.ofReal K * (ENNReal.ofReal κc * ENNReal.ofReal (B + ε)) := by
              gcongr
              exact hEG.trans (by gcongr)
          _ = ENNReal.ofReal (L * (B + ε)) := by
              rw [← ENNReal.ofReal_mul hκ0, ← ENNReal.ofReal_mul hK, ← ENNReal.ofReal_mul hρbar,
                ← ENNReal.ofReal_add (mul_nonneg hρbar hX) (mul_nonneg hK (mul_nonneg hκ0 hX))]
              congr 1
              rw [hL_def]
              ring
          _ ≤ ENNReal.ofReal J :=
              ENNReal.ofReal_le_ofReal (by rw [hJ_def]; exact mul_le_mul_of_nonneg_left hD hL)
      · rw [envelope_succ_of_not h]
        calc ∫⁻ ω, ENNReal.ofReal (δ (t + 1) ω) ∂P
            ≤ ∫⁻ ω, (ENNReal.ofReal ρ * ENNReal.ofReal (δ t ω) + ENNReal.ofReal (b * ε)) ∂P := by
              apply lintegral_mono_ae
              filter_upwards [hA t h] with ω hω
              rw [← ENNReal.ofReal_mul hρ0,
                ← ENNReal.ofReal_add (mul_nonneg hρ0 (hδnn t ω)) (mul_nonneg hb hε)]
              exact ENNReal.ofReal_le_ofReal hω
          _ = ENNReal.ofReal ρ * ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P + ENNReal.ofReal (b * ε) := by
              rw [lintegral_add_right _ measurable_const,
                lintegral_const_mul' _ _ ENNReal.ofReal_ne_top,
                lintegral_const, measure_univ, mul_one]
          _ ≤ ENNReal.ofReal ρ * ENNReal.ofReal (envelope ev ρ s J t) + ENNReal.ofReal (b * ε) := by
              gcongr
          _ = ENNReal.ofReal (ρ * envelope ev ρ s J t + (1 - ρ) * s) := by
              rw [← ENNReal.ofReal_mul hρ0,
                ← ENNReal.ofReal_add (mul_nonneg hρ0 (hBnn t)) (mul_nonneg hb hε), hbε]
  intro t
  refine (main t).trans (ENNReal.ofReal_le_ofReal ?_)
  have hse : 0 ≤ s + ε := by linarith
  calc envelope ev ρ s J t ≤ max J s := envelope_le_max hρ0 hρ1.le t
    _ ≤ max (2 * L) 1 * A0 ρ b * ε := by
      rw [mul_assoc, hA0]
      apply max_le
      · calc J = 2 * L * (s + ε) := by rw [hJ_def]; ring
          _ ≤ max (2 * L) 1 * (s + ε) := mul_le_mul_of_nonneg_right (le_max_left _ _) hse
      · calc s ≤ 1 * (s + ε) := by linarith
          _ ≤ max (2 * L) 1 * (s + ε) := mul_le_mul_of_nonneg_right (le_max_right _ _) hse

/-- **Corollary (imitation gap).** If every per-step mean deviation is at most `C ε` (Theorem 2
gives `C = max (2 (ρ̄ + K κ), 1) A₀`) and the per-step cost is `L_c`-Lipschitz in the state, the
mean absolute difference of the total costs over `T` steps is at most `L_c T C ε`: linear in `ε`
and in the horizon. -/
theorem imitation_gap {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω)
    (δ cE cL : ℕ → Ω → ℝ) {Lc Cε : ℝ} (hLc : 0 ≤ Lc)
    (hδmeas : ∀ t, Measurable (δ t)) (hδnn : ∀ t ω, 0 ≤ δ t ω)
    (hmean : ∀ t, ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P ≤ ENNReal.ofReal Cε)
    (hc : ∀ t ω, |cL t ω - cE t ω| ≤ Lc * δ t ω) (T : ℕ) :
    ∫⁻ ω, ENNReal.ofReal |∑ t ∈ Finset.range T, (cL t ω - cE t ω)| ∂P
      ≤ ENNReal.ofReal (Lc * T * Cε) := by
  calc ∫⁻ ω, ENNReal.ofReal |∑ t ∈ Finset.range T, (cL t ω - cE t ω)| ∂P
      ≤ ∫⁻ ω, ∑ t ∈ Finset.range T, ENNReal.ofReal (Lc * δ t ω) ∂P := by
        apply lintegral_mono
        intro ω
        dsimp only
        rw [← ENNReal.ofReal_sum_of_nonneg (fun t _ => mul_nonneg hLc (hδnn t ω))]
        apply ENNReal.ofReal_le_ofReal
        exact (Finset.abs_sum_le_sum_abs _ _).trans (Finset.sum_le_sum fun t _ => hc t ω)
    _ = ∑ t ∈ Finset.range T, ∫⁻ ω, ENNReal.ofReal (Lc * δ t ω) ∂P :=
        lintegral_finset_sum _ (fun t _ => ENNReal.measurable_ofReal.comp ((hδmeas t).const_mul Lc))
    _ ≤ ∑ _t ∈ Finset.range T, ENNReal.ofReal Lc * ENNReal.ofReal Cε := by
        apply Finset.sum_le_sum
        intro t _
        simp_rw [ENNReal.ofReal_mul hLc]
        rw [lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
        gcongr
        exact hmean t
    _ = ENNReal.ofReal (Lc * T * Cε) := by
        rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
        rcases le_or_lt 0 Cε with hC | hC
        · rw [← ENNReal.ofReal_natCast, ← ENNReal.ofReal_mul hLc,
            ← ENNReal.ofReal_mul (Nat.cast_nonneg _)]
          congr 1; ring
        · rw [ENNReal.ofReal_of_nonpos hC.le, mul_zero, mul_zero,
            ENNReal.ofReal_of_nonpos (mul_nonpos_of_nonneg_of_nonpos (by positivity) hC.le)]

end ContactDrift
