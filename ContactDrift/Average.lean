import ContactDrift.WorstCase

/-!
# Average case: Theorem 2 and its corollary

Theorem 2 of `proof/PROOF_1D.md`. Under (A) off events, (B) at events, (S)
event spacing and (I) the initial bound `δ 0 ≤ b / (1 - ρ) * ε` almost
surely, together with the positivity, measurability and non-negativity
hypotheses in the statement (`0 ≤ ρ < 1`, `0 ≤ b`, `0 ≤ ρ̄`, `0 ≤ K`,
`0 ≤ ε`, `0 ≤ p`, `0 < M`), at a fixed event spacing `τ` that does not
depend on `ε` and satisfies the contraction threshold
`ρ^(τ-1)(ρ̄ + Kκ) ≤ 1/2`, the mean deviation is at most of order `ε` as an upper bound, not exactly linear in `ε`, provided
each event margin, given the incoming deviation, has a density at most `p`
on `[-M, M]` (assumption (AC)). Fixed spacing alone is not enough: (AC) and
the threshold are part of the result.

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

* An earlier hand draft stated `E δ_t ≤ 2 (ρ̄ + K κ) A₀ ε` for all `t`. Before the first
  event the mean can reach `(A₀ - 1) ε`, which is larger when `ρ̄ + K κ < 1/2`. The Lean
  statement uses `max (2 (ρ̄ + K κ), 1) A₀ ε`, and the hand draft now uses that same
  corrected constant; the two agree with the old draft value when `ρ̄ + K κ ≥ 1/2`.
* The key bound `E[G(m, D) | D] ≤ κ D` is conditional, not unconditional: in the
  formal statement it needs assumption (AC) through the Markov kernel, `D ≥ 0`
  almost surely, measurability and non-negativity of the deviation, `p ≥ 0` and
  `M > 0`. Inside that statement it is proved for every `D > 0` by the single estimate
  `G m D ≤ D / √|m|`, which holds only for `m ≠ 0` (`G_le_div`; at `m = 0`,
  `G 0 D = √D` by convention and `D / √|m|` is not the bound) and hence for almost
  every `m`, which is all the integral uses. So the hand proof's case split
  `D ≤ M` / `D > M` is not needed.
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

/-- **Conditional-law bound.** If the joint law of `(D, Y)` is the law of `D` composed with a
kernel `κ`, and for every `d ≥ 0` the mean of a gain `g (d, ·)` under `κ d` is at most `c d`, then
`E[g (D, Y)] ≤ c E[D]`. Theorem 2 uses it with `g = G`; the corner term uses it with an
indicator. -/
lemma lintegral_comp_kernel_le {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω) [IsFiniteMeasure P]
    {D Y : Ω → ℝ} (hD : Measurable D) (hY : Measurable Y) (hDnn : ∀ ω, 0 ≤ D ω)
    (κ : Kernel ℝ ℝ) [IsSFiniteKernel κ]
    (hlaw : P.map (fun ω => (D ω, Y ω)) = (P.map D).compProd κ)
    {g : ℝ × ℝ → ENNReal} (hg : Measurable g) {c : ℝ} (hc : 0 ≤ c)
    (hbound : ∀ d, 0 ≤ d → ∫⁻ y, g (d, y) ∂(κ d) ≤ ENNReal.ofReal (c * d)) :
    ∫⁻ ω, g (D ω, Y ω) ∂P ≤ ENNReal.ofReal c * ∫⁻ ω, ENNReal.ofReal (D ω) ∂P := by
  have hpair : Measurable (fun ω => (D ω, Y ω)) := hD.prodMk hY
  have hae : ∀ᵐ d ∂(P.map D), 0 ≤ d := by
    rw [ae_map_iff hD.aemeasurable measurableSet_Ici]
    exact ae_of_all _ hDnn
  calc ∫⁻ ω, g (D ω, Y ω) ∂P = ∫⁻ q, g q ∂(P.map (fun ω => (D ω, Y ω))) :=
        (lintegral_map hg hpair).symm
    _ = ∫⁻ q, g q ∂((P.map D).compProd κ) := by rw [hlaw]
    _ = ∫⁻ d, ∫⁻ y, g (d, y) ∂(κ d) ∂(P.map D) := Measure.lintegral_compProd hg
    _ ≤ ∫⁻ d, ENNReal.ofReal (c * d) ∂(P.map D) := lintegral_mono_ae (hae.mono fun d hd => hbound d hd)
    _ = ∫⁻ ω, ENNReal.ofReal (c * D ω) ∂P :=
        lintegral_map (ENNReal.measurable_ofReal.comp (measurable_const.mul measurable_id)) hD
    _ = ENNReal.ofReal c * ∫⁻ ω, ENNReal.ofReal (D ω) ∂P := by
        simp_rw [ENNReal.ofReal_mul hc]
        exact lintegral_const_mul' _ _ ENNReal.ofReal_ne_top

