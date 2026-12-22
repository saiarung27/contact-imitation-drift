import ContactDrift.SqrtBound

/-!
# The grazing map in `n` dimensions: flat wall, constant acceleration

This file replaces the cited many-degree-of-freedom grazing bound by a proof, inside an explicit
model: a point mass in a real inner product space `W` (any dimension), a flat wall
`⟪ν, q⟫ ≤ 0` with unit normal `ν`, a constant acceleration `g` over the step whose normal
component is `⟪ν, g⟫ = -a < 0` (the free flight curves away from the wall), and a Newton impact
with restitution `E ∈ [0, 1]` along `ν`.

For a state `(q, v)` the normal coordinate of the free flight is a parabola with apex time
`t* = ⟪ν, v⟫ / a` and apex height `H = ⟪ν, q⟫ + ⟪ν, v⟫² / (2a)`. If `H > 0` the flight crosses the
wall at `tᵢ = t* - √(2aH)/a` with normal speed `√(2aH)`.

Proved here:

* the free segment up to first contact at `tᵢ` and the explicitly defined post-impact segment
  from the Newton reset are checked separately: Newton's law at the junction, correct derivatives,
  and admissibility after impact. No single piecewise hybrid trajectory joining them is defined
  or identified;
* exact outgoing post-impact state formula, valid for every `H` (for `H ≤ 0` there is no impact):
  `v_out = v + s g - (1 + E) √(2aH⁺) ν`,
  `q_out = q + s v + (s²/2) g - (1 + E) (√(2aH⁺) (s - t*) + 2 H⁺) ν`;
* velocity and position bounds for two different states, with their own apex times
  (`event_bound_v`, `event_bound_q`), together with the input bounds `apexHeight_lipschitz` and
  `apexTime_lipschitz`. These are ingredients only: they are not assumption (B), not a general
  event bound, and no theorem here composes them into (B) or into a summed state bound. In
  particular `event_bound_q` carries a free-flight difference, a term proportional to
  `|s - t*₁| G(m, D)`, a term `speed₂ |t*₁ - t*₂|` with the second run's impact speed unbounded in
  the statement, and `2 |H₁ - H₂|`, none of which is bounded by the incoming deviation alone
  without further hypotheses.

Curved constraints, state-dependent forces and a mass matrix are treated separately in
`CurvedApex`, `CurvedGap` and `CurvedStep`, by comparing two trajectories with Gronwall and the
gap curvature bounds, without differentiating the flow; those event bounds likewise carry their
own explicit conditions and are not composed with the abstract recursion here.
-/

namespace ContactDrift.FlatWall

open Real InnerProductSpace

variable {W : Type*} [NormedAddCommGroup W] [InnerProductSpace ℝ W]

/-- Apex time of the normal coordinate: `t* = ⟪ν, v⟫ / a`. -/
noncomputable def apexTime (a : ℝ) (ν v : W) : ℝ := ⟪ν, v⟫_ℝ / a

/-- Apex height of the normal coordinate: `H = ⟪ν, q⟫ + ⟪ν, v⟫² / (2a)`. -/
noncomputable def apexHeight (a : ℝ) (ν q v : W) : ℝ := ⟪ν, q⟫_ℝ + ⟪ν, v⟫_ℝ ^ 2 / (2 * a)

/-- Free flight position. -/
noncomputable def qF (g q v : W) (t : ℝ) : W := q + t • v + (t ^ 2 / 2) • g

/-- Free flight velocity. -/
def vF (g v : W) (t : ℝ) : W := v + t • g

/-- Impact speed `√(2aH)` (`0` when `H ≤ 0`). -/
noncomputable def speed (a : ℝ) (ν q v : W) : ℝ := √(2 * a * apexHeight a ν q v)

/-- Impact time `tᵢ = t* - √(2aH)/a`. -/
noncomputable def tImpact (a : ℝ) (ν q v : W) : ℝ := apexTime a ν v - speed a ν q v / a

/-- Velocity after the impact. It is also the outgoing velocity for every `H`. -/
noncomputable def vH (a E : ℝ) (ν g q v : W) (t : ℝ) : W :=
  vF g v t - ((1 + E) * speed a ν q v) • ν

/-- Position after the impact. -/
noncomputable def qH (a E : ℝ) (ν g q v : W) (t : ℝ) : W :=
  qF g q v t - ((1 + E) * speed a ν q v * (t - tImpact a ν q v)) • ν

/-- Outgoing position, valid for every `H`. -/
noncomputable def qOut (a E : ℝ) (ν g q v : W) (s : ℝ) : W :=
  qF g q v s - ((1 + E) * (speed a ν q v * (s - apexTime a ν v)
    + 2 * max (apexHeight a ν q v) 0)) • ν

section Model

variable {a E : ℝ} {ν g : W}

lemma inner_self_of_unit (hν : ‖ν‖ = 1) : ⟪ν, ν⟫_ℝ = 1 := by
  rw [real_inner_self_eq_norm_sq, hν, one_pow]

lemma inner_qF (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) (q v : W) (t : ℝ) :
    ⟪ν, qF g q v t⟫_ℝ = apexHeight a ν q v - a * (t - apexTime a ν v) ^ 2 / 2 := by
  unfold qF apexHeight apexTime
  rw [inner_add_right, inner_add_right, real_inner_smul_right, real_inner_smul_right, hg]
  field_simp
  ring

lemma inner_vF (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) (v : W) (t : ℝ) :
    ⟪ν, vF g v t⟫_ℝ = a * (apexTime a ν v - t) := by
  unfold vF apexTime
  rw [inner_add_right, real_inner_smul_right, hg]
  field_simp
  ring

lemma speed_nonneg (q v : W) : 0 ≤ speed a ν q v := Real.sqrt_nonneg _

lemma speed_sq (ha : 0 < a) {q v : W} (hH : 0 ≤ apexHeight a ν q v) :
    speed a ν q v ^ 2 = 2 * a * apexHeight a ν q v := by
  unfold speed
  rw [Real.sq_sqrt (by positivity)]

lemma speed_eq_zero (ha : 0 < a) {q v : W} (hH : apexHeight a ν q v ≤ 0) :
    speed a ν q v = 0 := by
  unfold speed
  exact Real.sqrt_eq_zero'.2 (by nlinarith)

