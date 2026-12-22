import Mathlib

/-!
# Basic definitions

`G m D` is the event gain of `proof/PROOF_1D.md`, Lemma 2: `min (√D, D / √|m|)` for
`m ≠ 0`, and `√D` at `m = 0`. Here `m` is the
expert's grazing margin at a contact event and `D` the incoming deviation.

At `m = 0` the current hand proof simply defines `G(0, D) = √D`; the formula
`min (√D, D / √|m|)` is undefined there and is not read with division by zero
giving `0` or `+∞`. Lean's division gives `D / 0 = 0`, so the definition splits
on `m = 0` to keep that convention.

`Real.sqrt` is `0` on negative numbers, so `Real.sqrt h = Real.sqrt (max h 0)`: the Lean square root
of a margin is the hand proof's `sqrt(h+)`.
-/

namespace ContactDrift

/-- The event gain: `G(m, D) = min (√D, D / √|m|)` for `m ≠ 0`, with `G(0, D) = √D`. -/
noncomputable def G (m D : ℝ) : ℝ :=
  if m = 0 then Real.sqrt D else min (Real.sqrt D) (D / Real.sqrt |m|)

lemma G_le_sqrt (m D : ℝ) : G m D ≤ Real.sqrt D := by
  unfold G
  split_ifs
  · exact le_rfl
  · exact min_le_left _ _

lemma G_le_div {m D : ℝ} (hm : m ≠ 0) : G m D ≤ D / Real.sqrt |m| := by
  unfold G
  rw [ite_eq_right hm]
  exact min_le_right _ _

lemma G_nonneg {m D : ℝ} (hD : 0 ≤ D) : 0 ≤ G m D := by
  unfold G
  split_ifs
  · exact Real.sqrt_nonneg _
  · exact le_min (Real.sqrt_nonneg _) (div_nonneg hD (Real.sqrt_nonneg _))

lemma G_neg (m D : ℝ) : G (-m) D = G m D := by
  unfold G
  simp only [neg_eq_zero, abs_neg]

lemma G_zero_left (D : ℝ) : G 0 D = Real.sqrt D := by
  simp [G]

lemma measurable_G : Measurable (fun q : ℝ × ℝ => G q.1 q.2) := by
  unfold G
  have hs : MeasurableSet {q : ℝ × ℝ | q.1 = 0} :=
    measurable_fst (measurableSet_singleton (0 : ℝ))
  refine Measurable.ite hs ?_ ?_
  · exact Real.continuous_sqrt.measurable.comp measurable_snd
  · exact (Real.continuous_sqrt.measurable.comp measurable_snd).min
      (measurable_snd.div
        (Real.continuous_sqrt.measurable.comp (continuous_abs.measurable.comp measurable_fst)))

/-- The square root of the positive part equals Lean's square root. -/
lemma sqrt_max_zero (h : ℝ) : Real.sqrt (max h 0) = Real.sqrt h := by
  rcases le_total h 0 with hh | hh
  · rw [max_eq_right hh, Real.sqrt_zero, Real.sqrt_eq_zero'.2 hh]
  · rw [max_eq_left hh]

end ContactDrift
