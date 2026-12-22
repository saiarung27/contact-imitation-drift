import ContactDrift.CurvedStep
import ContactDrift.SqrtBound

/-!
# Curved walls, part 4: a G-shaped event bound, not yet assumption (B)

`Setting.event_bound` and `Setting.event_bound_one` bound the distance after an impact in terms of
the incoming distance `δ` and the square-root gap `|√H₁ - √H₂|` of the two apex heights. Assumption
(B) of the abstract recursion asks instead for `G(m, D)`, with `m` the margin and `D` proportional to
the incoming deviation. This file rewrites the square-root gap in that `G` shape. It does not by
itself establish assumption (B) for a closed loop. The both-impact bound still carries the
window, speed and curvature conditions and error terms proportional to
`e √H₂` at the explicit time and speed coefficients. The one-impact bound carries no `e` term
and no speed bound `M`, and `event_bound_one` assumes no apex, curvature bound or no-impact
condition for the second run; `event_bound_one_B` adds a second apex with `H₂ ≤ 0` and curvature
bounds along the second run, still with no `e` term and no `M`. No sampling-straddle condition is
a hypothesis of any of these statements. No theorem here composes either bound with the abstract
recursion, so supplying (B) for a given system remains a separate modelling step.

* `Gap.le_apex_all`: with gap curvature `≥ a_L ≥ 0` the gap along a run is concave, so a point where
  its rate vanishes is its maximum over the whole interval.
* `Setting.apex_height_compare`: if the gap `g` is `L_g`-Lipschitz on `U`, the apex heights of two
  runs that start `δ` apart differ by at most `L_g δ'`, `δ' = δ e^{L_F (b - a)}`, where `L_F` is
  the Lipschitz constant of the free dynamics. In Lean that constant is the field `Setting.K`; it
  is not the event-bound constant `K` of assumption (B).
* `Setting.apex_sqrt_compare`: hence, with the second run's apex height as the margin `m`,
  `|√(H₁⁺) - √(H₂⁺)| ≤ 2 G(m, L_g δ')` (`lemma2`). The positive parts matter in the
  hand reading, because an apex height can be negative for a run that misses; in Lean
  `√H` for negative `H` is `0`, which is `√(H⁺)`.
* `Setting.event_bound_B`, `Setting.event_bound_one_B`: the curved-wall event bounds with the
  square-root gap replaced by `2 G(m, L_g δ')`, which gives the `G(m, L_g δ')` term used in the manuscript. Those are `G`-shaped event bounds, not yet assumption (B): composing either into the abstract recursion for a given system, with constants checked for that system, is a separate modelling step. Only the both-impact form `event_bound_B` carries error terms proportional to `e √H₂` at the explicit time and speed coefficients, and the speed bound `M`, so a uniform constant for that form needs `H₂` bounded. The one-impact form `event_bound_one_B` has no `e` term and no `M`.

The Lipschitz bound on `g` is a hypothesis of these theorems, not a field of `Setting`; the round
obstacle satisfies that Lipschitz bound on its region (`Obstacle.setting_g_lip`), but applying the
event bounds there still needs runs staying in the region, apex and impact windows, and a positive
lower speed bound so that `a_L > 0` holds along the runs.
-/

namespace ContactDrift.Curved

open Real Set

namespace Gap

variable {aL aU t₀ t₁ : ℝ}