/-- `√(2aH) = √(2a) √(H⁺)`. -/
lemma speed_eq (ha : 0 < a) (q v : W) :
    speed a ν q v = √(2 * a) * √(max (apexHeight a ν q v) 0) := by
  unfold speed
  rw [sqrt_max_zero, Real.sqrt_mul (by positivity)]

/-! ### Free segment and post-impact segment, checked separately -/

/-- The free flight reaches the wall at `tᵢ`. -/
theorem inner_qF_tImpact (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) {q v : W}
    (hH : 0 ≤ apexHeight a ν q v) : ⟪ν, qF g q v (tImpact a ν q v)⟫_ℝ = 0 := by
  rw [inner_qF ha hg]
  have hs := speed_sq ha hH
  unfold tImpact
  field_simp
  ring
  nlinarith

/-- Before `tᵢ` the free flight is strictly on the admissible side: `tᵢ` is the first contact. -/
theorem inner_qF_neg_of_lt (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) {q v : W}
    (hH : 0 ≤ apexHeight a ν q v) {t : ℝ} (ht : t < tImpact a ν q v) : ⟪ν, qF g q v t⟫_ℝ < 0 := by
  rw [inner_qF ha hg]
  have hs := speed_sq ha hH
  have hs0 := speed_nonneg (a := a) (ν := ν) q v
  unfold tImpact at ht
  have hd : t - apexTime a ν v < -(speed a ν q v / a) := by linarith
  have hsa : 0 ≤ speed a ν q v / a := div_nonneg hs0 ha.le
  have hsq : (speed a ν q v / a) ^ 2 < (t - apexTime a ν v) ^ 2 := by nlinarith
  have : a * (speed a ν q v / a) ^ 2 = 2 * apexHeight a ν q v := by
    field_simp; nlinarith
  nlinarith

/-- With `H ≤ 0` the free flight never crosses the wall: no impact. -/
theorem inner_qF_nonpos (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) {q v : W}
    (hH : apexHeight a ν q v ≤ 0) (t : ℝ) : ⟪ν, qF g q v t⟫_ℝ ≤ 0 := by
  rw [inner_qF ha hg]
  nlinarith [sq_nonneg (t - apexTime a ν v)]

/-- The normal speed at the impact is `√(2aH)`, towards the wall. -/
theorem inner_vF_tImpact (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) (q v : W) :
    ⟪ν, vF g v (tImpact a ν q v)⟫_ℝ = speed a ν q v := by
  rw [inner_vF ha hg]
  unfold tImpact
  field_simp
  ring

/-- Newton's law at the impact: `v⁺ = v⁻ - (1 + E) ⟪ν, v⁻⟫ ν`. -/
theorem vH_tImpact (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) (q v : W) :
    vH a E ν g q v (tImpact a ν q v)
      = vF g v (tImpact a ν q v) - ((1 + E) * ⟪ν, vF g v (tImpact a ν q v)⟫_ℝ) • ν := by
  rw [inner_vF_tImpact ha hg]
  rfl

theorem qH_tImpact (q v : W) : qH a E ν g q v (tImpact a ν q v) = qF g q v (tImpact a ν q v) := by
  simp [qH]

theorem hasDerivAt_qF (q v : W) (t : ℝ) : HasDerivAt (qF g q v) (vF g v t) t := by
  have h1 : HasDerivAt (fun t : ℝ => t • v) ((1 : ℝ) • v) t := (hasDerivAt_id t).smul_const v
  have h2 : HasDerivAt (fun t : ℝ => (t ^ 2 / 2) • g) ((2 * t ^ (2 - 1) / 2 : ℝ) • g) t := by
    have := ((hasDerivAt_pow 2 t).div_const 2).smul_const g
    simpa using this
  have h3 := (h1.add h2).const_add q
  convert h3 using 1
  · funext s; simp [qF, add_assoc]
  · simp [vF]

theorem hasDerivAt_vF (v : W) (t : ℝ) : HasDerivAt (vF g v) g t := by
  have h := ((hasDerivAt_id t).smul_const g).const_add v
  rw [one_smul] at h
  exact h

theorem hasDerivAt_qH (q v : W) (t : ℝ) : HasDerivAt (qH a E ν g q v) (vH a E ν g q v t) t := by
  have h1 : HasDerivAt (fun s : ℝ => ((1 + E) * speed a ν q v * (s - tImpact a ν q v)) • ν)
      (((1 + E) * speed a ν q v * 1) • ν) t :=
    (((hasDerivAt_id t).sub_const _).const_mul _).smul_const ν
  have h2 := (hasDerivAt_qF (g := g) q v t).sub h1
  convert h2 using 1
  · funext s; simp [qH, qF]
  · simp [vH]

theorem hasDerivAt_vH (q v : W) (t : ℝ) : HasDerivAt (vH a E ν g q v) g t := by
  have h := (hasDerivAt_vF (g := g) v t).sub_const (((1 + E) * speed a ν q v) • ν)
  exact h

/-- After the impact the run stays on the admissible side (no second impact on this wall). -/
theorem inner_qH_nonpos (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) (hν : ‖ν‖ = 1) (hE : 0 ≤ E) {q v : W}
    (hH : 0 ≤ apexHeight a ν q v) {t : ℝ} (ht : tImpact a ν q v ≤ t) :
    ⟪ν, qH a E ν g q v t⟫_ℝ ≤ 0 := by
  unfold qH
  rw [inner_sub_right, real_inner_smul_right, inner_self_of_unit hν, inner_qF ha hg]
  have hs := speed_sq ha hH
  have hs0 := speed_nonneg (a := a) (ν := ν) q v
  set S := speed a ν q v
  set u := t - tImpact a ν q v with hu
  have hu0 : 0 ≤ u := by rw [hu]; linarith
  have htA : t - apexTime a ν v = u - S / a := by rw [hu]; unfold tImpact; ring
  rw [htA]
  have key : apexHeight a ν q v - a * (u - S / a) ^ 2 / 2 = -(a * u ^ 2 / 2) + S * u := by
    field_simp
    nlinarith
  rw [key]
  have h2 : -(a * u ^ 2 / 2) + S * u - (1 + E) * S * u * 1 = -(a * u ^ 2 / 2) - E * S * u := by
    ring
  rw [h2]
  clear_value u S
  have h3 : 0 ≤ E * S * u := mul_nonneg (mul_nonneg hE hs0) hu0
  have h4 : 0 ≤ a * u ^ 2 := mul_nonneg ha.le (sq_nonneg u)
  linarith