/-- **Mean-level envelope.** If the deviation is non-negative and obeys (A)
off events and (I) `δ 0 ≤ b / (1 - ρ) * ε` almost surely, each event step
multiplies the mean incoming deviation by at most `L`, events are spaced by
`τ` as in (S), `ρ^(τ-1) L ≤ 1/2`, and `0 ≤ ρ < 1`, `0 ≤ b`, `0 ≤ ε`,
`0 ≤ L`, then `E δ_t ≤ max (2 L, 1) A₀ ε` for every `t`. Theorem 2 and its
several-contact version both reduce to this. -/
theorem mean_envelope {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω) [IsProbabilityMeasure P]
    (ev : ℕ → Prop) (δ : ℕ → Ω → ℝ) {ρ b ε L : ℝ} {τ : ℕ}
    (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b) (hε : 0 ≤ ε) (hL : 0 ≤ L)
    (hδnn : ∀ t ω, 0 ≤ δ t ω)
    (hδ0 : ∀ᵐ ω ∂P, δ 0 ω ≤ b / (1 - ρ) * ε)
    (hA : ∀ t, ¬ ev t → ∀ᵐ ω ∂P, δ (t + 1) ω ≤ ρ * δ t ω + b * ε)
    (hEv : ∀ t, ev t → ∫⁻ ω, ENNReal.ofReal (δ (t + 1) ω) ∂P
      ≤ ENNReal.ofReal L * ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P)
    (hS : ∀ i t, ev i → ev t → i < t → i + τ ≤ t)
    (hτ : ρ ^ (τ - 1) * L ≤ 1 / 2) :
    ∀ t, ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P ≤ ENNReal.ofReal (max (2 * L) 1 * A0 ρ b * ε) := by
  set s := b / (1 - ρ) * ε with hs_def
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
        set B := envelope ev ρ s J t with hB_def
        have hD : B + ε ≤ 2 * (s + ε) := hev t h
        have hED : ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P ≤ ENNReal.ofReal (B + ε) := by
          calc ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P
              = ∫⁻ ω, (ENNReal.ofReal (δ t ω) + ENNReal.ofReal ε) ∂P := by
                congr 1; funext ω; rw [ENNReal.ofReal_add (hδnn t ω) hε]
            _ = ∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P + ENNReal.ofReal ε := by
                rw [lintegral_add_right _ measurable_const, lintegral_const, measure_univ, mul_one]
            _ ≤ ENNReal.ofReal B + ENNReal.ofReal ε := by gcongr
            _ = ENNReal.ofReal (B + ε) := (ENNReal.ofReal_add (hBnn t) hε).symm
        calc ∫⁻ ω, ENNReal.ofReal (δ (t + 1) ω) ∂P
            ≤ ENNReal.ofReal L * ∫⁻ ω, ENNReal.ofReal (δ t ω + ε) ∂P := hEv t h
          _ ≤ ENNReal.ofReal L * ENNReal.ofReal (B + ε) := by gcongr
          _ = ENNReal.ofReal (L * (B + ε)) := (ENNReal.ofReal_mul hL).symm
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

