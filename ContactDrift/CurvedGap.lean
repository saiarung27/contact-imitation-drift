import ContactDrift.CurvedApex

/-!
# Curved walls, part 2: from a trajectory's gap function to the impact

Along a free (wall-removed) trajectory on `[t₀, t₁]`, the gap to the wall `y(t)` (admissible side
`y ≤ 0`) has `y' = dy`, `dy' = -A`, with curvature `A ∈ [a_L, a_U]` (`Gap`). The structure itself
does not assume `a_L > 0`: that strict bound is a hypothesis of the impact and comparison lemmas
that need it, while apex-maximum results such as `le_apex_all` allow `a_L ≥ 0`. A window `W` and
an apex height `H` appear only in the lemmas that state them. Smoothness alone does not supply
these bounds.

Proved here:

* `toApex`: seen backwards from an apex `s` (`dy s = 0`), the gap is an `ApexRun`;
* `impact_exists`, `first_contact`: if the apex height `H = y(s)` is positive and the window is long
  enough, the gap reaches `0` at a backward time `u`, and it is negative just before (in forward
  time), so `s - u` is the first contact in the window;
* `apex_time_compare`: apex times of two runs whose gap velocities differ by at most `e₁` are within
  `e₁ / a_L`;
* `impact_compare`: impact speeds `Sᵢ = dyᵢ(τᵢ)` and impact times `τᵢ` of two runs satisfy
  `|S₁ - S₂| ≤ a_U (√(2a_U)/a_L) (|√H₁ - √H₂| + e √H₂ / a_L) + e √(2 H₂ / a_L)` and
  `|τ₁ - τ₂| ≤ e₁ / a_L + (√(2a_U)/a_L) (|√H₁ - √H₂| + e √H₂ / a_L)`,
  with `e = e₂ + C_A e₁ / a_L`, where `e₂` bounds the curvature difference and `C_A` is a Lipschitz
  constant of the curvature in time.
-/

namespace ContactDrift.Curved

open Real Set

/-- The gap to the wall along one free trajectory on `[t₀, t₁]`. -/
structure Gap (aL aU t₀ t₁ : ℝ) where
  y : ℝ → ℝ
  dy : ℝ → ℝ
  A : ℝ → ℝ
  hy : ∀ t ∈ Icc t₀ t₁, HasDerivAt y (dy t) t
  hdy : ∀ t ∈ Icc t₀ t₁, HasDerivAt dy (-A t) t
  AL : ∀ t ∈ Icc t₀ t₁, aL ≤ A t
  AU : ∀ t ∈ Icc t₀ t₁, A t ≤ aU

namespace Gap

variable {aL aU t₀ t₁ : ℝ}

lemma mem_of_window {s W w : ℝ} (hs : s ∈ Icc t₀ t₁) (hW : t₀ ≤ s - W) (hw : w ∈ Icc 0 W) :
    s - w ∈ Icc t₀ t₁ :=
  ⟨by linarith [hw.2], by linarith [hw.1, hs.2]⟩

variable (γ : Gap aL aU t₀ t₁)

/-- The gap seen backwards from the apex `s`: an `ApexRun` on `[0, W]`. -/
noncomputable def toApex {s W : ℝ} (hs : s ∈ Icc t₀ t₁) (hW : t₀ ≤ s - W) (hapex : γ.dy s = 0) :
    ApexRun aL aU W where
  h := fun w => γ.y s - γ.y (s - w)
  β := fun w => γ.dy (s - w)
  B := fun w => γ.A (s - w)
  h0 := by simp
  β0 := by simpa using hapex
  dh := fun w hw => by
    have := ((γ.hy (s - w) (mem_of_window hs hW hw)).comp_const_sub s w).const_sub (γ.y s)
    simpa using this
  dβ := fun w hw => by
    have := (γ.hdy (s - w) (mem_of_window hs hW hw)).comp_const_sub s w
    simpa using this
  BL := fun w hw => γ.AL _ (mem_of_window hs hW hw)
  BU := fun w hw => γ.AU _ (mem_of_window hs hW hw)

