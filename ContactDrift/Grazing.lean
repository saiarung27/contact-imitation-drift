import ContactDrift.SqrtBound

/-!
# Lemma 1 of `proof/PROOF_1D.md`: the square-root jump at a grazing impact

Constant-acceleration model near the apex. The wall is at `x = 0` and the admissible side is
`x ≤ 0`. The free (wall-removed) flight has its apex at time `0` and height `h`:
`x(t) = h - a t² / 2`, `v(t) = -a t`, with `a > 0`.

If `h > 0` the free flight crosses the wall at time `t₀ = -√(2ah)/a` with speed `√(2ah)`. Newton's
law with restitution `E ∈ [0, 1]` resets the velocity to `-E √(2ah)`. This file defines the free
segment before impact and, separately, the explicitly defined post-impact segment from that Newton
reset. It checks the free segment up to first contact and the post-impact segment (it starts at
the wall, has the right derivatives, obeys Newton's law at the junction, and stays on the
admissible side after impact). It does not define or identify a single piecewise hybrid
trajectory joining the two segments. It proves the jump formulas for the post-impact segment

* `v_hit(s) - v_free(s) = -(1 + E) √(2ah)`,
* `x_hit(s) - x_free(s) = -(1 + E) (√(2ah) s + 2h)`.

The square-root jump itself is classical (Nordmark 1991; di Bernardo, Budd, Champneys and
Kowalczyk 2008). It is checked here only inside the constant-acceleration model; the general
smooth case is the cited discontinuity mapping and is not formalized.

The file then proves the two consequences the hand proof uses:

* `grazing_not_lipschitz`: an exact graze turns an incoming position difference `h` into an
  outgoing velocity difference `(1 + E) √(2ah)`, so no bound linear in the incoming deviation can
  hold (the tightness part of Theorem 1);
* `event_bound`: with Lemma 2, two runs whose apex heights are within `D` of the margin `m` leave
  the event with velocities within `2 (1 + E) √(2a) G(m, D)` (the square-root term of
  assumption (B)).
-/

namespace ContactDrift.Grazing

open Real

variable (a h E : ℝ)

/-- Free (wall-removed) flight, apex height `h` at time `0`. -/
noncomputable def xFree (t : ℝ) : ℝ := h - a * t ^ 2 / 2

/-- Velocity of the free flight. -/
def vFree (t : ℝ) : ℝ := -(a * t)

/-- Impact speed `√(2ah)`. It is `0` when `h ≤ 0` (no impact). -/
noncomputable def speed : ℝ := √(2 * a * h)

/-- Impact time `t₀ = -√(2ah)/a`. -/
noncomputable def tImpact : ℝ := -(speed a h) / a

/-- Velocity after the Newton impact at `t₀`. -/
noncomputable def vHit (t : ℝ) : ℝ := -(E * speed a h) - a * (t - tImpact a h)

/-- Position after the Newton impact at `t₀`. -/
noncomputable def xHit (t : ℝ) : ℝ :=
  -(E * speed a h) * (t - tImpact a h) - a * (t - tImpact a h) ^ 2 / 2

variable {a h E}

lemma speed_nonneg : 0 ≤ speed a h := Real.sqrt_nonneg _

lemma speed_sq (ha : 0 < a) (hh : 0 ≤ h) : speed a h ^ 2 = 2 * a * h := by
  unfold speed
  rw [Real.sq_sqrt (by positivity)]

lemma a_mul_tImpact (ha : 0 < a) : a * tImpact a h = -speed a h := by
  unfold tImpact
  field_simp

lemma speed_mul_tImpact (ha : 0 < a) (hh : 0 ≤ h) : speed a h * tImpact a h = -(2 * h) := by
  unfold tImpact
  have := speed_sq ha hh
  field_simp
  nlinarith

