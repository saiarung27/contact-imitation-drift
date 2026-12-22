import ContactDrift.Basic

/-!
# Lemma 2 of `proof/PROOF_1D.md`

If two apex heights `h₁, h₂` are both within `D` of the expert margin `m`, then
`|√(h₁⁺) - √(h₂⁺)| ≤ 2 G(m, D)`, where `G(0, D) = √D` by convention and
`G(m, D) = min (√D, D / √|m|)` for `m ≠ 0` (the `min` formula alone is undefined
at `m = 0`; in particular `G m D ≤ D / √|m|` holds only for `m ≠ 0`, hence
for almost every `m`).

The hand proof splits into four cases (`m ≥ 2D`, `m ≤ -D`, `-D < m < 2D`, and the
`1/2`-Hölder bound). The Lean proof follows the same cases. The constant `2` is the one stated
in the hand proof.
-/

namespace ContactDrift

open Real

/-- The square root is `1/2`-Hölder: `|√a - √b| ≤ √|a - b|` for `a, b ≥ 0`. -/
lemma abs_sqrt_sub_sqrt_le_sqrt_abs {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) :
    |√a - √b| ≤ √|a - b| := by
  wlog hba : b ≤ a generalizing a b
  · have := this hb ha (le_of_not_ge hba)
    rwa [abs_sub_comm, abs_sub_comm b a] at this
  have hsq : √b ≤ √a := Real.sqrt_le_sqrt hba
  rw [abs_of_nonneg (sub_nonneg.2 hsq), abs_of_nonneg (sub_nonneg.2 hba)]
  have hab : 0 ≤ a - b := sub_nonneg.2 hba
  have key : √a ≤ √(a - b) + √b := by
    rw [Real.sqrt_le_left (by positivity)]
    nlinarith [Real.sq_sqrt hab, Real.sq_sqrt hb,
      mul_nonneg (Real.sqrt_nonneg (a - b)) (Real.sqrt_nonneg b)]
  linarith

/-- Away from zero the square root is Lipschitz: if `a, b ≥ c > 0` then
`|√a - √b| ≤ |a - b| / (2 √c)`. -/
lemma abs_sqrt_sub_sqrt_le_of_ge {a b c : ℝ} (hc : 0 < c) (hca : c ≤ a) (hcb : c ≤ b) :
    |√a - √b| ≤ |a - b| / (2 * √c) := by
  have ha : 0 ≤ a := hc.le.trans hca
  have hb : 0 ≤ b := hc.le.trans hcb
  have hsa : √c ≤ √a := Real.sqrt_le_sqrt hca
  have hsb : √c ≤ √b := Real.sqrt_le_sqrt hcb
  have hc' : 0 < √c := Real.sqrt_pos.2 hc
  have hprod : (√a - √b) * (√a + √b) = a - b := by
    linear_combination (Real.sq_sqrt ha) - (Real.sq_sqrt hb)
  have key : |√a - √b| * (√a + √b) = |a - b| := by
    rw [← hprod, abs_mul, abs_of_pos (by linarith : 0 < √a + √b)]
  rw [le_div_iff₀ (by positivity), ← key]
  exact mul_le_mul_of_nonneg_left (by linarith) (abs_nonneg _)