/-- **The impact exists.** If the apex height `H = y(s)` is positive and `H ≤ a_L W² / 2`, the gap
reaches `0` at some backward time `u ∈ [0, W]`. -/
theorem impact_exists {s W : ℝ} (hs : s ∈ Icc t₀ t₁) (hW : t₀ ≤ s - W) (hapex : γ.dy s = 0)
    (hW0 : 0 ≤ W) (hH : 0 ≤ γ.y s) (hWH : γ.y s ≤ aL * W ^ 2 / 2) :
    ∃ u ∈ Icc 0 W, γ.y (s - u) = 0 := by
  set r := γ.toApex hs hW hapex
  have hcont : ContinuousOn r.h (Icc 0 W) := fun w hw =>
    (r.dh w hw).continuousAt.continuousWithinAt
  have hWmem : W ∈ Icc 0 W := ⟨hW0, le_rfl⟩
  have hlow : r.h 0 ≤ γ.y s := by rw [r.h0]; exact hH
  have hhigh : γ.y s ≤ r.h W := hWH.trans (r.h_ge hWmem)
  obtain ⟨u, hu, hhu⟩ := intermediate_value_Icc hW0 hcont ⟨hlow, hhigh⟩
  refine ⟨u, hu, ?_⟩
  have : γ.y s - γ.y (s - u) = γ.y s := hhu
  linarith

/-- **First contact.** If the gap is `0` at the backward time `u`, it is strictly negative at every
earlier time `s - w` with `u < w ≤ W`: no earlier contact in the window. -/
theorem first_contact (haL : 0 < aL) {s W u w : ℝ} (hs : s ∈ Icc t₀ t₁) (hW : t₀ ≤ s - W)
    (hapex : γ.dy s = 0) (hu : u ∈ Icc 0 W) (hw : w ∈ Icc 0 W) (huw : u < w)
    (hzero : γ.y (s - u) = 0) : γ.y (s - w) < 0 := by
  set r := γ.toApex hs hW hapex
  have hgap := r.h_gap hu hw huw.le
  have hpos : 0 < aL * (w ^ 2 - u ^ 2) / 2 := by
    have : u ^ 2 < w ^ 2 := by nlinarith [hu.1]
    have : 0 < w ^ 2 - u ^ 2 := by linarith
    positivity
  have : r.h w - r.h u = γ.y (s - u) - γ.y (s - w) := by
    show (γ.y s - γ.y (s - w)) - (γ.y s - γ.y (s - u)) = _
    ring
  linarith

/-- The apex is the highest point of the window. -/
theorem le_apex (haL : 0 ≤ aL) {s W w : ℝ} (hs : s ∈ Icc t₀ t₁) (hW : t₀ ≤ s - W)
    (hapex : γ.dy s = 0) (hw : w ∈ Icc 0 W) : γ.y (s - w) ≤ γ.y s := by
  have := (γ.toApex hs hW hapex).h_nonneg haL hw
  have h' : (γ.toApex hs hW hapex).h w = γ.y s - γ.y (s - w) := rfl
  linarith