/-! ### Outgoing state -/

/-- If `H ≤ 0` the outgoing velocity is the free-flight velocity. -/
theorem vH_eq_vF_of_nonpos (ha : 0 < a) {q v : W} (hH : apexHeight a ν q v ≤ 0) (s : ℝ) :
    vH a E ν g q v s = vF g v s := by
  simp [vH, speed_eq_zero ha hH]

/-- If `H > 0` the post-impact position equals the closed form `qOut`. -/
theorem qH_eq_qOut (ha : 0 < a) {q v : W} (hH : 0 ≤ apexHeight a ν q v) (s : ℝ) :
    qH a E ν g q v s = qOut a E ν g q v s := by
  have hs := speed_sq ha hH
  unfold qH qOut
  rw [max_eq_left hH]
  congr 2
  unfold tImpact
  field_simp
  ring
  linear_combination (1 + E) * hs

/-- If `H ≤ 0` the outgoing position `qOut` is the free-flight position. -/
theorem qOut_eq_qF_of_nonpos (ha : 0 < a) {q v : W} (hH : apexHeight a ν q v ≤ 0) (s : ℝ) :
    qOut a E ν g q v s = qF g q v s := by
  simp [qOut, speed_eq_zero ha hH, max_eq_right hH]

/-! ### The event bound for two different states -/

/-- **n-D event bound, velocity.** Two states whose apex heights are within `D` of the margin
`m` leave the event with velocities within `‖v₁ - v₂‖ + 2 (1 + E) √(2a) G(m, D)`. -/
theorem event_bound_v (ha : 0 < a) (hν : ‖ν‖ = 1) (hE : 0 ≤ E) {q₁ v₁ q₂ v₂ : W} {m D : ℝ}
    (h₁ : |apexHeight a ν q₁ v₁ - m| ≤ D) (h₂ : |apexHeight a ν q₂ v₂ - m| ≤ D) (s : ℝ) :
    ‖vH a E ν g q₁ v₁ s - vH a E ν g q₂ v₂ s‖ ≤ ‖v₁ - v₂‖ + 2 * (1 + E) * √(2 * a) * G m D := by
  have hL := lemma2 _ _ m D h₁ h₂
  have hdiff : vH a E ν g q₁ v₁ s - vH a E ν g q₂ v₂ s
      = (v₁ - v₂) - ((1 + E) * √(2 * a) * (√(max (apexHeight a ν q₁ v₁) 0)
          - √(max (apexHeight a ν q₂ v₂) 0))) • ν := by
    unfold vH vF
    rw [speed_eq ha, speed_eq ha]
    module
  rw [hdiff]
  refine (norm_sub_le _ _).trans ?_
  rw [norm_smul, hν, mul_one, Real.norm_eq_abs, abs_mul, abs_of_nonneg (by positivity)]
  have : (1 + E) * √(2 * a) * |√(max (apexHeight a ν q₁ v₁) 0) - √(max (apexHeight a ν q₂ v₂) 0)|
      ≤ (1 + E) * √(2 * a) * (2 * G m D) := by gcongr
  linarith

/-- **n-D event bound, position.** With `t*₁, t*₂` the apex times, the outgoing positions differ by
at most the free-flight difference plus
`(1 + E) (2 √(2a) |s - t*₁| G(m, D) + √(2aH₂⁺) |t*₁ - t*₂| + 2 |H₁ - H₂|)`. -/
theorem event_bound_q (ha : 0 < a) (hν : ‖ν‖ = 1) (hE : 0 ≤ E) {q₁ v₁ q₂ v₂ : W} {m D : ℝ}
    (h₁ : |apexHeight a ν q₁ v₁ - m| ≤ D) (h₂ : |apexHeight a ν q₂ v₂ - m| ≤ D) (s : ℝ) :
    ‖qOut a E ν g q₁ v₁ s - qOut a E ν g q₂ v₂ s‖
      ≤ ‖qF g q₁ v₁ s - qF g q₂ v₂ s‖ + (1 + E) * (2 * √(2 * a) * |s - apexTime a ν v₁| * G m D
        + speed a ν q₂ v₂ * |apexTime a ν v₁ - apexTime a ν v₂|
        + 2 * |apexHeight a ν q₁ v₁ - apexHeight a ν q₂ v₂|) := by
  have hL := lemma2 _ _ m D h₁ h₂
  set H₁ := apexHeight a ν q₁ v₁
  set H₂ := apexHeight a ν q₂ v₂
  set t₁ := apexTime a ν v₁
  set t₂ := apexTime a ν v₂
  set X := speed a ν q₁ v₁ * (s - t₁) + 2 * max H₁ 0 - (speed a ν q₂ v₂ * (s - t₂) + 2 * max H₂ 0)
  have hdiff : qOut a E ν g q₁ v₁ s - qOut a E ν g q₂ v₂ s
      = (qF g q₁ v₁ s - qF g q₂ v₂ s) - ((1 + E) * X) • ν := by
    unfold qOut
    module
  have hX : X = √(2 * a) * (√(max H₁ 0) - √(max H₂ 0)) * (s - t₁)
      + speed a ν q₂ v₂ * (t₂ - t₁) + 2 * (max H₁ 0 - max H₂ 0) := by
    simp only [X]
    rw [speed_eq ha q₁ v₁, speed_eq ha q₂ v₂]
    ring
  have hXb : |X| ≤ 2 * √(2 * a) * |s - t₁| * G m D + speed a ν q₂ v₂ * |t₁ - t₂|
      + 2 * |H₁ - H₂| := by
    rw [hX]
    have hmax : |max H₁ 0 - max H₂ 0| ≤ |H₁ - H₂| := abs_max_sub_max_le_abs _ _ _
    have hs0 := speed_nonneg (a := a) (ν := ν) q₂ v₂
    calc |√(2 * a) * (√(max H₁ 0) - √(max H₂ 0)) * (s - t₁) + speed a ν q₂ v₂ * (t₂ - t₁)
          + 2 * (max H₁ 0 - max H₂ 0)|
        ≤ |√(2 * a) * (√(max H₁ 0) - √(max H₂ 0)) * (s - t₁)| + |speed a ν q₂ v₂ * (t₂ - t₁)|
          + |2 * (max H₁ 0 - max H₂ 0)| := abs_add_three _ _ _
      _ = √(2 * a) * |√(max H₁ 0) - √(max H₂ 0)| * |s - t₁| + speed a ν q₂ v₂ * |t₁ - t₂|
          + 2 * |max H₁ 0 - max H₂ 0| := by
          rw [abs_mul, abs_mul, abs_mul, abs_mul, abs_of_nonneg (Real.sqrt_nonneg _),
            abs_of_nonneg hs0, abs_sub_comm t₂ t₁, abs_two]
      _ ≤ √(2 * a) * (2 * G m D) * |s - t₁| + speed a ν q₂ v₂ * |t₁ - t₂| + 2 * |H₁ - H₂| := by
          gcongr
      _ = 2 * √(2 * a) * |s - t₁| * G m D + speed a ν q₂ v₂ * |t₁ - t₂| + 2 * |H₁ - H₂| := by
          ring
  rw [hdiff]
  refine (norm_sub_le _ _).trans ?_
  rw [norm_smul, hν, mul_one, Real.norm_eq_abs, abs_mul, abs_of_nonneg (by linarith : 0 ≤ 1 + E)]
  gcongr

