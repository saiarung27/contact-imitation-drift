import ContactDrift.SqrtBound

/-!
# Curved walls, part 1: a graze seen from its apex

General dynamics near a graze: along a free (wall-removed) trajectory the gap to the wall `y(t)`
reaches a maximum `H` at the apex time `t*`. Going backwards from the apex by `w`, write

* `h(w) = H - y(t* - w)`: the height below the apex,
* `β(w) = y'(t* - w)`: the normal speed towards the wall,
* `B(w) = -y''(t* - w)`: the curvature of the gap, recorded as lying in `[a_L, a_U]`. The
  structure does not itself assume `a_L > 0`; the comparison lemmas that divide by `a_L` state
  that hypothesis, and apex-maximum results allow `a_L ≥ 0`.

So `h(0) = 0`, `β(0) = 0`, `h' = β`, `β' = B` on the window recorded by the structure. This is
all `ApexRun` records. It does not by itself prove a physical curved-wall composition theorem, and
an apex height `H`, an impact time `u` and a window length appear only in the lemmas that state
them. Where such a lemma assumes `H > 0` and a long enough window, the impact happens at the
backward time `u` with `h(u) = H`, with normal speed `S = β(u)`.

Proved here:

* `β_ge`, `β_le`, `h_ge`, `h_le`: `a_L w ≤ β(w) ≤ a_U w` and `a_L w²/2 ≤ h(w) ≤ a_U w²/2`;
* `sqrt_h_gap`: `√h` grows at least linearly, `√h(w') - √h(w) ≥ (a_L / √(2 a_U)) (w' - w)`;
* for two runs whose curvatures differ by at most `e`:
  `β_diff` (`|β₁ - β₂| ≤ e w`), `h_diff` (`|h₁ - h₂| ≤ e w²/2`),
  `impact_time_compare`: `(a_L / √(2 a_U)) |u₁ - u₂| ≤ |√H₁ - √H₂| + e √H₂ / a_L`,
  `impact_speed_compare`:
  `|S₁ - S₂| ≤ a_U (√(2 a_U) / a_L) (|√H₁ - √H₂| + e √H₂ / a_L) + e √(2 H₂ / a_L)`.

The last two are the core of the curved-wall event bound. Solved for the time
difference, the error term is proportional to `e √H₂` with coefficient
`√(2 a_U) / a_L^2`; the speed bound carries the same form with an extra `a_U`
factor, together with `e √(2 H₂ / a_L)`. So any constant `K` in a clean reading
`K |√H₁ - √H₂|` plus a term linear in `e` alone would depend on `H₂`, unless `H₂` is bounded
above as an extra hypothesis.
-/

namespace ContactDrift.Curved

open Real Set