/-- **Apex times of two runs.** If the gap velocities differ by at most `e₁`, the apex times differ
by at most `e₁ / a_L`. -/
theorem apex_time_compare (γ₁ γ₂ : Gap aL aU t₀ t₁) (haL : 0 < aL) {e₁ : ℝ}
    (he : ∀ t ∈ Icc t₀ t₁, |γ₁.dy t - γ₂.dy t| ≤ e₁) {s₁ s₂ : ℝ} (hs₁ : s₁ ∈ Icc t₀ t₁)
    (hs₂ : s₂ ∈ Icc t₀ t₁) (h₁ : γ₁.dy s₁ = 0) (h₂ : γ₂.dy s₂ = 0) : |s₁ - s₂| ≤ e₁ / aL := by
  have hm : MonotoneOn (fun t => -(γ₂.dy t + aL * t)) (Icc t₀ t₁) :=
    monotoneOn_of_hasDerivAt (f' := fun t => γ₂.A t - aL)
      (fun t ht => by
        have := ((γ₂.hdy t ht).add (hasDerivAt_const_mul_id aL t)).neg
        convert this using 1
        ring)
      (fun t ht => by dsimp only; linarith [γ₂.AL t ht])
  have hb := he s₁ hs₁
  rw [h₁, zero_sub, abs_neg] at hb
  rw [abs_le] at hb
  rw [le_div_iff₀ haL]
  rcases le_total s₁ s₂ with h | h
  · have := hm hs₁ hs₂ h
    simp only [h₂, zero_add, neg_le_neg_iff] at this
    rw [abs_of_nonpos (by linarith)]
    nlinarith
  · have := hm hs₂ hs₁ h
    simp only [h₂, zero_add, neg_le_neg_iff] at this
    rw [abs_of_nonneg (by linarith)]
    nlinarith

/-- The two runs' curvatures, each read backwards from its own apex, differ by at most
`e₂ + C_A |s₁ - s₂|`. -/
theorem curvature_compare (γ₁ γ₂ : Gap aL aU t₀ t₁) {e₂ CA : ℝ}
    (hA : ∀ t ∈ Icc t₀ t₁, |γ₁.A t - γ₂.A t| ≤ e₂)
    (hlip : ∀ t ∈ Icc t₀ t₁, ∀ t' ∈ Icc t₀ t₁, |γ₂.A t - γ₂.A t'| ≤ CA * |t - t'|)
    {s₁ s₂ W w : ℝ} (hs₁ : s₁ ∈ Icc t₀ t₁) (hs₂ : s₂ ∈ Icc t₀ t₁) (hW₁ : t₀ ≤ s₁ - W)
    (hW₂ : t₀ ≤ s₂ - W) (hw : w ∈ Icc 0 W) :
    |γ₁.A (s₁ - w) - γ₂.A (s₂ - w)| ≤ e₂ + CA * |s₁ - s₂| := by
  have m₁ := mem_of_window hs₁ hW₁ hw
  have m₂ := mem_of_window hs₂ hW₂ hw
  have := hlip _ m₁ _ m₂
  rw [show s₁ - w - (s₂ - w) = s₁ - s₂ by ring] at this
  calc |γ₁.A (s₁ - w) - γ₂.A (s₂ - w)|
      ≤ |γ₁.A (s₁ - w) - γ₂.A (s₁ - w)| + |γ₂.A (s₁ - w) - γ₂.A (s₂ - w)| := abs_sub_le _ _ _
    _ ≤ e₂ + CA * |s₁ - s₂| := add_le_add (hA _ m₁) this

/-- **Impact speeds and impact times of two runs** under the `Gap` curvature and window hypotheses. With
`Hᵢ = yᵢ(sᵢ)` the apex heights, `τᵢ = sᵢ - uᵢ` the impact times, `Sᵢ = dyᵢ(τᵢ)` the impact
speeds and `e = e₂ + C_A e₁ / a_L`:
`|S₁ - S₂| ≤ a_U (√(2a_U)/a_L) (|√H₁ - √H₂| + e √H₂ / a_L) + e √(2 H₂ / a_L)` and
`|τ₁ - τ₂| ≤ e₁ / a_L + (√(2a_U)/a_L) (|√H₁ - √H₂| + e √H₂ / a_L)`. -/
theorem impact_compare (γ₁ γ₂ : Gap aL aU t₀ t₁) (haL : 0 < aL) {e₁ e₂ CA W : ℝ}
    (he₁ : 0 ≤ e₁) (he₂ : 0 ≤ e₂) (hCA : 0 ≤ CA)
    (hdy : ∀ t ∈ Icc t₀ t₁, |γ₁.dy t - γ₂.dy t| ≤ e₁)
    (hA : ∀ t ∈ Icc t₀ t₁, |γ₁.A t - γ₂.A t| ≤ e₂)
    (hlip : ∀ t ∈ Icc t₀ t₁, ∀ t' ∈ Icc t₀ t₁, |γ₂.A t - γ₂.A t'| ≤ CA * |t - t'|)
    {s₁ s₂ u₁ u₂ : ℝ} (hs₁ : s₁ ∈ Icc t₀ t₁) (hs₂ : s₂ ∈ Icc t₀ t₁)
    (ha₁ : γ₁.dy s₁ = 0) (ha₂ : γ₂.dy s₂ = 0) (hW₁ : t₀ ≤ s₁ - W) (hW₂ : t₀ ≤ s₂ - W)
    (hu₁ : u₁ ∈ Icc 0 W) (hu₂ : u₂ ∈ Icc 0 W)
    (hz₁ : γ₁.y (s₁ - u₁) = 0) (hz₂ : γ₂.y (s₂ - u₂) = 0) :
    |γ₁.dy (s₁ - u₁) - γ₂.dy (s₂ - u₂)|
        ≤ aU * (√(2 * aU) / aL) * (|√(γ₁.y s₁) - √(γ₂.y s₂)|
            + (e₂ + CA * (e₁ / aL)) * √(γ₂.y s₂) / aL)
          + (e₂ + CA * (e₁ / aL)) * √(2 * γ₂.y s₂ / aL) ∧
    |(s₁ - u₁) - (s₂ - u₂)|
        ≤ e₁ / aL + √(2 * aU) / aL * (|√(γ₁.y s₁) - √(γ₂.y s₂)|
            + (e₂ + CA * (e₁ / aL)) * √(γ₂.y s₂) / aL) := by
  set r₁ := γ₁.toApex hs₁ hW₁ ha₁
  set r₂ := γ₂.toApex hs₂ hW₂ ha₂
  have hts := apex_time_compare γ₁ γ₂ haL hdy hs₁ hs₂ ha₁ ha₂
  set e := e₂ + CA * (e₁ / aL) with he_def
  have he : 0 ≤ e := by positivity
  have hB : ∀ w ∈ Icc 0 W, |r₁.B w - r₂.B w| ≤ e := by
    intro w hw
    have := curvature_compare γ₁ γ₂ hA hlip hs₁ hs₂ hW₁ hW₂ hw
    calc |r₁.B w - r₂.B w| = |γ₁.A (s₁ - w) - γ₂.A (s₂ - w)| := rfl
      _ ≤ e₂ + CA * |s₁ - s₂| := this
      _ ≤ e := by rw [he_def]; gcongr
  have hH₁ : r₁.h u₁ = γ₁.y s₁ := by
    show γ₁.y s₁ - γ₁.y (s₁ - u₁) = _
    rw [hz₁, sub_zero]
  have hH₂ : r₂.h u₂ = γ₂.y s₂ := by
    show γ₂.y s₂ - γ₂.y (s₂ - u₂) = _
    rw [hz₂, sub_zero]
  have hS := ApexRun.impact_speed_compare r₁ r₂ haL he hB hu₁ hu₂
  have hT := ApexRun.impact_time_compare r₁ r₂ haL he hB hu₁ hu₂
  rw [hH₁, hH₂] at hS hT
  refine ⟨hS, ?_⟩
  have haU : 0 < aU := lt_of_lt_of_le haL ((γ₁.AL s₁ hs₁).trans (γ₁.AU s₁ hs₁))
  have hc : 0 < aL / √(2 * aU) := div_pos haL (Real.sqrt_pos.2 (by positivity))
  have hdu : |u₁ - u₂|
      ≤ √(2 * aU) / aL * (|√(γ₁.y s₁) - √(γ₂.y s₂)| + e * √(γ₂.y s₂) / aL) := by
    rw [show √(2 * aU) / aL = 1 / (aL / √(2 * aU)) by field_simp, one_div_mul_eq_div,
      le_div_iff₀ hc, mul_comm]
    exact hT
  calc |(s₁ - u₁) - (s₂ - u₂)| = |(s₁ - s₂) - (u₁ - u₂)| := by ring_nf
    _ ≤ |s₁ - s₂| + |u₁ - u₂| := abs_sub _ _
    _ ≤ e₁ / aL + √(2 * aU) / aL * (|√(γ₁.y s₁) - √(γ₂.y s₂)| + e * √(γ₂.y s₂) / aL) :=
        add_le_add hts hdu

end Gap

end ContactDrift.Curved