/-- The apex height is locally Lipschitz in the state:
`|H₁ - H₂| ≤ ‖q₁ - q₂‖ + (|⟪ν, v₁⟫| + |⟪ν, v₂⟫|) / (2a) ‖v₁ - v₂‖`. -/
theorem apexHeight_lipschitz (ha : 0 < a) (hν : ‖ν‖ = 1) (q₁ v₁ q₂ v₂ : W) :
    |apexHeight a ν q₁ v₁ - apexHeight a ν q₂ v₂|
      ≤ ‖q₁ - q₂‖ + (|⟪ν, v₁⟫_ℝ| + |⟪ν, v₂⟫_ℝ|) / (2 * a) * ‖v₁ - v₂‖ := by
  unfold apexHeight
  have hq : |⟪ν, q₁⟫_ℝ - ⟪ν, q₂⟫_ℝ| ≤ ‖q₁ - q₂‖ := by
    rw [← inner_sub_right]
    calc |⟪ν, q₁ - q₂⟫_ℝ| ≤ ‖ν‖ * ‖q₁ - q₂‖ := abs_real_inner_le_norm _ _
      _ = ‖q₁ - q₂‖ := by rw [hν, one_mul]
  have hw : |⟪ν, v₁⟫_ℝ - ⟪ν, v₂⟫_ℝ| ≤ ‖v₁ - v₂‖ := by
    rw [← inner_sub_right]
    calc |⟪ν, v₁ - v₂⟫_ℝ| ≤ ‖ν‖ * ‖v₁ - v₂‖ := abs_real_inner_le_norm _ _
      _ = ‖v₁ - v₂‖ := by rw [hν, one_mul]
  set w₁ := ⟪ν, v₁⟫_ℝ
  set w₂ := ⟪ν, v₂⟫_ℝ
  have hsq : |w₁ ^ 2 / (2 * a) - w₂ ^ 2 / (2 * a)| ≤ (|w₁| + |w₂|) / (2 * a) * ‖v₁ - v₂‖ := by
    rw [← sub_div, abs_div, abs_of_pos (by positivity : (0 : ℝ) < 2 * a), div_mul_eq_mul_div,
      div_le_div_iff_of_pos_right (by positivity)]
    rw [show w₁ ^ 2 - w₂ ^ 2 = (w₁ + w₂) * (w₁ - w₂) by ring, abs_mul]
    calc |w₁ + w₂| * |w₁ - w₂| ≤ (|w₁| + |w₂|) * ‖v₁ - v₂‖ :=
          mul_le_mul (abs_add_le _ _) hw (abs_nonneg _) (by positivity)
      _ = (|w₁| + |w₂|) * ‖v₁ - v₂‖ := rfl
  calc |⟪ν, q₁⟫_ℝ + w₁ ^ 2 / (2 * a) - (⟪ν, q₂⟫_ℝ + w₂ ^ 2 / (2 * a))|
      = |(⟪ν, q₁⟫_ℝ - ⟪ν, q₂⟫_ℝ) + (w₁ ^ 2 / (2 * a) - w₂ ^ 2 / (2 * a))| := by ring_nf
    _ ≤ |⟪ν, q₁⟫_ℝ - ⟪ν, q₂⟫_ℝ| + |w₁ ^ 2 / (2 * a) - w₂ ^ 2 / (2 * a)| := abs_add_le _ _
    _ ≤ ‖q₁ - q₂‖ + (|w₁| + |w₂|) / (2 * a) * ‖v₁ - v₂‖ := add_le_add hq hsq

/-- The apex time is Lipschitz in the velocity: `|t*₁ - t*₂| ≤ ‖v₁ - v₂‖ / a`. -/
theorem apexTime_lipschitz (ha : 0 < a) (hν : ‖ν‖ = 1) (v₁ v₂ : W) :
    |apexTime a ν v₁ - apexTime a ν v₂| ≤ ‖v₁ - v₂‖ / a := by
  unfold apexTime
  rw [← sub_div, abs_div, abs_of_pos ha, ← inner_sub_right]
  gcongr
  calc |⟪ν, v₁ - v₂⟫_ℝ| ≤ ‖ν‖ * ‖v₁ - v₂‖ := abs_real_inner_le_norm _ _
    _ = ‖v₁ - v₂‖ := by rw [hν, one_mul]

end Model

/-! ### Two walls grazed in the same step

An earlier draft of `proof/PROOF_GENERAL.md` said two constraints grazed in the same step "add
their terms" without the orthogonality scope below; the current draft states that scope. The
impact on wall 1 kicks the velocity by `c₁ ν₁` with `c₁ = (1 + E₁) √(2a₁H₁⁺)`, and that kick
changes wall 2's apex height by an exact amount (`wall2_after_wall1`):
`H₂' = H₂ + γ √(H₁⁺) + β H₁⁺`, with
`γ = -(1 + E₁) √(2a₁) ⟪ν₁, ν₂⟫ ⟪ν₂, v⟫ / a₂` (`v` the velocity at the wall-1 impact) and
`β = (1 + E₁)² 2a₁ ⟪ν₁, ν₂⟫² / (2a₂) ≥ 0`.