/-- **Lemma 2.** If `|h₁ - m| ≤ D` and `|h₂ - m| ≤ D`, then
`|√(h₁⁺) - √(h₂⁺)| ≤ 2 G(m, D)`. -/
theorem lemma2 (h₁ h₂ m D : ℝ) (h₁m : |h₁ - m| ≤ D) (h₂m : |h₂ - m| ≤ D) :
    |√(max h₁ 0) - √(max h₂ 0)| ≤ 2 * G m D := by
  have hD : 0 ≤ D := (abs_nonneg _).trans h₁m
  set a := max h₁ 0 with ha_def
  set b := max h₂ 0 with hb_def
  have ha : 0 ≤ a := le_max_right _ _
  have hb : 0 ≤ b := le_max_right _ _
  -- the two clamped heights are within `2D` of each other
  have hab : |a - b| ≤ 2 * D := by
    refine (abs_max_sub_max_le_abs h₁ h₂ 0).trans ?_
    calc |h₁ - h₂| ≤ |h₁ - m| + |m - h₂| := abs_sub_le _ _ _
      _ = |h₁ - m| + |h₂ - m| := by rw [abs_sub_comm m h₂]
      _ ≤ 2 * D := by linarith
  -- case (i): the Hölder bound, valid always
  have hholder : |√a - √b| ≤ √(2 * D) :=
    (abs_sqrt_sub_sqrt_le_sqrt_abs ha hb).trans (Real.sqrt_le_sqrt hab)
  have h2D : √(2 * D) ≤ 2 * √D := by
    rw [Real.sqrt_le_left (by positivity)]
    nlinarith [Real.sq_sqrt hD]
  have bound1 : |√a - √b| ≤ 2 * √D := hholder.trans h2D
  by_cases hm : m = 0
  · simp only [G, hm, ite_true]
    exact bound1
  -- for `m ≠ 0` we also need `|√a - √b| ≤ 2 D / √|m|`
  have bound2 : |√a - √b| ≤ 2 * (D / √|m|) := by
    have hm' : 0 < |m| := abs_pos.2 hm
    have hsm : 0 < √|m| := Real.sqrt_pos.2 hm'
    rcases le_or_gt (2 * D) m with hbig | hsmall
    · -- case (ii): `m ≥ 2D`, both heights are at least `m / 2 ≥ m / 4 > 0`
      have hmpos : 0 < m := lt_of_le_of_ne (by linarith) (Ne.symm hm)
      have h1 : m / 4 ≤ a := by
        have : m - D ≤ h₁ := by linarith [neg_abs_le (h₁ - m)]
        exact le_trans (by linarith) (le_max_left h₁ 0 |>.trans' this)
      have h2 : m / 4 ≤ b := by
        have : m - D ≤ h₂ := by linarith [neg_abs_le (h₂ - m)]
        exact le_trans (by linarith) (le_max_left h₂ 0 |>.trans' this)
      have hq : 2 * √(m / 4) = √m := by
        rw [Real.sqrt_div' m (by norm_num : (0 : ℝ) ≤ 4)]
        have : √(4 : ℝ) = 2 := by
          rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]
        rw [this]
        ring
      calc |√a - √b| ≤ |a - b| / (2 * √(m / 4)) :=
            abs_sqrt_sub_sqrt_le_of_ge (by positivity) h1 h2
        _ = |a - b| / √|m| := by rw [hq, abs_of_pos hmpos]
        _ ≤ (2 * D) / √|m| := div_le_div_of_nonneg_right hab hsm.le
        _ = 2 * (D / √|m|) := by ring
    · rcases le_or_gt m (-D) with hneg | hmid
      · -- case (iii): `m ≤ -D`, both heights are `≤ 0`, so no impact for either
        have h1 : h₁ ≤ 0 := by linarith [le_abs_self (h₁ - m)]
        have h2 : h₂ ≤ 0 := by linarith [le_abs_self (h₂ - m)]
        have ha0 : a = 0 := max_eq_right h1
        have hb0 : b = 0 := max_eq_right h2
        rw [ha0, hb0, sub_self, abs_zero]
        positivity
      · -- case (iv): `-D < m < 2D`, so `|m| < 2D` and `√(2D) ≤ 2D / √|m|`
        have habs : |m| ≤ 2 * D := by
          rw [abs_le]
          constructor <;> linarith
        refine hholder.trans ?_
        rw [show 2 * (D / √|m|) = (2 * D) / √|m| by ring, le_div_iff₀ hsm,
          ← Real.sqrt_mul (by positivity)]
        rw [Real.sqrt_le_left (by positivity)]
        nlinarith [abs_nonneg m]
  simp only [G, hm, ite_false]
  rw [mul_min_of_nonneg _ _ (by norm_num : (0 : ℝ) ≤ 2)]
  exact le_min bound1 bound2

end ContactDrift