lemma a_mul_tImpact_sq (ha : 0 < a) (hh : 0 ≤ h) : a * tImpact a h ^ 2 = 2 * h := by
  have e1 := a_mul_tImpact (h := h) ha
  have e2 := speed_mul_tImpact ha hh
  have : a * tImpact a h ^ 2 = -(speed a h * tImpact a h) := by
    rw [sq, ← mul_assoc, e1]
    ring
  rw [this, e2]
  ring

lemma tImpact_nonpos (ha : 0 < a) : tImpact a h ≤ 0 := by
  unfold tImpact
  exact div_nonpos_of_nonpos_of_nonneg (neg_nonpos.2 speed_nonneg) ha.le

/-! ### Free segment and post-impact segment, checked separately -/

/-- The free flight reaches the wall at `t₀`. -/
theorem xFree_tImpact (ha : 0 < a) (hh : 0 ≤ h) : xFree a h (tImpact a h) = 0 := by
  unfold xFree
  have := a_mul_tImpact_sq ha hh
  linarith

/-- The free flight hits the wall with speed `√(2ah)`. -/
theorem vFree_tImpact (ha : 0 < a) : vFree a (tImpact a h) = speed a h := by
  unfold vFree
  rw [a_mul_tImpact ha, neg_neg]

/-- The free flight is strictly on the admissible side before `t₀`, so `t₀` is the first contact. -/
theorem xFree_neg_of_lt (ha : 0 < a) (hh : 0 ≤ h) {t : ℝ} (ht : t < tImpact a h) :
    xFree a h t < 0 := by
  have ht0 := tImpact_nonpos (h := h) ha
  have h0 := xFree_tImpact ha hh
  unfold xFree at h0 ⊢
  have hsq : tImpact a h ^ 2 < t ^ 2 := by nlinarith
  nlinarith

/-- With `h ≤ 0` the free flight never crosses the wall: no impact. -/
theorem xFree_nonpos_of_nonpos (ha : 0 < a) (hh : h ≤ 0) (t : ℝ) : xFree a h t ≤ 0 := by
  unfold xFree
  nlinarith [sq_nonneg t]

theorem xHit_tImpact : xHit a h E (tImpact a h) = 0 := by
  simp [xHit]

/-- Newton's law at the impact: `v⁺ = -E v⁻`. -/
theorem vHit_tImpact (ha : 0 < a) : vHit a h E (tImpact a h) = -E * vFree a (tImpact a h) := by
  rw [vFree_tImpact ha]
  simp [vHit]

theorem hasDerivAt_xFree (t : ℝ) : HasDerivAt (xFree a h) (vFree a t) t := by
  have h1 := ((hasDerivAt_id t).pow 2).const_mul a |>.div_const 2 |>.const_sub h
  convert h1 using 1
  · funext x; simp [xFree]
  · simp [vFree]; ring

theorem hasDerivAt_vFree (t : ℝ) : HasDerivAt (vFree a) (-a) t := by
  have h1 := ((hasDerivAt_id t).const_mul a).neg
  convert h1 using 1
  · funext x; simp [vFree]
  · simp

theorem hasDerivAt_xHit (t : ℝ) : HasDerivAt (xHit a h E) (vHit a h E t) t := by
  have h1 : HasDerivAt (fun s => s - tImpact a h) 1 t := (hasDerivAt_id t).sub_const _
  have h2 := (h1.const_mul (-(E * speed a h))).sub (((h1.pow 2).const_mul a).div_const 2)
  convert h2 using 1
  · funext x; simp only [xHit, Pi.sub_apply, Pi.pow_apply]
  · simp only [vHit, Nat.cast_ofNat]; ring

theorem hasDerivAt_vHit (t : ℝ) : HasDerivAt (vHit a h E) (-a) t := by
  have h1 : HasDerivAt (fun s => s - tImpact a h) 1 t := (hasDerivAt_id t).sub_const _
  have h2 := (h1.const_mul a).const_sub (-(E * speed a h))
  convert h2 using 1
  · funext x; simp only [vHit]
  · ring