* Orthogonal normals: `H₂' = H₂`, the two corrections are independent and
  the velocity terms add, each with its own apex deviation. The addition
  itself is `two_walls_add`, under its hypotheses `0 < a₁`, `0 < a₂`,
  `⟪ν₂, g⟫ = -a₂` and `⟪ν₁, ν₂⟫ = 0`. `event_bound_two_orthogonal` is
  only the algebraic bound on the resulting velocity expression
  `vF - c₁ν₁ - c₂ν₂`; it has no orthogonality hypothesis (and no
  hypothesis on `g`) of its own, so it is an ingredient for the two-wall
  reading only together with `two_walls_add`, which identifies that
  expression with the sequential outgoing velocity. That addition does
  not by itself compose into the summed state bound. The summed bound is
  not proved for general non-positive coupling either: the claim that
  non-positive coupling suffices appeared in version 1.0.0, was withdrawn
  with it, and remains unproved, with no counterexample claimed here
  (manuscript, Section 6).
* `γ > 0` (wall 2 still approached and `⟪ν₁, ν₂⟫ < 0`, e.g. a channel or two fingers): the
  wall-2 term is `√((H₂ + γ √(H₁⁺) + β H₁⁺)⁺)`. The positive parts matter: an apex height
  `H₁` can be negative, where a bare `√H₁` would not be the quantity in the identity. At an
  exact wall-2 graze (`H₂ = 0`), as `H₁` decreases to `0` through positive values, the term is
  of order `H₁^(1/4)` and is not bounded by any `C √(H₁⁺)` (`wall2_not_sqrt`). The same
  fourth-root order holds when `H₂` is of order `√(H₁⁺)` with a positive combined
  coefficient. For fixed `H₂ > 0` the term instead tends to `√(H₂⁺)` as `H₁ → 0`. The exact graze is one case of the
  fourth-root regime, not the only one. That term alone does not construct a failure of the
  summed event bound, and none is claimed here. This is the same one-step algebra as Proposition 3b.
-/

section TwoWalls

variable {g : W}

/-- The apex height is constant along a free flight. -/
theorem apexHeight_qF_vF {a : ℝ} {ν : W} (ha : 0 < a) (hg : ⟪ν, g⟫_ℝ = -a) (q v : W) (t : ℝ) :
    apexHeight a ν (qF g q v t) (vF g v t) = apexHeight a ν q v := by
  unfold apexHeight qF vF
  simp only [inner_add_right, real_inner_smul_right, hg]
  field_simp
  ring

/-- A velocity kick `c ν₁` changes wall 2's apex height by an exact amount. -/
theorem apexHeight_kick (a₂ c : ℝ) (ν₁ ν₂ q v : W) :
    apexHeight a₂ ν₂ q (v - c • ν₁) = apexHeight a₂ ν₂ q v
      + (c ^ 2 * ⟪ν₁, ν₂⟫_ℝ ^ 2 - 2 * c * ⟪ν₁, ν₂⟫_ℝ * ⟪ν₂, v⟫_ℝ) / (2 * a₂) := by
  unfold apexHeight
  rw [inner_sub_right, real_inner_smul_right, real_inner_comm ν₁ ν₂]
  ring

/-- **Wall 2 after the wall-1 impact.** At the wall-1 impact time, wall 2's apex height becomes
`H₂ + γ √(H₁⁺) + β H₁⁺`. -/
theorem wall2_after_wall1 {a₁ a₂ E₁ : ℝ} {ν₁ ν₂ : W} (ha₁ : 0 < a₁) (ha₂ : 0 < a₂)
    (hg₂ : ⟪ν₂, g⟫_ℝ = -a₂) (q v : W) :
    apexHeight a₂ ν₂ (qH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v))
        (vH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v))
      = apexHeight a₂ ν₂ q v
        + (-(1 + E₁) * √(2 * a₁) * ⟪ν₁, ν₂⟫_ℝ * ⟪ν₂, vF g v (tImpact a₁ ν₁ q v)⟫_ℝ / a₂)
          * √(max (apexHeight a₁ ν₁ q v) 0)
        + ((1 + E₁) ^ 2 * (2 * a₁) * ⟪ν₁, ν₂⟫_ℝ ^ 2 / (2 * a₂)) * max (apexHeight a₁ ν₁ q v) 0 := by
  rw [qH_tImpact]
  unfold vH
  rw [apexHeight_kick, apexHeight_qF_vF ha₂ hg₂, speed_eq ha₁]
  set r := √(max (apexHeight a₁ ν₁ q v) 0) with hr
  set s := √(2 * a₁) with hs
  set k := ⟪ν₁, ν₂⟫_ℝ
  set w := ⟪ν₂, vF g v (tImpact a₁ ν₁ q v)⟫_ℝ
  have hr2 : r ^ 2 = max (apexHeight a₁ ν₁ q v) 0 := Real.sq_sqrt (le_max_right _ _)
  have hs2 : s ^ 2 = 2 * a₁ := Real.sq_sqrt (by positivity)
  linear_combination ((1 + E₁) ^ 2 * k ^ 2 / (2 * a₂)) *
    (s ^ 2 * hr2 + max (apexHeight a₁ ν₁ q v) 0 * hs2)

/-- With orthogonal normals the wall-1 impact leaves wall 2's apex height unchanged. -/
theorem wall2_unchanged_of_orthogonal {a₁ a₂ E₁ : ℝ} {ν₁ ν₂ : W} (ha₁ : 0 < a₁) (ha₂ : 0 < a₂)
    (hg₂ : ⟪ν₂, g⟫_ℝ = -a₂) (horth : ⟪ν₁, ν₂⟫_ℝ = 0) (q v : W) :
    apexHeight a₂ ν₂ (qH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v))
        (vH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v)) = apexHeight a₂ ν₂ q v := by
  rw [wall2_after_wall1 ha₁ ha₂ hg₂, horth]
  simp