/-- A function whose derivative is nonnegative on `[a, b]` is monotone there. -/
lemma monotoneOn_of_hasDerivAt {f f' : ℝ → ℝ} {a b : ℝ}
    (hd : ∀ x ∈ Icc a b, HasDerivAt f (f' x) x) (hnn : ∀ x ∈ Icc a b, 0 ≤ f' x) :
    MonotoneOn f (Icc a b) := by
  apply monotoneOn_of_deriv_nonneg (convex_Icc a b)
  · intro x hx
    exact (hd x hx).continuousAt.continuousWithinAt
  · intro x hx
    rw [interior_Icc] at hx
    exact (hd x (Ioo_subset_Icc_self hx)).differentiableAt.differentiableWithinAt
  · intro x hx
    rw [interior_Icc] at hx
    rw [(hd x (Ioo_subset_Icc_self hx)).deriv]
    exact hnn x (Ioo_subset_Icc_self hx)

lemma hasDerivAt_const_mul_id (c x : ℝ) : HasDerivAt (fun y => c * y) c x := by
  simpa using (hasDerivAt_id x).const_mul c

lemma hasDerivAt_half_sq (c x : ℝ) : HasDerivAt (fun y => c * y ^ 2 / 2) (c * x) x := by
  have := ((hasDerivAt_pow 2 x).const_mul c).div_const 2
  convert this using 1
  push_cast
  ring

/-- `|√x - √y| ≤ |x - y| / √y` for `x ≥ 0`, `y > 0`. -/
lemma abs_sqrt_sub_sqrt_le_div {x y : ℝ} (hx : 0 ≤ x) (hy : 0 < y) :
    |√x - √y| ≤ |x - y| / √y := by
  have hsy : 0 < √y := Real.sqrt_pos.2 hy
  have hprod : (√x - √y) * (√x + √y) = x - y := by
    linear_combination (Real.sq_sqrt hx) - (Real.sq_sqrt hy.le)
  have key : |√x - √y| * (√x + √y) = |x - y| := by
    rw [← hprod, abs_mul, abs_of_pos (by positivity : 0 < √x + √y)]
  rw [le_div_iff₀ hsy, ← key]
  exact mul_le_mul_of_nonneg_left (by linarith [Real.sqrt_nonneg x]) (abs_nonneg _)

/-- A graze seen backwards from its apex: height below the apex `h`, normal speed `β = h'`,
curvature `B = β'` in `[a_L, a_U]` on the window `[0, W]`. -/
structure ApexRun (aL aU W : ℝ) where
  h : ℝ → ℝ
  β : ℝ → ℝ
  B : ℝ → ℝ
  h0 : h 0 = 0
  β0 : β 0 = 0
  dh : ∀ w ∈ Icc 0 W, HasDerivAt h (β w) w
  dβ : ∀ w ∈ Icc 0 W, HasDerivAt β (B w) w
  BL : ∀ w ∈ Icc 0 W, aL ≤ B w
  BU : ∀ w ∈ Icc 0 W, B w ≤ aU

namespace ApexRun

variable {aL aU W : ℝ} (r : ApexRun aL aU W)

lemma mem_zero {w : ℝ} (hw : w ∈ Icc 0 W) : (0 : ℝ) ∈ Icc 0 W := ⟨le_rfl, hw.1.trans hw.2⟩

theorem β_ge {w : ℝ} (hw : w ∈ Icc 0 W) : aL * w ≤ r.β w := by
  have hm : MonotoneOn (fun x => r.β x - aL * x) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => r.B x - aL)
      (fun x hx => (r.dβ x hx).sub (hasDerivAt_const_mul_id aL x))
      (fun x hx => by linarith [r.BL x hx])
  have := hm (mem_zero hw) hw hw.1
  simp only [r.β0, mul_zero, sub_zero] at this
  linarith

theorem β_le {w : ℝ} (hw : w ∈ Icc 0 W) : r.β w ≤ aU * w := by
  have hm : MonotoneOn (fun x => aU * x - r.β x) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => aU - r.B x)
      (fun x hx => (hasDerivAt_const_mul_id aU x).sub (r.dβ x hx))
      (fun x hx => by linarith [r.BU x hx])
  have := hm (mem_zero hw) hw hw.1
  simp only [r.β0, mul_zero, sub_zero] at this
  linarith

theorem h_ge {w : ℝ} (hw : w ∈ Icc 0 W) : aL * w ^ 2 / 2 ≤ r.h w := by
  have hm : MonotoneOn (fun x => r.h x - aL * x ^ 2 / 2) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => r.β x - aL * x)
      (fun x hx => (r.dh x hx).sub (hasDerivAt_half_sq aL x))
      (fun x hx => by linarith [r.β_ge hx])
  have := hm (mem_zero hw) hw hw.1
  simp only [r.h0] at this
  linarith

theorem h_le {w : ℝ} (hw : w ∈ Icc 0 W) : r.h w ≤ aU * w ^ 2 / 2 := by
  have hm : MonotoneOn (fun x => aU * x ^ 2 / 2 - r.h x) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => aU * x - r.β x)
      (fun x hx => (hasDerivAt_half_sq aU x).sub (r.dh x hx))
      (fun x hx => by linarith [r.β_le hx])
  have := hm (mem_zero hw) hw hw.1
  simp only [r.h0] at this
  linarith