/-- After the impact the run stays on the admissible side (no second impact). -/
theorem xHit_nonpos (ha : 0 < a) (hE : 0 ≤ E) {t : ℝ} (ht : tImpact a h ≤ t) :
    xHit a h E t ≤ 0 := by
  unfold xHit
  have hu : 0 ≤ t - tImpact a h := sub_nonneg.2 ht
  have hs := speed_nonneg (a := a) (h := h)
  nlinarith [mul_nonneg (mul_nonneg hE hs) hu, mul_nonneg ha.le (sq_nonneg (t - tImpact a h))]

/-! ### Lemma 1: the jump -/

/-- **Lemma 1, velocity.** `v_hit(s) - v_free(s) = -(1 + E) √(2ah)` for every `s`. -/
theorem jump_v (ha : 0 < a) (s : ℝ) :
    vHit a h E s - vFree a s = -(1 + E) * speed a h := by
  have e1 := a_mul_tImpact (h := h) ha
  unfold vHit vFree
  linear_combination e1

/-- **Lemma 1, position.** `x_hit(s) - x_free(s) = -(1 + E) (√(2ah) s + 2h)` for every `s`. -/
theorem jump_x (ha : 0 < a) (hh : 0 ≤ h) (s : ℝ) :
    xHit a h E s - xFree a h s = -(1 + E) * (speed a h * s + 2 * h) := by
  have e1 := a_mul_tImpact (h := h) ha
  have e2 := speed_mul_tImpact ha hh
  have e3 := a_mul_tImpact_sq ha hh
  unfold xHit xFree
  linear_combination s * e1 + E * e2 - (1 / 2 : ℝ) * e3

/-! ### Tightness: an exact graze is not Lipschitz -/

/-- An exact graze (apex height `0`) is its own free flight: the contact has zero normal speed,
so Newton's law changes nothing. -/
theorem graze_no_impulse : speed a 0 = 0 := by
  simp [speed]

/-- The learner's free flight with apex height `h` differs from the grazing expert's by exactly
`h` in position and `0` in velocity, at every time before contact. -/
theorem incoming_difference (t : ℝ) :
    xFree a h t - xFree a 0 t = h ∧ vFree a t - vFree a t = 0 := by
  constructor
  · simp [xFree]
  · ring

/-- For `a > 0` and `E ≥ 0`, at every time `s` the learner's post-impact velocity
formula `vHit a h E s` differs in absolute value from the grazing expert's free-flight
velocity `vFree a s` by exactly `(1 + E) √(2ah)` (`speed a h`, which is `0` when
`h ≤ 0`). The identity is stated for every `s`, not only after the impact time. -/
theorem outgoing_difference (ha : 0 < a) (hE : 0 ≤ E) (s : ℝ) :
    |vHit a h E s - vFree a s| = (1 + E) * speed a h := by
  rw [jump_v ha, neg_mul, abs_neg, abs_of_nonneg (mul_nonneg (by linarith) speed_nonneg)]