/-- **The terms add for orthogonal normals.** The wall-2 impact computed from the post-wall-1
state gives the outgoing velocity `v + s g - c₁ ν₁ - c₂ ν₂`, where `c₁, c₂` are the single-wall
corrections computed from the original state. -/
theorem two_walls_add {a₁ a₂ E₁ E₂ : ℝ} {ν₁ ν₂ : W} (ha₁ : 0 < a₁) (ha₂ : 0 < a₂)
    (hg₂ : ⟪ν₂, g⟫_ℝ = -a₂) (horth : ⟪ν₁, ν₂⟫_ℝ = 0) (q v : W) (s : ℝ) :
    vH a₂ E₂ ν₂ g (qH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v)) (vH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v))
        (s - tImpact a₁ ν₁ q v)
      = vF g v s - ((1 + E₁) * speed a₁ ν₁ q v) • ν₁ - ((1 + E₂) * speed a₂ ν₂ q v) • ν₂ := by
  have h := wall2_unchanged_of_orthogonal (E₁ := E₁) ha₁ ha₂ hg₂ horth q v
  have hsp : speed a₂ ν₂ (qH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v))
      (vH a₁ E₁ ν₁ g q v (tImpact a₁ ν₁ q v)) = speed a₂ ν₂ q v := by
    unfold speed; rw [h]
  unfold vH at *
  rw [hsp]
  unfold vF
  module

/-- **Algebraic velocity bound for the two-wall expression.** This bounds the
difference of the expressions `vF g v s - c₁ν₁ - c₂ν₂` for two states, each
term with its own apex deviation. It has no orthogonality hypothesis and no
hypothesis on `g`: by itself it does not say that this expression is the
outgoing velocity of two sequential impacts. That identification is
`two_walls_add`, which needs `0 < a₁`, `0 < a₂`, `⟪ν₂, g⟫ = -a₂` and
`⟪ν₁, ν₂⟫ = 0`; only together with `two_walls_add` is this an ingredient for
the orthogonal two-wall reading. It does not by itself compose into the
summed state bound. -/
theorem event_bound_two_orthogonal {a₁ a₂ E₁ E₂ : ℝ} {ν₁ ν₂ : W} (ha₁ : 0 < a₁) (ha₂ : 0 < a₂)
    (hν₁ : ‖ν₁‖ = 1) (hν₂ : ‖ν₂‖ = 1) (hE₁ : 0 ≤ E₁) (hE₂ : 0 ≤ E₂)
    {q₁ v₁ q₂ v₂ : W} {m₁ m₂ D₁ D₂ : ℝ}
    (h₁₁ : |apexHeight a₁ ν₁ q₁ v₁ - m₁| ≤ D₁) (h₁₂ : |apexHeight a₁ ν₁ q₂ v₂ - m₁| ≤ D₁)
    (h₂₁ : |apexHeight a₂ ν₂ q₁ v₁ - m₂| ≤ D₂) (h₂₂ : |apexHeight a₂ ν₂ q₂ v₂ - m₂| ≤ D₂) (s : ℝ) :
    ‖(vF g v₁ s - ((1 + E₁) * speed a₁ ν₁ q₁ v₁) • ν₁ - ((1 + E₂) * speed a₂ ν₂ q₁ v₁) • ν₂)
      - (vF g v₂ s - ((1 + E₁) * speed a₁ ν₁ q₂ v₂) • ν₁ - ((1 + E₂) * speed a₂ ν₂ q₂ v₂) • ν₂)‖
      ≤ ‖v₁ - v₂‖ + 2 * (1 + E₁) * √(2 * a₁) * G m₁ D₁ + 2 * (1 + E₂) * √(2 * a₂) * G m₂ D₂ := by
  have hL₁ := lemma2 _ _ m₁ D₁ h₁₁ h₁₂
  have hL₂ := lemma2 _ _ m₂ D₂ h₂₁ h₂₂
  set d₁ := √(max (apexHeight a₁ ν₁ q₁ v₁) 0) - √(max (apexHeight a₁ ν₁ q₂ v₂) 0)
  set d₂ := √(max (apexHeight a₂ ν₂ q₁ v₁) 0) - √(max (apexHeight a₂ ν₂ q₂ v₂) 0)
  have hdiff : (vF g v₁ s - ((1 + E₁) * speed a₁ ν₁ q₁ v₁) • ν₁ - ((1 + E₂) * speed a₂ ν₂ q₁ v₁) • ν₂)
      - (vF g v₂ s - ((1 + E₁) * speed a₁ ν₁ q₂ v₂) • ν₁ - ((1 + E₂) * speed a₂ ν₂ q₂ v₂) • ν₂)
      = (v₁ - v₂) - ((1 + E₁) * √(2 * a₁) * d₁) • ν₁ - ((1 + E₂) * √(2 * a₂) * d₂) • ν₂ := by
    rw [speed_eq ha₁ q₁, speed_eq ha₁ q₂, speed_eq ha₂ q₁, speed_eq ha₂ q₂]
    unfold vF
    module
  rw [hdiff]
  have n1 : ‖((1 + E₁) * √(2 * a₁) * d₁) • ν₁‖ ≤ (1 + E₁) * √(2 * a₁) * (2 * G m₁ D₁) := by
    rw [norm_smul, hν₁, mul_one, Real.norm_eq_abs, abs_mul, abs_of_nonneg (by positivity)]
    gcongr
  have n2 : ‖((1 + E₂) * √(2 * a₂) * d₂) • ν₂‖ ≤ (1 + E₂) * √(2 * a₂) * (2 * G m₂ D₂) := by
    rw [norm_smul, hν₂, mul_one, Real.norm_eq_abs, abs_mul, abs_of_nonneg (by positivity)]
    gcongr
  calc ‖(v₁ - v₂) - ((1 + E₁) * √(2 * a₁) * d₁) • ν₁ - ((1 + E₂) * √(2 * a₂) * d₂) • ν₂‖
      ≤ ‖(v₁ - v₂) - ((1 + E₁) * √(2 * a₁) * d₁) • ν₁‖ + ‖((1 + E₂) * √(2 * a₂) * d₂) • ν₂‖ :=
        norm_sub_le _ _
    _ ≤ ‖v₁ - v₂‖ + ‖((1 + E₁) * √(2 * a₁) * d₁) • ν₁‖ + ‖((1 + E₂) * √(2 * a₂) * d₂) • ν₂‖ := by
        gcongr; exact norm_sub_le _ _
    _ ≤ ‖v₁ - v₂‖ + 2 * (1 + E₁) * √(2 * a₁) * G m₁ D₁ + 2 * (1 + E₂) * √(2 * a₂) * G m₂ D₂ := by
        linarith