/-- **The apex is the highest point of the whole interval.** With curvature `≥ a_L ≥ 0` the gap is
concave, so a point where its rate vanishes is its maximum on `[t₀, t₁]`. -/
theorem le_apex_all (γ : Gap aL aU t₀ t₁) (haL : 0 ≤ aL) {s t : ℝ} (hs : s ∈ Icc t₀ t₁)
    (ht : t ∈ Icc t₀ t₁) (hapex : γ.dy s = 0) : γ.y t ≤ γ.y s := by
  have hanti : MonotoneOn (fun x => -γ.dy x) (Icc t₀ t₁) :=
    monotoneOn_of_hasDerivAt (f' := γ.A)
      (fun x hx => by
        convert (γ.hdy x hx).neg using 1
        simp)
      (fun x hx => haL.trans (γ.AL x hx))
  rcases le_total t s with hts | hst
  · have hmono : MonotoneOn γ.y (Icc t s) :=
      monotoneOn_of_hasDerivAt (f' := γ.dy)
        (fun x hx => γ.hy x ⟨ht.1.trans hx.1, hx.2.trans hs.2⟩)
        (fun x hx => by
          have h := hanti ⟨ht.1.trans hx.1, hx.2.trans hs.2⟩ hs hx.2
          simp only [hapex, neg_zero] at h
          linarith)
    exact hmono ⟨le_rfl, hts⟩ ⟨hts, le_rfl⟩ hts
  · have hmono : MonotoneOn (fun x => -γ.y x) (Icc s t) :=
      monotoneOn_of_hasDerivAt (f' := fun x => -γ.dy x)
        (fun x hx => (γ.hy x ⟨hs.1.trans hx.1, hx.2.trans ht.2⟩).neg)
        (fun x hx => by
          have h := hanti hs ⟨hs.1.trans hx.1, hx.2.trans ht.2⟩ hx.1
          simp only [hapex, neg_zero] at h
          show 0 ≤ -γ.dy x
          linarith)
    have h := hmono ⟨le_rfl, hst⟩ ⟨hst, le_rfl⟩ hst
    simp only at h
    linarith

end Gap

namespace Setting

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (S : Setting E)

/-- Two free runs stay within the drift `δ' = δ e^{K (b - a)}` on all of `[a, b]`. -/
theorem dist_le_driftB {z₁ z₂ : ℝ → E} {a b δ : ℝ} (h₁ : S.IsTraj z₁ a b) (h₂ : S.IsTraj z₂ a b)
    (h0 : ‖z₁ a - z₂ a‖ ≤ δ) {t : ℝ} (ht : t ∈ Icc a b) : ‖z₁ t - z₂ t‖ ≤ S.driftB δ a b := by
  have hδ : 0 ≤ δ := (norm_nonneg _).trans h0
  have hK : (0 : ℝ) ≤ S.K := S.K.2
  refine (S.drift h₁ h₂ h0 t ht).trans ?_
  unfold driftB
  gcongr
  exact ht.2

/-- **Apex heights of two runs.** If the gap `g` is `L_g`-Lipschitz on `U`, two free runs that start
`δ` apart and graze with curvature `-g₂ ∈ [a_L, a_U]`, `a_L ≥ 0`, have apex heights
`Hᵢ = g(zᵢ(sᵢ))` within `L_g δ'`. -/
theorem apex_height_compare {Lg aL aU δ a b : ℝ} (hLg0 : 0 ≤ Lg)
    (hLg : ∀ x ∈ S.U, ∀ x' ∈ S.U, |S.g x - S.g x'| ≤ Lg * ‖x - x'‖) (haL : 0 ≤ aL)
    {z₁ z₂ : ℝ → E} (hz₁ : S.IsTraj z₁ a b) (hz₂ : S.IsTraj z₂ a b)
    (hL₁ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₁ t)) (hU₁ : ∀ t ∈ Icc a b, -S.g₂ (z₁ t) ≤ aU)
    (hL₂ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₂ t)) (hU₂ : ∀ t ∈ Icc a b, -S.g₂ (z₂ t) ≤ aU)
    (h0 : ‖z₁ a - z₂ a‖ ≤ δ) {s₁ s₂ : ℝ} (hs₁ : s₁ ∈ Icc a b) (hs₂ : s₂ ∈ Icc a b)
    (ha₁ : S.g₁ (z₁ s₁) = 0) (ha₂ : S.g₁ (z₂ s₂) = 0) :
    |S.g (z₁ s₁) - S.g (z₂ s₂)| ≤ Lg * S.driftB δ a b := by
  have m₁ : S.g (z₁ s₂) ≤ S.g (z₁ s₁) := (S.gapOf hz₁ hL₁ hU₁).le_apex_all haL hs₁ hs₂ ha₁
  have m₂ : S.g (z₂ s₁) ≤ S.g (z₂ s₂) := (S.gapOf hz₂ hL₂ hU₂).le_apex_all haL hs₂ hs₁ ha₂
  have e₁ : Lg * ‖z₁ s₁ - z₂ s₁‖ ≤ Lg * S.driftB δ a b :=
    mul_le_mul_of_nonneg_left (S.dist_le_driftB hz₁ hz₂ h0 hs₁) hLg0
  have e₂ : Lg * ‖z₁ s₂ - z₂ s₂‖ ≤ Lg * S.driftB δ a b :=
    mul_le_mul_of_nonneg_left (S.dist_le_driftB hz₁ hz₂ h0 hs₂) hLg0
  have l₁ := hLg _ (hz₁ s₁ hs₁).2 _ (hz₂ s₁ hs₁).2
  have l₂ := hLg _ (hz₁ s₂ hs₂).2 _ (hz₂ s₂ hs₂).2
  rw [abs_le] at l₁ l₂ ⊢
  constructor <;> linarith [l₁.1, l₁.2, l₂.1, l₂.2]

/-- **The square-root gap as a $G$ term.** With the second run's apex height as the margin
`m = H₂`: `|√(H₁⁺) - √(H₂⁺)| ≤ 2 G(m, L_g δ')`, written in Lean with `√Hᵢ`, which is
`0` for negative `Hᵢ`. -/
theorem apex_sqrt_compare {Lg aL aU δ a b : ℝ} (hLg0 : 0 ≤ Lg)
    (hLg : ∀ x ∈ S.U, ∀ x' ∈ S.U, |S.g x - S.g x'| ≤ Lg * ‖x - x'‖) (haL : 0 ≤ aL)
    {z₁ z₂ : ℝ → E} (hz₁ : S.IsTraj z₁ a b) (hz₂ : S.IsTraj z₂ a b)
    (hL₁ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₁ t)) (hU₁ : ∀ t ∈ Icc a b, -S.g₂ (z₁ t) ≤ aU)
    (hL₂ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₂ t)) (hU₂ : ∀ t ∈ Icc a b, -S.g₂ (z₂ t) ≤ aU)
    (h0 : ‖z₁ a - z₂ a‖ ≤ δ) {s₁ s₂ : ℝ} (hs₁ : s₁ ∈ Icc a b) (hs₂ : s₂ ∈ Icc a b)
    (ha₁ : S.g₁ (z₁ s₁) = 0) (ha₂ : S.g₁ (z₂ s₂) = 0) :
    |√(S.g (z₁ s₁)) - √(S.g (z₂ s₂))| ≤ 2 * G (S.g (z₂ s₂)) (Lg * S.driftB δ a b) := by
  have h := S.apex_height_compare hLg0 hLg haL hz₁ hz₂ hL₁ hU₁ hL₂ hU₂ h0 hs₁ hs₂ ha₁ ha₂
  have hD : 0 ≤ Lg * S.driftB δ a b := (abs_nonneg _).trans h
  have h2 : |S.g (z₂ s₂) - S.g (z₂ s₂)| ≤ Lg * S.driftB δ a b := by simpa using hD
  have := lemma2 (S.g (z₁ s₁)) (S.g (z₂ s₂)) (S.g (z₂ s₂)) (Lg * S.driftB δ a b) h h2
  rwa [sqrt_max_zero, sqrt_max_zero] at this

/-- `timeB` with the square-root gap `|√H₁ - √H₂|` replaced by any `X`. -/
noncomputable def timeX (M aL aU δ a b X H₂ : ℝ) : ℝ :=
  S.L₁ * S.driftB δ a b / aL
    + √(2 * aU) / aL * (X + S.eCurv M aL δ a b * √H₂ / aL)

/-- `speedB` with the square-root gap replaced by any `X`. -/
noncomputable def speedX (M aL aU δ a b X H₂ : ℝ) : ℝ :=
  aU * (√(2 * aU) / aL) * (X + S.eCurv M aL δ a b * √H₂ / aL)
    + S.eCurv M aL δ a b * √(2 * H₂ / aL)

/-- `stepB` with the square-root gap replaced by any `X`. -/
noncomputable def stepX (Er M aL aU W δ a b X H₂ : ℝ) : ℝ :=
  exp (S.K * (b - a)) * ((1 + (1 + Er) * (aU * W) * S.LV)
      * (S.driftB δ a b + M * S.timeX M aL aU δ a b X H₂)
    + M * S.timeX M aL aU δ a b X H₂ + (1 + Er) * S.MV * S.speedX M aL aU δ a b X H₂)

theorem stepB_eq_stepX (Er M aL aU W δ a b H₁ H₂ : ℝ) :
    S.stepB Er M aL aU W δ a b H₁ H₂ = S.stepX Er M aL aU W δ a b |√H₁ - √H₂| H₂ := rfl

/-- `stepX` is monotone in the square-root gap. -/
theorem stepX_mono {Er M aL aU W δ a b X Y H₂ : ℝ} (hEr : 0 ≤ Er) (hM : 0 ≤ M) (haL : 0 < aL)
    (haU : 0 ≤ aU) (hW : 0 ≤ W) (hXY : X ≤ Y) :
    S.stepX Er M aL aU W δ a b X H₂ ≤ S.stepX Er M aL aU W δ a b Y H₂ := by
  have hLV := S.hLV
  have hMV := S.hMV
  unfold stepX timeX speedX
  gcongr

/-- **Curved-wall event bound with a $G$ term, both runs impact.** As `event_bound`, with the
square-root gap replaced by `2 G(m, L_g δ')`, where `m = H₂` is the second run's apex height. -/
theorem event_bound_B {Er aL aU M W δ a b Lg : ℝ} (hEr : 0 ≤ Er) (haL : 0 < aL) (hM : 0 ≤ M)
    (hδ : 0 ≤ δ) (hLg0 : 0 ≤ Lg)
    (hLg : ∀ x ∈ S.U, ∀ x' ∈ S.U, |S.g x - S.g x'| ≤ Lg * ‖x - x'‖)
    {z₁ z₂ w₁ w₂ : ℝ → E} (hz₁ : S.IsTraj z₁ a b) (hz₂ : S.IsTraj z₂ a b)
    (hM₂ : ∀ t ∈ Icc a b, ‖S.F (z₂ t)‖ ≤ M)
    (hL₁ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₁ t)) (hU₁ : ∀ t ∈ Icc a b, -S.g₂ (z₁ t) ≤ aU)
    (hL₂ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₂ t)) (hU₂ : ∀ t ∈ Icc a b, -S.g₂ (z₂ t) ≤ aU)
    (h0 : ‖z₁ a - z₂ a‖ ≤ δ)
    {s₁ s₂ u₁ u₂ : ℝ} (hs₁ : s₁ ∈ Icc a b) (hs₂ : s₂ ∈ Icc a b)
    (ha₁ : S.g₁ (z₁ s₁) = 0) (ha₂ : S.g₁ (z₂ s₂) = 0) (hW₁ : a ≤ s₁ - W) (hW₂ : a ≤ s₂ - W)
    (hu₁ : u₁ ∈ Icc 0 W) (hu₂ : u₂ ∈ Icc 0 W)
    (hc₁ : S.g (z₁ (s₁ - u₁)) = 0) (hc₂ : S.g (z₂ (s₂ - u₂)) = 0)
    (hw₁ : S.IsTraj w₁ (s₁ - u₁) b) (hw₂ : S.IsTraj w₂ (s₂ - u₂) b)
    (hMw₁ : ∀ t ∈ Icc (s₁ - u₁) b, ‖S.F (w₁ t)‖ ≤ M)
    (hMw₂ : ∀ t ∈ Icc (s₂ - u₂) b, ‖S.F (w₂ t)‖ ≤ M)
    (hr₁ : w₁ (s₁ - u₁) = S.reset Er (z₁ (s₁ - u₁)))
    (hr₂ : w₂ (s₂ - u₂) = S.reset Er (z₂ (s₂ - u₂)))
    {t : ℝ} (ht₁ : s₁ - u₁ ≤ t) (ht₂ : s₂ - u₂ ≤ t) (htb : t ≤ b) :
    ‖w₁ t - w₂ t‖ ≤ S.stepX Er M aL aU W δ a b
      (2 * G (S.g (z₂ s₂)) (Lg * S.driftB δ a b)) (S.g (z₂ s₂)) := by
  have h := S.event_bound hEr haL hM hδ hz₁ hz₂ hM₂ hL₁ hU₁ hL₂ hU₂ h0 hs₁ hs₂ ha₁ ha₂ hW₁ hW₂
    hu₁ hu₂ hc₁ hc₂ hw₁ hw₂ hMw₁ hMw₂ hr₁ hr₂ ht₁ ht₂ htb
  rw [stepB_eq_stepX] at h
  have haU : 0 ≤ aU := haL.le.trans ((hL₁ s₁ hs₁).trans (hU₁ s₁ hs₁))
  exact h.trans (S.stepX_mono hEr hM haL haU (hu₁.1.trans hu₁.2)
    (S.apex_sqrt_compare hLg0 hLg haL.le hz₁ hz₂ hL₁ hU₁ hL₂ hU₂ h0 hs₁ hs₂ ha₁ ha₂))