/-- One event step of Theorem 2 in the mean: (B) and (AC) at step `t` give
`E δ_{t+1} ≤ (ρ̄ + K κ) E[δ_t + ε]`. -/
lemma event_mean_single {Ω : Type*} [MeasurableSpace Ω] (P : Measure Ω) [IsProbabilityMeasure P]
    {δt δt1 mt : Ω → ℝ} {ρbar K ε p M : ℝ} (hρbar : 0 ≤ ρbar) (hK : 0 ≤ K) (hε : 0 ≤ ε)
    (hp : 0 ≤ p) (hM : 0 < M) (hδm : Measurable δt) (hmm : Measurable mt) (hδnn : ∀ ω, 0 ≤ δt ω)
    (hBt : ∀ᵐ ω ∂P, δt1 ω ≤ ρbar * (δt ω + ε) + K * G (mt ω) (δt ω + ε))
    (κ : Kernel ℝ ℝ) [IsMarkovKernel κ]
    (hκd : ∀ d, (κ d).restrict (Icc (-M) M) ≤ ENNReal.ofReal p • volume.restrict (Icc (-M) M))
    (hlaw : P.map (fun ω => (δt ω + ε, mt ω)) = (P.map (fun ω => δt ω + ε)).compProd κ) :
    ∫⁻ ω, ENNReal.ofReal (δt1 ω) ∂P
      ≤ ENNReal.ofReal (ρbar + K * kappa p M) * ∫⁻ ω, ENNReal.ofReal (δt ω + ε) ∂P := by
  have hDmeas : Measurable (fun ω => δt ω + ε) := hδm.add_const ε
  have hDmeas' : Measurable (fun ω => ENNReal.ofReal (δt ω + ε)) :=
    ENNReal.measurable_ofReal.comp hDmeas
  have hDnn : ∀ ω, 0 ≤ δt ω + ε := fun ω => by linarith [hδnn ω]
  have hκ0 : 0 ≤ kappa p M := kappa_nonneg hp
  have hEG := lintegral_comp_kernel_le P hDmeas hmm hDnn κ hlaw
    (g := fun q => ENNReal.ofReal (G q.2 q.1))
    (ENNReal.measurable_ofReal.comp (measurable_G.comp measurable_swap)) hκ0
    (fun d _ => lintegral_G_le_kappa hp hM (hκd d) d)
  calc ∫⁻ ω, ENNReal.ofReal (δt1 ω) ∂P
      ≤ ∫⁻ ω, (ENNReal.ofReal ρbar * ENNReal.ofReal (δt ω + ε)
          + ENNReal.ofReal K * ENNReal.ofReal (G (mt ω) (δt ω + ε))) ∂P := by
        apply lintegral_mono_ae
        filter_upwards [hBt] with ω hω
        rw [← ENNReal.ofReal_mul hρbar, ← ENNReal.ofReal_mul hK,
          ← ENNReal.ofReal_add (mul_nonneg hρbar (hDnn ω)) (mul_nonneg hK (G_nonneg (hDnn ω)))]
        exact ENNReal.ofReal_le_ofReal hω
    _ = ENNReal.ofReal ρbar * ∫⁻ ω, ENNReal.ofReal (δt ω + ε) ∂P
          + ENNReal.ofReal K * ∫⁻ ω, ENNReal.ofReal (G (mt ω) (δt ω + ε)) ∂P := by
        rw [lintegral_add_left (hDmeas'.const_mul _), lintegral_const_mul _ hDmeas',
          lintegral_const_mul' _ _ ENNReal.ofReal_ne_top]
    _ ≤ ENNReal.ofReal ρbar * ∫⁻ ω, ENNReal.ofReal (δt ω + ε) ∂P
          + ENNReal.ofReal K * (ENNReal.ofReal (kappa p M) * ∫⁻ ω, ENNReal.ofReal (δt ω + ε) ∂P) := by
        gcongr
    _ = ENNReal.ofReal (ρbar + K * kappa p M) * ∫⁻ ω, ENNReal.ofReal (δt ω + ε) ∂P := by
        rw [← mul_assoc, ← ENNReal.ofReal_mul hK, ← add_mul,
          ← ENNReal.ofReal_add hρbar (mul_nonneg hK hκ0)]

/-- **Theorem 2 (average case).** Under (A), (B), (S), (I) and (AC), with
`0 ≤ ρ < 1`, `0 ≤ b`, `0 ≤ ρ̄`, `0 ≤ K`, `0 ≤ ε`, `0 ≤ p`, `0 < M`,
measurability and non-negativity of the deviation process, at a fixed
spacing with `ρ^(τ-1) (ρ̄ + K κ) ≤ 1/2` (no dependence on `ε`), the mean
deviation satisfies `E δ_t ≤ max (2 (ρ̄ + K κ), 1) A₀ ε` for every `t`. The
constant does not depend on `ε`, on the horizon, or on the number of
events. -/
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
  have hκ0 : 0 ≤ kappa p M := kappa_nonneg hp
  refine mean_envelope P ev δ hρ0 hρ1 hb hε (by positivity) hδnn hδ0 hA ?_ hS hτ
  intro t h
  obtain ⟨κ, hκM, hκd, hlaw⟩ := hAC t h
  haveI := hκM
  exact event_mean_single P hρbar hK hε hp hM (hδmeas t) (hmmeas t) (hδnn t) (hB t h) κ hκd hlaw

/-- **Corollary (imitation gap).** The formal hypotheses are `0 ≤ Lc`,
measurability and non-negativity of the deviation `δ`, a per-step mean bound
`∫⁻ ω, ENNReal.ofReal (δ t ω) ∂P ≤ ENNReal.ofReal Cε` for a single parameter
`Cε`, and the pointwise cost bound `|cL t ω - cE t ω| ≤ Lc * δ t ω`. The
conclusion is the upper bound `Lc * T * Cε`. Reading `Cε` as `C * ε` needs
`C ≥ 0` and `ε ≥ 0` as well; Theorem 2 then gives
`C = max (2 (ρ̄ + K κ), 1) A₀`. Lipschitz cost alone is not the hypothesis: it
gives the pointwise bound only when `δ t ω` bounds the state distance. The
bound is at most linear in `ε` and in the horizon, not an exact rate. -/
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