/-- **Positive coupling: the wall-2 term is not `O(√(H₁⁺))` at an exact graze.** If wall 2 is
grazed exactly (`H₂ = 0`) and `γ > 0`, the wall-2 square-root term after the wall-1 impact,
`√((γ √(h⁺) + β h⁺)⁺)` with `h = H₁ > 0`, is not bounded by any `C √(h⁺)`. This statement
is the exact-graze case, with `h` ranging over positive values. In general the term is
`√((H₂ + γ √(H₁⁺) + β H₁⁺)⁺)`, with the positive parts kept because `H₁` can be negative.
It also has fourth-root order when `H₂` is of order `√(H₁⁺)` with a positive combined
coefficient. For fixed `H₂ > 0` it instead tends to `√(H₂⁺)` as `H₁ → 0`. -/
theorem wall2_not_sqrt {γ β : ℝ} (hγ : 0 < γ) (hβ : 0 ≤ β) (C : ℝ) :
    ∃ h > 0, C * √h < √(max (γ * √h + β * h) 0) := by
  set x := √γ / (|C| + 1) with hx
  have hx0 : 0 < x := by positivity
  refine ⟨x ^ 4, by positivity, ?_⟩
  have hsh : √(x ^ 4) = x ^ 2 := by
    rw [show x ^ 4 = (x ^ 2) ^ 2 by ring, Real.sqrt_sq (by positivity)]
  rw [hsh]
  have hlow : √γ * x ≤ √(max (γ * x ^ 2 + β * x ^ 4) 0) := by
    rw [show √γ * x = √(γ * x ^ 2) by
      rw [Real.sqrt_mul hγ.le, Real.sqrt_sq hx0.le]]
    apply Real.sqrt_le_sqrt
    exact le_max_of_le_left (by nlinarith [pow_nonneg hx0.le 4])
  have hCx : C * x < √γ := by
    have h1 : C * x ≤ |C| * x := mul_le_mul_of_nonneg_right (le_abs_self C) hx0.le
    have h2 : (|C| + 1) * x = √γ := by
      rw [hx]; field_simp
    nlinarith
  calc C * x ^ 2 = (C * x) * x := by ring
    _ < √γ * x := mul_lt_mul_of_pos_right hCx hx0
    _ ≤ _ := hlow

/-- Sign of the coupling `γ = -(1 + E₁) √(2a₁) k w / a₂` of `wall2_after_wall1`,
where `k = ⟪ν₁, ν₂⟫` and `w = ⟪ν₂, vF g v (tImpact a₁ ν₁ q v)⟫` is wall 2's approach
speed at the wall-1 impact time. Under the hypotheses `a₁ > 0`, `a₂ > 0`, `E₁ ≥ 0`
and `w > 0` (wall 2 still approached at the wall-1 impact), `γ > 0` exactly when
`k < 0`, i.e. exactly when `⟪ν₁, ν₂⟫ < 0`. This is the `γ > 0` half only; no
statement about `γ < 0` or `γ = 0` is made here. -/
theorem coupling_sign {a₁ a₂ E₁ k w : ℝ} (ha₁ : 0 < a₁) (ha₂ : 0 < a₂) (hE₁ : 0 ≤ E₁)
    (hw : 0 < w) : (0 < -(1 + E₁) * √(2 * a₁) * k * w / a₂ ↔ k < 0) := by
  have hs : 0 < √(2 * a₁) := Real.sqrt_pos.2 (by positivity)
  constructor
  · intro h
    by_contra hk
    push Not at hk
    have : -(1 + E₁) * √(2 * a₁) * k * w / a₂ ≤ 0 := by
      apply div_nonpos_of_nonpos_of_nonneg _ ha₂.le
      have : 0 ≤ (1 + E₁) * √(2 * a₁) * k * w := by positivity
      linarith
    linarith
  · intro hk
    apply div_pos _ ha₂
    have : 0 < (1 + E₁) * √(2 * a₁) * (-k) * w := by
      have : 0 < -k := by linarith
      positivity
    linarith

end TwoWalls

/-! ### Newton impacts at a corner -/

section Newton

/-- Newton impact with restitution `E` on a wall with unit normal `ν`. -/
noncomputable def newton (E : ℝ) (ν v : W) : W := v - ((1 + E) * ⟪ν, v⟫_ℝ) • ν

theorem norm_newton_sq {ν : W} (hν : ‖ν‖ = 1) (E : ℝ) (v : W) :
    ‖newton E ν v‖ ^ 2 = ‖v‖ ^ 2 - (1 - E ^ 2) * ⟪ν, v⟫_ℝ ^ 2 := by
  unfold newton
  rw [norm_sub_sq_real, real_inner_smul_right, norm_smul, hν, mul_one, Real.norm_eq_abs, sq_abs,
    real_inner_comm ν v]
  ring

/-- A Newton impact never increases the speed (`0 ≤ E ≤ 1`). -/
theorem norm_newton_le {ν : W} (hν : ‖ν‖ = 1) {E : ℝ} (hE0 : 0 ≤ E) (hE1 : E ≤ 1) (v : W) :
    ‖newton E ν v‖ ≤ ‖v‖ := by
  rw [← Real.sqrt_sq (norm_nonneg (newton E ν v)), ← Real.sqrt_sq (norm_nonneg v)]
  apply Real.sqrt_le_sqrt
  rw [norm_newton_sq hν]
  have : 0 ≤ 1 - E ^ 2 := by nlinarith
  nlinarith [sq_nonneg ⟪ν, v⟫_ℝ]

/-- A sequence of Newton impacts, applied right to left. -/
noncomputable def impacts (l : List (ℝ × W)) (v : W) : W :=
  l.foldr (fun p w => newton p.1 p.2 w) v