/-- **Curved-wall event bound with a $G$ term, only run 1 impacts.** As `event_bound_one`, with
run 2's apex height `m = H₂ = g(z₂(s₂)) ≤ 0` read at its apex, and the square-root gap replaced by
`2 G(m, L_g δ')`. -/
theorem event_bound_one_B {Er aL aU W δ a b Lg : ℝ} (hEr : 0 ≤ Er) (haL : 0 < aL) (hδ : 0 ≤ δ)
    (hLg0 : 0 ≤ Lg) (hLg : ∀ x ∈ S.U, ∀ x' ∈ S.U, |S.g x - S.g x'| ≤ Lg * ‖x - x'‖)
    {z₁ z₂ w₁ : ℝ → E} (hz₁ : S.IsTraj z₁ a b) (hz₂ : S.IsTraj z₂ a b)
    (hL₁ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₁ t)) (hU₁ : ∀ t ∈ Icc a b, -S.g₂ (z₁ t) ≤ aU)
    (hL₂ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₂ t)) (hU₂ : ∀ t ∈ Icc a b, -S.g₂ (z₂ t) ≤ aU)
    (h0 : ‖z₁ a - z₂ a‖ ≤ δ) {s₁ u₁ s₂ : ℝ} (hs₁ : s₁ ∈ Icc a b) (ha₁ : S.g₁ (z₁ s₁) = 0)
    (hW₁ : a ≤ s₁ - W) (hu₁ : u₁ ∈ Icc 0 W) (hc₁ : S.g (z₁ (s₁ - u₁)) = 0)
    (hs₂ : s₂ ∈ Icc a b) (ha₂ : S.g₁ (z₂ s₂) = 0) (hH₂ : S.g (z₂ s₂) ≤ 0)
    (hw₁ : S.IsTraj w₁ (s₁ - u₁) b) (hr₁ : w₁ (s₁ - u₁) = S.reset Er (z₁ (s₁ - u₁)))
    {t : ℝ} (ht₁ : s₁ - u₁ ≤ t) (htb : t ≤ b) :
    ‖w₁ t - z₂ t‖ ≤ exp (S.K * (b - a)) * (S.driftB δ a b
      + (1 + Er) * S.MV * (aU * √(2 / aL)) * (2 * G (S.g (z₂ s₂)) (Lg * S.driftB δ a b))) := by
  have h := S.event_bound_one hEr haL hδ hz₁ hz₂ hL₁ hU₁ h0 hs₁ ha₁ hW₁ hu₁ hc₁ hH₂ hw₁ hr₁ ht₁ htb
  have hX := S.apex_sqrt_compare hLg0 hLg haL.le hz₁ hz₂ hL₁ hU₁ hL₂ hU₂ h0 hs₁ hs₂ ha₁ ha₂
  have hMV := S.hMV
  have haU : 0 ≤ aU := haL.le.trans ((hL₁ s₁ hs₁).trans (hU₁ s₁ hs₁))
  refine h.trans (mul_le_mul_of_nonneg_left (add_le_add le_rfl ?_) (exp_pos _).le)
  exact mul_le_mul_of_nonneg_left hX (by positivity)

end Setting

end ContactDrift.Curved