/-- The height below the apex grows at least like `a_L w²/2` between any two backward times. -/
theorem h_gap {w w' : ℝ} (hw : w ∈ Icc 0 W) (hw' : w' ∈ Icc 0 W) (hle : w ≤ w') :
    aL * (w' ^ 2 - w ^ 2) / 2 ≤ r.h w' - r.h w := by
  have hm : MonotoneOn (fun x => r.h x - aL * x ^ 2 / 2) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => r.β x - aL * x)
      (fun x hx => (r.dh x hx).sub (hasDerivAt_half_sq aL x))
      (fun x hx => by linarith [r.β_ge hx])
  have := hm hw hw' hle
  simp only at this
  linarith

/-- The normal speed is `a_U`-Lipschitz in the backward time. -/
theorem β_lip (haL : 0 ≤ aL) {w w' : ℝ} (hw : w ∈ Icc 0 W) (hw' : w' ∈ Icc 0 W) :
    |r.β w' - r.β w| ≤ aU * |w' - w| := by
  have hm1 : MonotoneOn r.β (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := r.B) (fun x hx => r.dβ x hx)
      (fun x hx => haL.trans (r.BL x hx))
  have hm2 : MonotoneOn (fun x => aU * x - r.β x) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => aU - r.B x)
      (fun x hx => (hasDerivAt_const_mul_id aU x).sub (r.dβ x hx))
      (fun x hx => by linarith [r.BU x hx])
  rcases le_total w w' with h | h
  · have a1 := hm1 hw hw' h
    have a2 := hm2 hw hw' h
    simp only at a2
    rw [abs_of_nonneg (by linarith), abs_of_nonneg (by linarith)]
    linarith
  · have a1 := hm1 hw' hw h
    have a2 := hm2 hw' hw h
    simp only at a2
    rw [abs_of_nonpos (by linarith), abs_of_nonpos (by linarith)]
    linarith

lemma h_nonneg (haL : 0 ≤ aL) {w : ℝ} (hw : w ∈ Icc 0 W) : 0 ≤ r.h w :=
  le_trans (by positivity) (r.h_ge hw)

/-- No height below the apex means no backward time: `h(u) = 0` forces `u = 0`. -/
theorem eq_zero_of_h_eq_zero (haL : 0 < aL) {u : ℝ} (hu : u ∈ Icc 0 W) (h0 : r.h u = 0) : u = 0 := by
  have := r.h_ge hu
  rw [h0] at this
  have hsq : u ^ 2 ≤ 0 := by nlinarith
  nlinarith [sq_nonneg u, hu.1]

/-- The backward time to depth `h(u)` is at most `√(2 h(u) / a_L)`. -/
theorem le_sqrt_two_h (haL : 0 < aL) {u : ℝ} (hu : u ∈ Icc 0 W) : u ≤ √(2 * r.h u / aL) := by
  have := r.h_ge hu
  apply Real.le_sqrt_of_sq_le
  rw [le_div_iff₀ haL]
  linarith