/-- Any sequence of Newton impacts (unit normals, `0 ≤ E ≤ 1`) ends no faster than it started. -/
theorem norm_impacts_le (l : List (ℝ × W)) (hl : ∀ p ∈ l, ‖p.2‖ = 1 ∧ 0 ≤ p.1 ∧ p.1 ≤ 1)
    (v : W) : ‖impacts l v‖ ≤ ‖v‖ := by
  induction l with
  | nil => simp [impacts]
  | cons p l ih =>
    have hp := hl p (by simp)
    have ih' := ih (fun r hr => hl r (by simp [hr]))
    simp only [impacts, List.foldr_cons] at ih' ⊢
    exact (norm_newton_le hp.1 hp.2.1 hp.2.2 _).trans ih'

/-- **Corner jump bound.** Whatever order and number of impacts the expert and the learner take
at a corner, their outgoing velocities differ by at most `2 ‖v‖`: `J_c ≤ 2 ‖v‖`. -/
theorem corner_jump_le (l₁ l₂ : List (ℝ × W))
    (hl₁ : ∀ p ∈ l₁, ‖p.2‖ = 1 ∧ 0 ≤ p.1 ∧ p.1 ≤ 1) (hl₂ : ∀ p ∈ l₂, ‖p.2‖ = 1 ∧ 0 ≤ p.1 ∧ p.1 ≤ 1)
    (v : W) : ‖impacts l₁ v - impacts l₂ v‖ ≤ 2 * ‖v‖ := by
  have h1 := norm_impacts_le l₁ hl₁ v
  have h2 := norm_impacts_le l₂ hl₂ v
  calc ‖impacts l₁ v - impacts l₂ v‖ ≤ ‖impacts l₁ v‖ + ‖impacts l₂ v‖ := norm_sub_le _ _
    _ ≤ 2 * ‖v‖ := by linarith

/-- **Exact effect of swapping two impacts.** Swapping two Newton impacts changes the outcome by
`(1 + E₁)(1 + E₂) ⟪ν₁, ν₂⟫ (⟪ν₂, v⟫ ν₁ - ⟪ν₁, v⟫ ν₂)`. Only this formula, and the sufficiency of
orthogonality below, are claimed: the change can also vanish without orthogonal normals, for
example when `ν₁ = ν₂` and `v` is along that normal. -/
theorem newton_comm (E₁ E₂ : ℝ) (ν₁ ν₂ v : W) :
    newton E₁ ν₁ (newton E₂ ν₂ v) - newton E₂ ν₂ (newton E₁ ν₁ v)
      = ((1 + E₁) * (1 + E₂) * ⟪ν₁, ν₂⟫_ℝ) • (⟪ν₂, v⟫_ℝ • ν₁ - ⟪ν₁, v⟫_ℝ • ν₂) := by
  unfold newton
  simp only [inner_sub_right, real_inner_smul_right]
  rw [real_inner_comm ν₁ ν₂]
  module

/-- Orthogonal normals are sufficient for the order of the two impacts not to matter. -/
theorem newton_comm_of_orthogonal (E₁ E₂ : ℝ) {ν₁ ν₂ : W} (h : ⟪ν₁, ν₂⟫_ℝ = 0) (v : W) :
    newton E₁ ν₁ (newton E₂ ν₂ v) = newton E₂ ν₂ (newton E₁ ν₁ v) := by
  have := newton_comm E₁ E₂ ν₁ ν₂ v
  rw [h, mul_zero, zero_smul, sub_eq_zero] at this
  exact this

/-- The order effect is at most `2 (1 + E₁)(1 + E₂) |⟪ν₁, ν₂⟫| ‖v‖` for unit normals. -/
theorem norm_newton_comm_le {E₁ E₂ : ℝ} (hE₁ : 0 ≤ E₁) (hE₂ : 0 ≤ E₂) {ν₁ ν₂ : W}
    (hν₁ : ‖ν₁‖ = 1) (hν₂ : ‖ν₂‖ = 1) (v : W) :
    ‖newton E₁ ν₁ (newton E₂ ν₂ v) - newton E₂ ν₂ (newton E₁ ν₁ v)‖
      ≤ 2 * (1 + E₁) * (1 + E₂) * |⟪ν₁, ν₂⟫_ℝ| * ‖v‖ := by
  rw [newton_comm, norm_smul, Real.norm_eq_abs, abs_mul, abs_mul,
    abs_of_nonneg (by linarith : 0 ≤ 1 + E₁), abs_of_nonneg (by linarith : 0 ≤ 1 + E₂)]
  have hb : ‖⟪ν₂, v⟫_ℝ • ν₁ - ⟪ν₁, v⟫_ℝ • ν₂‖ ≤ 2 * ‖v‖ := by
    have h1 : |⟪ν₂, v⟫_ℝ| ≤ ‖v‖ := by
      calc |⟪ν₂, v⟫_ℝ| ≤ ‖ν₂‖ * ‖v‖ := abs_real_inner_le_norm _ _
        _ = ‖v‖ := by rw [hν₂, one_mul]
    have h2 : |⟪ν₁, v⟫_ℝ| ≤ ‖v‖ := by
      calc |⟪ν₁, v⟫_ℝ| ≤ ‖ν₁‖ * ‖v‖ := abs_real_inner_le_norm _ _
        _ = ‖v‖ := by rw [hν₁, one_mul]
    calc ‖⟪ν₂, v⟫_ℝ • ν₁ - ⟪ν₁, v⟫_ℝ • ν₂‖ ≤ ‖⟪ν₂, v⟫_ℝ • ν₁‖ + ‖⟪ν₁, v⟫_ℝ • ν₂‖ := norm_sub_le _ _
      _ = |⟪ν₂, v⟫_ℝ| + |⟪ν₁, v⟫_ℝ| := by
          rw [norm_smul, norm_smul, hν₁, hν₂, mul_one, mul_one, Real.norm_eq_abs, Real.norm_eq_abs]
      _ ≤ 2 * ‖v‖ := by linarith
  calc (1 + E₁) * (1 + E₂) * |⟪ν₁, ν₂⟫_ℝ| * ‖⟪ν₂, v⟫_ℝ • ν₁ - ⟪ν₁, v⟫_ℝ • ν₂‖
      ≤ (1 + E₁) * (1 + E₂) * |⟪ν₁, ν₂⟫_ℝ| * (2 * ‖v‖) := by gcongr
    _ = 2 * (1 + E₁) * (1 + E₂) * |⟪ν₁, ν₂⟫_ℝ| * ‖v‖ := by ring

end Newton

end ContactDrift.FlatWall