/-- **Tightness (Theorem 1, lower bound).** For any constant `C` there is
an incoming deviation `h > 0` whose outgoing velocity deviation
`(1 + E) √(2ah)` exceeds `C h`. So no bound linear in the incoming
deviation holds at a graze in this constant-acceleration event map. The
statement contains no action chunks, and no claim is made here for
chunked policies. -/
theorem grazing_not_lipschitz (ha : 0 < a) (hE : 0 ≤ E) (C : ℝ) :
    ∃ h > 0, C * h < (1 + E) * speed a h := by
  set h₀ := a / (C ^ 2 + 1) with hh₀
  have hpos : 0 < h₀ := by positivity
  refine ⟨h₀, hpos, ?_⟩
  have hlt : C ^ 2 * h₀ < a := by
    rw [hh₀, mul_div_assoc', div_lt_iff₀ (by positivity)]
    nlinarith
  have hsq : (C * h₀) ^ 2 < 2 * a * h₀ := by nlinarith
  have h1 : |C * h₀| < speed a h₀ := by
    unfold speed
    rw [Real.lt_sqrt (abs_nonneg _), sq_abs]
    exact hsq
  have h2 : speed a h₀ ≤ (1 + E) * speed a h₀ := by
    nlinarith [speed_nonneg (a := a) (h := h₀)]
  linarith [le_abs_self (C * h₀)]

/-- Quantitative form: for `a > 0`, `E ≥ 0` and `c * ε ≤ h`, the quantity
`(1 + E) * speed a h` -- the outgoing velocity deviation of `outgoing_difference` --
is at least `(1 + E) √(2 a (c ε))`. The order-`√ε` reading needs `c ε ≥ 0` with
`c` a fixed positive constant; no such hypothesis is in the statement, and for
`c ε < 0` the square root on the left is `0` in Lean's convention. -/
theorem outgoing_ge (ha : 0 < a) (hE : 0 ≤ E) {c ε : ℝ} (hcε : c * ε ≤ h) :
    (1 + E) * √(2 * a * (c * ε)) ≤ (1 + E) * speed a h := by
  unfold speed
  gcongr

/-! ### The square-root term of assumption (B) -/

/-- Post-event velocity in the constant-acceleration model, for any apex height `h`: by Lemma 1
when `h > 0`, and the free flight when `h ≤ 0` (then `speed a h = 0`). -/
noncomputable def vOut (a h E s : ℝ) : ℝ := vFree a s - (1 + E) * speed a h

theorem vOut_eq_vHit (ha : 0 < a) (s : ℝ) : vOut a h E s = vHit a h E s := by
  have := jump_v (h := h) (E := E) ha s
  unfold vOut
  linarith

theorem vOut_eq_vFree_of_nonpos (ha : 0 < a) (hh : h ≤ 0) (s : ℝ) :
    vOut a h E s = vFree a s := by
  have : speed a h = 0 := by
    unfold speed
    exact Real.sqrt_eq_zero'.2 (by nlinarith)
  simp [vOut, this]

/-- `√(2ah) = √(2a) √(h⁺)`. -/
lemma speed_eq (ha : 0 < a) : speed a h = √(2 * a) * √(max h 0) := by
  unfold speed
  rw [sqrt_max_zero, Real.sqrt_mul (by positivity)]

/-- **Event bound.** If two apex heights are within `D` of the margin `m`, the post-event
velocities differ by at most `2 (1 + E) √(2a) G(m, D)`. This is the square-root term of
assumption (B), with `K = 2 (1 + E) √(2a)`. -/
theorem event_bound (ha : 0 < a) (hE : 0 ≤ E) {h₁ h₂ m D : ℝ}
    (h₁m : |h₁ - m| ≤ D) (h₂m : |h₂ - m| ≤ D) (s : ℝ) :
    |vOut a h₁ E s - vOut a h₂ E s|
      ≤ 2 * (1 + E) * √(2 * a) * G m D := by
  have hL := lemma2 h₁ h₂ m D h₁m h₂m
  unfold vOut
  rw [speed_eq ha, speed_eq ha]
  have : vFree a s - (1 + E) * (√(2 * a) * √(max h₁ 0))
      - (vFree a s - (1 + E) * (√(2 * a) * √(max h₂ 0)))
      = -((1 + E) * √(2 * a)) * (√(max h₁ 0) - √(max h₂ 0)) := by ring
  rw [this, abs_mul, abs_neg, abs_of_nonneg (by positivity)]
  calc (1 + E) * √(2 * a) * |√(max h₁ 0) - √(max h₂ 0)|
      ≤ (1 + E) * √(2 * a) * (2 * G m D) := by gcongr
    _ = 2 * (1 + E) * √(2 * a) * G m D := by ring

end ContactDrift.Grazing