/-- **`√h` grows at least linearly.** `√h(w') - √h(w) ≥ (a_L / √(2 a_U)) (w' - w)`. -/
theorem sqrt_h_gap (haL : 0 < aL) {w w' : ℝ} (hw : w ∈ Icc 0 W) (hw' : w' ∈ Icc 0 W)
    (hle : w ≤ w') : aL / √(2 * aU) * (w' - w) ≤ √(r.h w') - √(r.h w) := by
  rcases eq_or_lt_of_le hle with heq | hlt
  · subst heq
    simp
  have haU : 0 < aU := lt_of_lt_of_le haL ((r.BL w hw).trans (r.BU w hw))
  have hX := r.h_ge hw'
  have hY := r.h_ge hw
  have hXu := r.h_le hw'
  have hYu := r.h_le hw
  have hgap := r.h_gap hw hw' hle
  set X := r.h w'
  set Y := r.h w
  have hX0 : 0 ≤ X := le_trans (by positivity) hX
  have hY0 : 0 ≤ Y := le_trans (by positivity) hY
  have hsX : √X ≤ √(aU / 2) * w' := by
    rw [show √(aU / 2) * w' = √(aU / 2 * w' ^ 2) by
      rw [Real.sqrt_mul (by positivity), Real.sqrt_sq hw'.1]]
    exact Real.sqrt_le_sqrt (by linarith)
  have hsY : √Y ≤ √(aU / 2) * w := by
    rw [show √(aU / 2) * w = √(aU / 2 * w ^ 2) by
      rw [Real.sqrt_mul (by positivity), Real.sqrt_sq hw.1]]
    exact Real.sqrt_le_sqrt (by linarith)
  have hw'pos : 0 < w' := lt_of_le_of_lt hw.1 hlt
  have hXpos : 0 < X := lt_of_lt_of_le (by positivity) hX
  have hsum : 0 < √X + √Y := by
    have := Real.sqrt_pos.2 hXpos
    have := Real.sqrt_nonneg Y
    linarith
  have hprod : (√X - √Y) * (√X + √Y) = X - Y := by
    linear_combination (Real.sq_sqrt hX0) - (Real.sq_sqrt hY0)
  have hc : √(aU / 2) / √(2 * aU) = 1 / 2 := by
    rw [← Real.sqrt_div' _ (by positivity : (0 : ℝ) ≤ 2 * aU),
      show aU / 2 / (2 * aU) = (1 / 2) ^ 2 by field_simp, Real.sqrt_sq (by norm_num)]
  have key : aL / √(2 * aU) * (w' - w) * (√X + √Y) ≤ (√X - √Y) * (√X + √Y) := by
    rw [hprod]
    calc aL / √(2 * aU) * (w' - w) * (√X + √Y)
        ≤ aL / √(2 * aU) * (w' - w) * (√(aU / 2) * (w' + w)) :=
          mul_le_mul_of_nonneg_left (by linarith)
            (mul_nonneg (div_nonneg haL.le (Real.sqrt_nonneg _)) (sub_nonneg.2 hle))
      _ = aL * (w' - w) * (w' + w) * (√(aU / 2) / √(2 * aU)) := by ring
      _ = aL * (w' ^ 2 - w ^ 2) / 2 := by rw [hc]; ring
      _ ≤ X - Y := hgap
  exact le_of_mul_le_mul_right key hsum

/-! ### Two runs -/

/-- Speeds of two runs whose curvatures differ by at most `e`: `|β₁ - β₂| ≤ e w`. -/
theorem β_diff (r₁ r₂ : ApexRun aL aU W) {e : ℝ} (hB : ∀ w ∈ Icc 0 W, |r₁.B w - r₂.B w| ≤ e)
    {w : ℝ} (hw : w ∈ Icc 0 W) : |r₁.β w - r₂.β w| ≤ e * w := by
  have hm1 : MonotoneOn (fun x => e * x - (r₁.β x - r₂.β x)) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => e - (r₁.B x - r₂.B x))
      (fun x hx => (hasDerivAt_const_mul_id e x).sub ((r₁.dβ x hx).sub (r₂.dβ x hx)))
      (fun x hx => by linarith [(abs_le.1 (hB x hx)).2])
  have hm2 : MonotoneOn (fun x => e * x + (r₁.β x - r₂.β x)) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => e + (r₁.B x - r₂.B x))
      (fun x hx => (hasDerivAt_const_mul_id e x).add ((r₁.dβ x hx).sub (r₂.dβ x hx)))
      (fun x hx => by linarith [(abs_le.1 (hB x hx)).1])
  have a1 := hm1 (mem_zero hw) hw hw.1
  have a2 := hm2 (mem_zero hw) hw hw.1
  simp only [r₁.β0, r₂.β0, mul_zero, sub_self, add_zero] at a1 a2
  rw [abs_le]
  constructor <;> linarith

/-- Heights of two runs whose curvatures differ by at most `e`: `|h₁ - h₂| ≤ e w² / 2`. -/
theorem h_diff (r₁ r₂ : ApexRun aL aU W) {e : ℝ} (hB : ∀ w ∈ Icc 0 W, |r₁.B w - r₂.B w| ≤ e)
    {w : ℝ} (hw : w ∈ Icc 0 W) : |r₁.h w - r₂.h w| ≤ e * w ^ 2 / 2 := by
  have hm1 : MonotoneOn (fun x => e * x ^ 2 / 2 - (r₁.h x - r₂.h x)) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => e * x - (r₁.β x - r₂.β x))
      (fun x hx => (hasDerivAt_half_sq e x).sub ((r₁.dh x hx).sub (r₂.dh x hx)))
      (fun x hx => by linarith [(abs_le.1 (β_diff r₁ r₂ hB hx)).2])
  have hm2 : MonotoneOn (fun x => e * x ^ 2 / 2 + (r₁.h x - r₂.h x)) (Icc 0 W) :=
    monotoneOn_of_hasDerivAt (f' := fun x => e * x + (r₁.β x - r₂.β x))
      (fun x hx => (hasDerivAt_half_sq e x).add ((r₁.dh x hx).sub (r₂.dh x hx)))
      (fun x hx => by linarith [(abs_le.1 (β_diff r₁ r₂ hB hx)).1])
  have a1 := hm1 (mem_zero hw) hw hw.1
  have a2 := hm2 (mem_zero hw) hw hw.1
  simp only [r₁.h0, r₂.h0, sub_self, add_zero] at a1 a2
  rw [abs_le]
  constructor <;> nlinarith

/-- **Impact times of two runs.** With `c = a_L / √(2 a_U)` and depths `H_i = h_i(u_i)`:
`c |u₁ - u₂| ≤ |√H₁ - √H₂| + e √H₂ / a_L`. -/
theorem impact_time_compare (r₁ r₂ : ApexRun aL aU W) (haL : 0 < aL) {e : ℝ} (he : 0 ≤ e)
    (hB : ∀ w ∈ Icc 0 W, |r₁.B w - r₂.B w| ≤ e) {u₁ u₂ : ℝ}
    (hu₁ : u₁ ∈ Icc 0 W) (hu₂ : u₂ ∈ Icc 0 W) :
    aL / √(2 * aU) * |u₁ - u₂|
      ≤ |√(r₁.h u₁) - √(r₂.h u₂)| + e * √(r₂.h u₂) / aL := by
  -- `√h₁` grows at least linearly
  have hgap : aL / √(2 * aU) * |u₁ - u₂| ≤ |√(r₁.h u₁) - √(r₁.h u₂)| := by
    rcases le_total u₂ u₁ with h | h
    · have := r₁.sqrt_h_gap haL hu₂ hu₁ h
      rw [abs_of_nonneg (sub_nonneg.2 h)]
      exact this.trans (le_abs_self _)
    · have := r₁.sqrt_h_gap haL hu₁ hu₂ h
      rw [abs_of_nonpos (sub_nonpos.2 h), neg_sub, abs_sub_comm]
      exact this.trans (le_abs_self _)
  -- compare `h₁` and `h₂` at the same backward time `u₂`
  have hcmp : |√(r₂.h u₂) - √(r₁.h u₂)| ≤ e * √(r₂.h u₂) / aL := by
    rcases eq_or_lt_of_le (r₂.h_nonneg haL.le hu₂) with h0 | hpos
    · have hu0 : u₂ = 0 := r₂.eq_zero_of_h_eq_zero haL hu₂ h0.symm
      rw [← h0, hu0, r₁.h0]
      simp
    · have h1 := abs_sqrt_sub_sqrt_le_div (r₁.h_nonneg haL.le hu₂) hpos
      have h2 := h_diff r₁ r₂ hB hu₂
      have h3 := r₂.h_ge hu₂
      have hs : 0 < √(r₂.h u₂) := Real.sqrt_pos.2 hpos
      rw [abs_sub_comm]
      calc |√(r₁.h u₂) - √(r₂.h u₂)| ≤ |r₁.h u₂ - r₂.h u₂| / √(r₂.h u₂) := h1
        _ ≤ (e * u₂ ^ 2 / 2) / √(r₂.h u₂) := div_le_div_of_nonneg_right h2 hs.le
        _ ≤ (e * (r₂.h u₂ / aL)) / √(r₂.h u₂) := by
            apply div_le_div_of_nonneg_right _ hs.le
            rw [mul_div_assoc]
            apply mul_le_mul_of_nonneg_left _ he
            rw [le_div_iff₀ haL]
            linarith
        _ = e * √(r₂.h u₂) / aL := by
            rw [show e * (r₂.h u₂ / aL) / √(r₂.h u₂) = e * (r₂.h u₂ / √(r₂.h u₂)) / aL by ring,
              Real.div_sqrt]
  calc aL / √(2 * aU) * |u₁ - u₂| ≤ |√(r₁.h u₁) - √(r₁.h u₂)| := hgap
    _ ≤ |√(r₁.h u₁) - √(r₂.h u₂)| + |√(r₂.h u₂) - √(r₁.h u₂)| := abs_sub_le _ _ _
    _ ≤ |√(r₁.h u₁) - √(r₂.h u₂)| + e * √(r₂.h u₂) / aL := by linarith

/-- **Impact speeds of two runs.** With depths `H_i = h_i(u_i)` and impact speeds
`S_i = β_i(u_i)`:
`|S₁ - S₂| ≤ a_U (√(2 a_U) / a_L) (|√H₁ - √H₂| + e √H₂ / a_L) + e √(2 H₂ / a_L)`. -/
theorem impact_speed_compare (r₁ r₂ : ApexRun aL aU W) (haL : 0 < aL) {e : ℝ} (he : 0 ≤ e)
    (hB : ∀ w ∈ Icc 0 W, |r₁.B w - r₂.B w| ≤ e) {u₁ u₂ : ℝ}
    (hu₁ : u₁ ∈ Icc 0 W) (hu₂ : u₂ ∈ Icc 0 W) :
    |r₁.β u₁ - r₂.β u₂|
      ≤ aU * (√(2 * aU) / aL) * (|√(r₁.h u₁) - √(r₂.h u₂)| + e * √(r₂.h u₂) / aL)
        + e * √(2 * r₂.h u₂ / aL) := by
  have haU : 0 < aU := lt_of_lt_of_le haL ((r₁.BL u₁ hu₁).trans (r₁.BU u₁ hu₁))
  have ht := impact_time_compare r₁ r₂ haL he hB hu₁ hu₂
  have hc : 0 < aL / √(2 * aU) := div_pos haL (Real.sqrt_pos.2 (by positivity))
  have hdu : |u₁ - u₂|
      ≤ √(2 * aU) / aL * (|√(r₁.h u₁) - √(r₂.h u₂)| + e * √(r₂.h u₂) / aL) := by
    rw [show √(2 * aU) / aL = 1 / (aL / √(2 * aU)) by field_simp, one_div_mul_eq_div,
      le_div_iff₀ hc, mul_comm]
    exact ht
  have h1 := r₁.β_lip haL.le hu₂ hu₁
  have h2 := β_diff r₁ r₂ hB hu₂
  have h3 := r₂.le_sqrt_two_h haL hu₂
  calc |r₁.β u₁ - r₂.β u₂| ≤ |r₁.β u₁ - r₁.β u₂| + |r₁.β u₂ - r₂.β u₂| := abs_sub_le _ _ _
    _ ≤ aU * |u₁ - u₂| + e * u₂ := add_le_add h1 h2
    _ ≤ aU * (√(2 * aU) / aL * (|√(r₁.h u₁) - √(r₂.h u₂)| + e * √(r₂.h u₂) / aL))
          + e * √(2 * r₂.h u₂ / aL) := by
        gcongr
    _ = aU * (√(2 * aU) / aL) * (|√(r₁.h u₁) - √(r₂.h u₂)| + e * √(r₂.h u₂) / aL)
          + e * √(2 * r₂.h u₂ / aL) := by ring

end ApexRun

end ContactDrift.Curved
