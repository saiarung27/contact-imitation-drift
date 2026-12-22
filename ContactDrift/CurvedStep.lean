import ContactDrift.CurvedGap

/-!
# Curved walls, part 3: the step map near a graze

The state `z` lives in a real normed space `E` (positions and velocities, any dimension). Inside a
region `U`:

* free dynamics `z' = F(z)` with `F` Lipschitz on `U` (state-dependent forces, any smooth model);
* the gap to the wall `g(z)`, its rate `g₁ = Dg·F` and its curvature term `g₂ = Dg₁·F`
  (a curved wall `φ(q) ≤ 0` gives `g = φ(q)`, `g₁ = ∇φ(q)·v`, `g₂ = vᵀ∇²φ(q)v + ∇φ(q)·a`), with
  `g₁` and `g₂` Lipschitz on `U`;
* the Newton impact `R(z) = z - (1 + E) g₁(z) V(z)`, where `V` moves only the velocity
  (`g(z - c V z) = g z`) and is normalized so that `g₁(z - c V z) = g₁(z) - c`, for `z ∈ U`. For a mass matrix
  `M(q)` and wall normal `n = ∇φ(q)` this is `V = (0, M⁻¹n / (nᵀM⁻¹n))`, Newton's law in the mass
  metric. Then `g(R z) = g z` and `g₁(R z) = -E g₁(z)` (`g_reset`, `g₁_reset`).

All of this is recorded in `Setting`. Proved here:

* `drift`: two free trajectories separate at most like `δ e^{L_F (b - a)}` over an interval, where
  `L_F` is the Lipschitz constant of the free dynamics, stored in Lean as the field `Setting.K`
  and not the event-bound constant `K` of assumption (B),
  `[a, b]`, with the elapsed duration `b - a` in the exponent, not the absolute time (Gronwall, mathlib's
  `dist_le_of_trajectories_ODE_of_mem`);
* `gapOf`: along a free trajectory with curvature `-g₂ ∈ [a_L, a_U]`, the gap is a `Gap`;
* `no_second_contact`: after the impact the run stays on the admissible side;
* `event_bound`: if both runs graze and impact, with apex and impact-window bounds and curvature
  bounds along both runs, post-impact free trajectories from the Newton resets, and a speed bound
  `M` for the second free run and both post-impact runs, their states after the impact differ by
  at most an explicit expression in the initial distance `δ` and `|√H₁ - √H₂|` (apex heights),
  carrying error terms proportional to `e √H₂` at the explicit time and speed
  coefficients. This is a curved-wall event bound under those conditions,
  not a Lean composition theorem into assumption (B) or the abstract recursion;
* `event_bound_one`: if only the first run is assumed to graze and impact, with its apex,
  curvature window and post-impact free trajectory, the bound has no `e` term and no speed bound
  `M`, and no apex, curvature bound or no-impact condition for the second run is assumed. There
  `H₂ ≤ 0` is only a nonpositive parameter. No sampling-straddle condition is a hypothesis of
  either statement.

What stays an assumption here is the setting itself: smoothness and Lipschitz bounds on `U`, the
curvature bounds along the runs (non-degenerate grazing), and that the runs stay in `U`. The case
where only one of the two runs impacts is `event_bound_one`, below.
-/

namespace ContactDrift.Curved

open Real Set

/-- The smooth setting near a curved wall (see the module docstring). -/
structure Setting (E : Type*) [NormedAddCommGroup E] [NormedSpace ℝ E] where
  U : Set E
  F : E → E
  K : NNReal
  hF : LipschitzOnWith K F U
  g : E → ℝ
  g₁ : E → ℝ
  g₂ : E → ℝ
  Dg : E → E →L[ℝ] ℝ
  Dg₁ : E → E →L[ℝ] ℝ
  hg : ∀ x ∈ U, HasFDerivAt g (Dg x) x
  hg₁ : ∀ x ∈ U, HasFDerivAt g₁ (Dg₁ x) x
  hgF : ∀ x ∈ U, Dg x (F x) = g₁ x
  hg₁F : ∀ x ∈ U, Dg₁ x (F x) = g₂ x
  L₁ : ℝ
  L₂ : ℝ
  hL₁ : 0 ≤ L₁
  hL₂ : 0 ≤ L₂
  lip₁ : ∀ x ∈ U, ∀ x' ∈ U, |g₁ x - g₁ x'| ≤ L₁ * ‖x - x'‖
  lip₂ : ∀ x ∈ U, ∀ x' ∈ U, |g₂ x - g₂ x'| ≤ L₂ * ‖x - x'‖
  V : E → E
  LV : ℝ
  MV : ℝ
  hLV : 0 ≤ LV
  hMV : 0 ≤ MV
  lipV : ∀ x ∈ U, ∀ x' ∈ U, ‖V x - V x'‖ ≤ LV * ‖x - x'‖
  bddV : ∀ x ∈ U, ‖V x‖ ≤ MV
  gV : ∀ x ∈ U, ∀ c : ℝ, g (x - c • V x) = g x
  g₁V : ∀ x ∈ U, ∀ c : ℝ, g₁ (x - c • V x) = g₁ x - c

namespace Setting

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E] (S : Setting E)

/-- Newton impact map with restitution `Er`: `R(z) = z - (1 + Er) g₁(z) V(z)`. -/
def reset (Er : ℝ) (x : E) : E := x - ((1 + Er) * S.g₁ x) • S.V x

/-- The impact does not move the position: the gap is unchanged. -/
theorem g_reset (Er : ℝ) {x : E} (hx : x ∈ S.U) : S.g (S.reset Er x) = S.g x := S.gV x hx _

/-- Newton's law: the normal rate reverses with restitution, `g₁(R z) = -E g₁(z)`. -/
theorem g₁_reset (Er : ℝ) {x : E} (hx : x ∈ S.U) : S.g₁ (S.reset Er x) = -Er * S.g₁ x := by
  rw [reset, S.g₁V x hx]
  ring

/-- A free trajectory on `[a, b]` that stays in `U`. -/
def IsTraj (z : ℝ → E) (a b : ℝ) : Prop :=
  ∀ t ∈ Icc a b, HasDerivAt z (S.F (z t)) t ∧ z t ∈ S.U

/-- **Gronwall.** Two free trajectories separate at most like `δ e^{K (t - a)}`. -/
theorem drift {z₁ z₂ : ℝ → E} {a b δ : ℝ} (h₁ : S.IsTraj z₁ a b) (h₂ : S.IsTraj z₂ a b)
    (h0 : ‖z₁ a - z₂ a‖ ≤ δ) : ∀ t ∈ Icc a b, ‖z₁ t - z₂ t‖ ≤ δ * exp (S.K * (t - a)) := by
  intro t ht
  have key := dist_le_of_trajectories_ODE_of_mem (v := fun _ => S.F) (s := fun _ => S.U)
    (δ := δ)
    (fun _ _ => S.hF)
    (fun t ht => (h₁ t ht).1.continuousAt.continuousWithinAt)
    (fun t ht => (h₁ t (Ico_subset_Icc_self ht)).1.hasDerivWithinAt)
    (fun t ht => (h₁ t (Ico_subset_Icc_self ht)).2)
    (fun t ht => (h₂ t ht).1.continuousAt.continuousWithinAt)
    (fun t ht => (h₂ t (Ico_subset_Icc_self ht)).1.hasDerivWithinAt)
    (fun t ht => (h₂ t (Ico_subset_Icc_self ht)).2)
    (by rw [dist_eq_norm]; exact h0) t ht
  rw [dist_eq_norm] at key
  exact key

/-- A trajectory with speed at most `M` is `M`-Lipschitz in time. -/
theorem traj_lip {z : ℝ → E} {a b M : ℝ} (hz : S.IsTraj z a b)
    (hM : ∀ t ∈ Icc a b, ‖S.F (z t)‖ ≤ M) {t t' : ℝ} (ht : t ∈ Icc a b) (ht' : t' ∈ Icc a b) :
    ‖z t - z t'‖ ≤ M * |t - t'| := by
  have := (convex_Icc a b).norm_image_sub_le_of_norm_hasDerivWithin_le
    (f := z) (f' := fun s => S.F (z s)) (fun s hs => (hz s hs).1.hasDerivWithinAt) hM ht' ht
  rwa [Real.norm_eq_abs] at this

/-- Along a free trajectory with curvature `-g₂ ∈ [a_L, a_U]`, the gap is a `Gap`. -/
def gapOf {z : ℝ → E} {a b aL aU : ℝ} (hz : S.IsTraj z a b)
    (hL : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z t)) (hU : ∀ t ∈ Icc a b, -S.g₂ (z t) ≤ aU) :
    Gap aL aU a b where
  y := fun t => S.g (z t)
  dy := fun t => S.g₁ (z t)
  A := fun t => -S.g₂ (z t)
  hy := fun t ht => by
    have := (S.hg _ (hz t ht).2).comp_hasDerivAt t (hz t ht).1
    rw [S.hgF _ (hz t ht).2] at this
    exact this
  hdy := fun t ht => by
    have := (S.hg₁ _ (hz t ht).2).comp_hasDerivAt t (hz t ht).1
    rw [S.hg₁F _ (hz t ht).2] at this
    convert this using 1
    · rfl
    · simp
  AL := hL
  AU := hU

/-- **No second contact.** After the impact at `τ` (gap `0`), the post-impact trajectory, whose
curvature is still `≥ a_L ≥ 0`, stays on the admissible side `g ≤ 0` until `b`. -/
theorem no_second_contact {Er aL : ℝ} (hEr : 0 ≤ Er) (haL : 0 ≤ aL) {z w : ℝ → E} {τ b : ℝ}
    (hw : S.IsTraj w τ b) (hzU : z τ ∈ S.U) (hw0 : w τ = S.reset Er (z τ)) (hgz : S.g (z τ) = 0)
    (hS : 0 ≤ S.g₁ (z τ)) (hL : ∀ t ∈ Icc τ b, aL ≤ -S.g₂ (w t)) :
    ∀ t ∈ Icc τ b, S.g (w t) ≤ 0 := by
  -- the gap rate after the impact is `≤ 0` and decreasing, so the gap stays `≤ 0`
  have hrate0 : S.g₁ (w τ) ≤ 0 := by
    rw [hw0, S.g₁_reset Er hzU]
    nlinarith
  have hdec : ∀ t ∈ Icc τ b, S.g₁ (w t) ≤ 0 := by
    have hm : MonotoneOn (fun t => -S.g₁ (w t)) (Icc τ b) :=
      monotoneOn_of_hasDerivAt (f' := fun t => -S.g₂ (w t))
        (fun t ht => by
          have := (S.hg₁ _ (hw t ht).2).comp_hasDerivAt t (hw t ht).1
          rw [S.hg₁F _ (hw t ht).2] at this
          exact this.neg)
        (fun t ht => by linarith [hL t ht])
    intro t ht
    have := hm ⟨le_rfl, ht.1.trans ht.2⟩ ht ht.1
    simp only at this
    linarith
  have hm : MonotoneOn (fun t => -S.g (w t)) (Icc τ b) :=
    monotoneOn_of_hasDerivAt (f' := fun t => -S.g₁ (w t))
      (fun t ht => by
        have := (S.hg _ (hw t ht).2).comp_hasDerivAt t (hw t ht).1
        rw [S.hgF _ (hw t ht).2] at this
        exact this.neg)
      (fun t ht => by linarith [hdec t ht])
  intro t ht
  have := hm ⟨le_rfl, ht.1.trans ht.2⟩ ht ht.1
  simp only [hw0, S.g_reset Er hzU, hgz, neg_zero] at this
  linarith

/-- The impact map is Lipschitz up to the impact speeds:
`‖R z₁ - R z₂‖ ≤ (1 + (1+E) |g₁ z₂| L_V) ‖z₁ - z₂‖ + (1+E) M_V |g₁ z₁ - g₁ z₂|`. -/
theorem reset_diff {Er : ℝ} (hEr : 0 ≤ Er) {x₁ x₂ : E} (h₁ : x₁ ∈ S.U) (h₂ : x₂ ∈ S.U) :
    ‖S.reset Er x₁ - S.reset Er x₂‖
      ≤ (1 + (1 + Er) * |S.g₁ x₂| * S.LV) * ‖x₁ - x₂‖
        + (1 + Er) * S.MV * |S.g₁ x₁ - S.g₁ x₂| := by
  unfold reset
  have hsplit : x₁ - ((1 + Er) * S.g₁ x₁) • S.V x₁ - (x₂ - ((1 + Er) * S.g₁ x₂) • S.V x₂)
      = (x₁ - x₂) - (((1 + Er) * (S.g₁ x₁ - S.g₁ x₂)) • S.V x₁
          + ((1 + Er) * S.g₁ x₂) • (S.V x₁ - S.V x₂)) := by
    simp only [smul_sub, sub_smul, mul_sub]
    abel
  rw [hsplit]
  have hE : 0 ≤ 1 + Er := by linarith
  have n1 : ‖((1 + Er) * (S.g₁ x₁ - S.g₁ x₂)) • S.V x₁‖
      ≤ (1 + Er) * S.MV * |S.g₁ x₁ - S.g₁ x₂| := by
    rw [norm_smul, Real.norm_eq_abs, abs_mul, abs_of_nonneg hE]
    have := S.bddV x₁ h₁
    calc (1 + Er) * |S.g₁ x₁ - S.g₁ x₂| * ‖S.V x₁‖
        ≤ (1 + Er) * |S.g₁ x₁ - S.g₁ x₂| * S.MV := by gcongr
      _ = (1 + Er) * S.MV * |S.g₁ x₁ - S.g₁ x₂| := by ring
  have n2 : ‖((1 + Er) * S.g₁ x₂) • (S.V x₁ - S.V x₂)‖
      ≤ (1 + Er) * |S.g₁ x₂| * S.LV * ‖x₁ - x₂‖ := by
    rw [norm_smul, Real.norm_eq_abs, abs_mul, abs_of_nonneg hE]
    have := S.lipV x₁ h₁ x₂ h₂
    calc (1 + Er) * |S.g₁ x₂| * ‖S.V x₁ - S.V x₂‖
        ≤ (1 + Er) * |S.g₁ x₂| * (S.LV * ‖x₁ - x₂‖) := by gcongr
      _ = (1 + Er) * |S.g₁ x₂| * S.LV * ‖x₁ - x₂‖ := by ring
  calc ‖(x₁ - x₂) - (((1 + Er) * (S.g₁ x₁ - S.g₁ x₂)) • S.V x₁
          + ((1 + Er) * S.g₁ x₂) • (S.V x₁ - S.V x₂))‖
      ≤ ‖x₁ - x₂‖ + (‖((1 + Er) * (S.g₁ x₁ - S.g₁ x₂)) • S.V x₁‖
          + ‖((1 + Er) * S.g₁ x₂) • (S.V x₁ - S.V x₂)‖) :=
        (norm_sub_le _ _).trans (add_le_add le_rfl (norm_add_le _ _))
    _ ≤ (1 + (1 + Er) * |S.g₁ x₂| * S.LV) * ‖x₁ - x₂‖
          + (1 + Er) * S.MV * |S.g₁ x₁ - S.g₁ x₂| := by nlinarith

lemma IsTraj.mono {z : ℝ → E} {a a' b : ℝ} (hz : S.IsTraj z a b) (h : a ≤ a') : S.IsTraj z a' b :=
  fun t ht => hz t ⟨h.trans ht.1, ht.2⟩

/-- The drift `δ' = δ e^{K (b - a)}` over `[a, b]`. -/
noncomputable def driftB (δ a b : ℝ) : ℝ := δ * exp (S.K * (b - a))

/-- The curvature mismatch `e = L₂ δ' + L₂ M (L₁ δ' / a_L)` read from the two apexes. -/
noncomputable def eCurv (M aL δ a b : ℝ) : ℝ :=
  S.L₂ * S.driftB δ a b + S.L₂ * M * (S.L₁ * S.driftB δ a b / aL)

/-- Bound on the impact-time difference. -/
noncomputable def timeB (M aL aU δ a b H₁ H₂ : ℝ) : ℝ :=
  S.L₁ * S.driftB δ a b / aL
    + √(2 * aU) / aL * (|√H₁ - √H₂| + S.eCurv M aL δ a b * √H₂ / aL)

/-- Bound on the impact-speed difference. -/
noncomputable def speedB (M aL aU δ a b H₁ H₂ : ℝ) : ℝ :=
  aU * (√(2 * aU) / aL) * (|√H₁ - √H₂| + S.eCurv M aL δ a b * √H₂ / aL)
    + S.eCurv M aL δ a b * √(2 * H₂ / aL)

/-- The right-hand side of `event_bound`:
`e^{K(b-a)} ((1 + (1+E) a_U W L_V)(δ' + M T) + M T + (1+E) M_V Σ)`, with `T = timeB`,
`Σ = speedB`. It is linear in `δ` and in `|√H₁ - √H₂|` for bounded `H₂`. -/
noncomputable def stepB (Er M aL aU W δ a b H₁ H₂ : ℝ) : ℝ :=
  exp (S.K * (b - a)) * ((1 + (1 + Er) * (aU * W) * S.LV)
      * (S.driftB δ a b + M * S.timeB M aL aU δ a b H₁ H₂)
    + M * S.timeB M aL aU δ a b H₁ H₂ + (1 + Er) * S.MV * S.speedB M aL aU δ a b H₁ H₂)

/-- **Curved-wall event bound (both runs impact).** Two free runs start `δ` apart, graze a curved
wall (apex heights `Hᵢ = g(zᵢ(sᵢ)) ≥ 0`, curvature `-g₂ ∈ [a_L, a_U]`), impact at
`τᵢ = sᵢ - uᵢ`, are reset by Newton's law and continue freely. At any time `t ≥ τ₁, τ₂` their
states differ by at most `stepB`. Its time and speed terms carry `√H₂` coefficients, so a clean linear reading needs `H₂` bounded and the full hypotheses below; no composition into the abstract recursion is proved here. -/
theorem event_bound {Er aL aU M W δ a b : ℝ} (hEr : 0 ≤ Er) (haL : 0 < aL) (hM : 0 ≤ M)
    (hδ : 0 ≤ δ) {z₁ z₂ w₁ w₂ : ℝ → E} (hz₁ : S.IsTraj z₁ a b) (hz₂ : S.IsTraj z₂ a b)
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
    ‖w₁ t - w₂ t‖ ≤ S.stepB Er M aL aU W δ a b (S.g (z₁ s₁)) (S.g (z₂ s₂)) := by
  set γ₁ := S.gapOf hz₁ hL₁ hU₁
  set γ₂ := S.gapOf hz₂ hL₂ hU₂
  set τ₁ := s₁ - u₁
  set τ₂ := s₂ - u₂
  have hτ₁ : τ₁ ∈ Icc a b := Gap.mem_of_window hs₁ hW₁ hu₁
  have hτ₂ : τ₂ ∈ Icc a b := Gap.mem_of_window hs₂ hW₂ hu₂
  have hK : (0 : ℝ) ≤ S.K := S.K.2
  have hexp1 : 1 ≤ exp (S.K * (b - a)) := Real.one_le_exp (by nlinarith [hs₁.1, hs₁.2])
  set D' := S.driftB δ a b with hD'
  have hD'0 : 0 ≤ D' := by rw [hD']; unfold driftB; positivity
  -- drift of the free runs
  have hdrift : ∀ t ∈ Icc a b, ‖z₁ t - z₂ t‖ ≤ D' := by
    intro t ht
    refine (S.drift hz₁ hz₂ h0 t ht).trans ?_
    rw [hD']; unfold driftB
    gcongr
    · exact ht.2
  -- gap differences
  have hdy : ∀ t ∈ Icc a b, |γ₁.dy t - γ₂.dy t| ≤ S.L₁ * D' := fun t ht =>
    (S.lip₁ _ (hz₁ t ht).2 _ (hz₂ t ht).2).trans (mul_le_mul_of_nonneg_left (hdrift t ht) S.hL₁)
  have hA : ∀ t ∈ Icc a b, |γ₁.A t - γ₂.A t| ≤ S.L₂ * D' := by
    intro t ht
    have := (S.lip₂ _ (hz₁ t ht).2 _ (hz₂ t ht).2).trans
      (mul_le_mul_of_nonneg_left (hdrift t ht) S.hL₂)
    calc |γ₁.A t - γ₂.A t| = |S.g₂ (z₁ t) - S.g₂ (z₂ t)| := by
          show |-S.g₂ (z₁ t) - -S.g₂ (z₂ t)| = _
          rw [← abs_neg]; ring_nf
      _ ≤ S.L₂ * D' := this
  have hlip : ∀ t ∈ Icc a b, ∀ t' ∈ Icc a b, |γ₂.A t - γ₂.A t'| ≤ S.L₂ * M * |t - t'| := by
    intro t ht t' ht'
    have := (S.lip₂ _ (hz₂ t ht).2 _ (hz₂ t' ht').2).trans
      (mul_le_mul_of_nonneg_left (S.traj_lip hz₂ hM₂ ht ht') S.hL₂)
    calc |γ₂.A t - γ₂.A t'| = |S.g₂ (z₂ t) - S.g₂ (z₂ t')| := by
          show |-S.g₂ (z₂ t) - -S.g₂ (z₂ t')| = _
          rw [← abs_neg]; ring_nf
      _ ≤ S.L₂ * (M * |t - t'|) := this
      _ = S.L₂ * M * |t - t'| := by ring
  -- impact comparison
  obtain ⟨hS, hT⟩ := Gap.impact_compare γ₁ γ₂ haL (mul_nonneg S.hL₁ hD'0)
    (mul_nonneg S.hL₂ hD'0) (mul_nonneg S.hL₂ hM) hdy hA hlip hs₁ hs₂ ha₁ ha₂ hW₁ hW₂ hu₁ hu₂
    hc₁ hc₂
  have hSb : |S.g₁ (z₁ τ₁) - S.g₁ (z₂ τ₂)| ≤ S.speedB M aL aU δ a b (S.g (z₁ s₁)) (S.g (z₂ s₂)) :=
    hS
  have hTb : |τ₁ - τ₂| ≤ S.timeB M aL aU δ a b (S.g (z₁ s₁)) (S.g (z₂ s₂)) := hT
  set Tb := S.timeB M aL aU δ a b (S.g (z₁ s₁)) (S.g (z₂ s₂))
  set Sb := S.speedB M aL aU δ a b (S.g (z₁ s₁)) (S.g (z₂ s₂))
  -- impact speed of run 2 is at most `a_U W`
  have hS₂ : |S.g₁ (z₂ τ₂)| ≤ aU * W := by
    have hge := (γ₂.toApex hs₂ hW₂ ha₂).β_ge hu₂
    have hle := (γ₂.toApex hs₂ hW₂ ha₂).β_le hu₂
    have e : (γ₂.toApex hs₂ hW₂ ha₂).β u₂ = S.g₁ (z₂ τ₂) := rfl
    rw [e] at hge hle
    rw [abs_of_nonneg (le_trans (by nlinarith [hu₂.1]) hge)]
    exact hle.trans (mul_le_mul_of_nonneg_left hu₂.2 (haL.le.trans
      ((γ₂.AL τ₂ hτ₂).trans (γ₂.AU τ₂ hτ₂))))
  -- states at the two impacts
  have hzz : ‖z₁ τ₁ - z₂ τ₂‖ ≤ D' + M * Tb := by
    calc ‖z₁ τ₁ - z₂ τ₂‖ ≤ ‖z₁ τ₁ - z₂ τ₁‖ + ‖z₂ τ₁ - z₂ τ₂‖ := norm_sub_le_norm_sub_add_norm_sub _ _ _
      _ ≤ D' + M * |τ₁ - τ₂| := add_le_add (hdrift τ₁ hτ₁) (S.traj_lip hz₂ hM₂ hτ₁ hτ₂)
      _ ≤ D' + M * Tb := by gcongr
  have hRR : ‖w₁ τ₁ - w₂ τ₂‖
      ≤ (1 + (1 + Er) * (aU * W) * S.LV) * (D' + M * Tb) + (1 + Er) * S.MV * Sb := by
    rw [hr₁, hr₂]
    have := S.reset_diff hEr (hz₁ τ₁ hτ₁).2 (hz₂ τ₂ hτ₂).2
    have hE : 0 ≤ 1 + Er := by linarith
    calc ‖S.reset Er (z₁ τ₁) - S.reset Er (z₂ τ₂)‖
        ≤ (1 + (1 + Er) * |S.g₁ (z₂ τ₂)| * S.LV) * ‖z₁ τ₁ - z₂ τ₂‖
          + (1 + Er) * S.MV * |S.g₁ (z₁ τ₁) - S.g₁ (z₂ τ₂)| := this
      _ ≤ (1 + (1 + Er) * (aU * W) * S.LV) * (D' + M * Tb) + (1 + Er) * S.MV * Sb := by
          have haW : 0 ≤ aU * W := (abs_nonneg _).trans hS₂
          have h1 : 1 + (1 + Er) * |S.g₁ (z₂ τ₂)| * S.LV ≤ 1 + (1 + Er) * (aU * W) * S.LV :=
            add_le_add le_rfl (mul_le_mul_of_nonneg_right
              (mul_le_mul_of_nonneg_left hS₂ hE) S.hLV)
          have h2 : 0 ≤ 1 + (1 + Er) * (aU * W) * S.LV := by
            have := mul_nonneg (mul_nonneg hE haW) S.hLV
            linarith
          exact add_le_add (mul_le_mul h1 hzz (norm_nonneg _) h2)
            (mul_le_mul_of_nonneg_left hSb (mul_nonneg hE S.hMV))
  -- both runs at the later impact time
  set τb := max τ₁ τ₂
  have hτb₁ : τ₁ ≤ τb := le_max_left _ _
  have hτb₂ : τ₂ ≤ τb := le_max_right _ _
  have hτbt : τb ≤ t := max_le ht₁ ht₂
  have hwb : ‖w₁ τb - w₂ τb‖ ≤ M * Tb
      + ((1 + (1 + Er) * (aU * W) * S.LV) * (D' + M * Tb) + (1 + Er) * S.MV * Sb) := by
    rcases le_total τ₁ τ₂ with h | h
    · have hτ : τb = τ₂ := max_eq_right h
      rw [hτ]
      have hl := S.traj_lip hw₁ hMw₁ (t := τ₂) (t' := τ₁) ⟨h, hτbt.trans' hτb₂ |>.trans htb⟩
        ⟨le_rfl, ht₁.trans htb⟩
      calc ‖w₁ τ₂ - w₂ τ₂‖ ≤ ‖w₁ τ₂ - w₁ τ₁‖ + ‖w₁ τ₁ - w₂ τ₂‖ :=
            norm_sub_le_norm_sub_add_norm_sub _ _ _
        _ ≤ M * |τ₂ - τ₁| + ‖w₁ τ₁ - w₂ τ₂‖ := add_le_add hl le_rfl
        _ ≤ M * Tb + ‖w₁ τ₁ - w₂ τ₂‖ := by rw [abs_sub_comm]; gcongr
        _ ≤ _ := add_le_add le_rfl hRR
    · have hτ : τb = τ₁ := max_eq_left h
      rw [hτ]
      have hl := S.traj_lip hw₂ hMw₂ (t := τ₂) (t' := τ₁) ⟨le_rfl, ht₂.trans htb⟩
        ⟨h, ht₁.trans htb⟩
      calc ‖w₁ τ₁ - w₂ τ₁‖ ≤ ‖w₁ τ₁ - w₂ τ₂‖ + ‖w₂ τ₂ - w₂ τ₁‖ :=
            norm_sub_le_norm_sub_add_norm_sub _ _ _
        _ ≤ ‖w₁ τ₁ - w₂ τ₂‖ + M * |τ₂ - τ₁| := add_le_add le_rfl hl
        _ ≤ ‖w₁ τ₁ - w₂ τ₂‖ + M * Tb := by rw [abs_sub_comm]; gcongr
        _ ≤ _ := by linarith
  -- Gronwall after the impacts
  have hg := S.drift (Setting.IsTraj.mono S hw₁ hτb₁) (Setting.IsTraj.mono S hw₂ hτb₂) le_rfl t
    ⟨hτbt, htb⟩
  have hexp : exp (S.K * (t - τb)) ≤ exp (S.K * (b - a)) := by
    gcongr
    linarith [hτ₁.1, hτb₁]
  calc ‖w₁ t - w₂ t‖ ≤ ‖w₁ τb - w₂ τb‖ * exp (S.K * (t - τb)) := hg
    _ ≤ (M * Tb + ((1 + (1 + Er) * (aU * W) * S.LV) * (D' + M * Tb) + (1 + Er) * S.MV * Sb))
          * exp (S.K * (b - a)) := by
        apply mul_le_mul hwb hexp (Real.exp_pos _).le
        exact (norm_nonneg _).trans hwb
    _ = S.stepB Er M aL aU W δ a b (S.g (z₁ s₁)) (S.g (z₂ s₂)) := by
        simp only [stepB, ← hD']
        ring

/-- **Curved-wall event bound, one run impacts.** Run 1 is a free trajectory that grazes
and impacts at `τ₁ = s₁ - u₁`, with apex height `H₁ = g(z₁(s₁))`. Run 2 is a free
trajectory on `[a, b]`. The statement does not assume an apex, a curvature bound or a
no-impact condition for run 2: `H₂` is only an arbitrary parameter with `H₂ ≤ 0`, so
`√H₂ = 0` in the displayed bound and `|√H₁ - √H₂|` is just `√H₁`. The post-impact run
`w₁` is a free trajectory on `[τ₁, b]` starting at the Newton reset of run 1 at `τ₁`, not
merely a curve staying in `U`. With `δ ≥ 0` bounding the initial distance
`‖z₁(a) - z₂(a)‖`, `E ≥ 0` and `a_L > 0`, at any time `t` with `τ₁ ≤ t ≤ b`:
`‖w₁ t - z₂ t‖ ≤ e^{K(b-a)} (δ' + (1+E) M_V a_U √(2/a_L) |√H₁ - √H₂|)`,
where `δ' = δ e^{K(b-a)}` is the drift bound over the window. -/
theorem event_bound_one {Er aL aU W δ a b : ℝ} (hEr : 0 ≤ Er) (haL : 0 < aL) (hδ : 0 ≤ δ)
    {z₁ z₂ w₁ : ℝ → E} (hz₁ : S.IsTraj z₁ a b) (hz₂ : S.IsTraj z₂ a b)
    (hL₁ : ∀ t ∈ Icc a b, aL ≤ -S.g₂ (z₁ t)) (hU₁ : ∀ t ∈ Icc a b, -S.g₂ (z₁ t) ≤ aU)
    (h0 : ‖z₁ a - z₂ a‖ ≤ δ) {s₁ u₁ : ℝ} (hs₁ : s₁ ∈ Icc a b) (ha₁ : S.g₁ (z₁ s₁) = 0)
    (hW₁ : a ≤ s₁ - W) (hu₁ : u₁ ∈ Icc 0 W) (hc₁ : S.g (z₁ (s₁ - u₁)) = 0)
    {H₂ : ℝ} (hH₂ : H₂ ≤ 0)
    (hw₁ : S.IsTraj w₁ (s₁ - u₁) b) (hr₁ : w₁ (s₁ - u₁) = S.reset Er (z₁ (s₁ - u₁)))
    {t : ℝ} (ht₁ : s₁ - u₁ ≤ t) (htb : t ≤ b) :
    ‖w₁ t - z₂ t‖ ≤ exp (S.K * (b - a)) * (S.driftB δ a b
      + (1 + Er) * S.MV * (aU * √(2 / aL)) * |√(S.g (z₁ s₁)) - √H₂|) := by
  set γ₁ := S.gapOf hz₁ hL₁ hU₁
  set τ₁ := s₁ - u₁
  have hτ₁ : τ₁ ∈ Icc a b := Gap.mem_of_window hs₁ hW₁ hu₁
  have hK : (0 : ℝ) ≤ S.K := S.K.2
  have hE : 0 ≤ 1 + Er := by linarith
  set r₁ := γ₁.toApex hs₁ hW₁ ha₁
  have hH₁ : r₁.h u₁ = S.g (z₁ s₁) := by
    show S.g (z₁ s₁) - S.g (z₁ (s₁ - u₁)) = _
    rw [hc₁, sub_zero]
  have haU : 0 ≤ aU := haL.le.trans ((γ₁.AL τ₁ hτ₁).trans (γ₁.AU τ₁ hτ₁))
  -- impact speed of run 1: `S₁ ≤ a_U u₁ ≤ a_U √(2 H₁ / a_L)`
  have hS₁ : |S.g₁ (z₁ τ₁)| ≤ aU * √(2 / aL) * √(S.g (z₁ s₁)) := by
    have hge := r₁.β_ge hu₁
    have hle := r₁.β_le hu₁
    have e : r₁.β u₁ = S.g₁ (z₁ τ₁) := rfl
    rw [e] at hge hle
    rw [abs_of_nonneg (le_trans (by nlinarith [hu₁.1]) hge)]
    have hu := r₁.le_sqrt_two_h haL hu₁
    rw [hH₁] at hu
    have hsplit : √(2 * S.g (z₁ s₁) / aL) = √(2 / aL) * √(S.g (z₁ s₁)) := by
      rw [show 2 * S.g (z₁ s₁) / aL = 2 / aL * S.g (z₁ s₁) by ring,
        Real.sqrt_mul (by positivity)]
    calc S.g₁ (z₁ τ₁) ≤ aU * u₁ := hle
      _ ≤ aU * √(2 * S.g (z₁ s₁) / aL) := mul_le_mul_of_nonneg_left hu haU
      _ = aU * √(2 / aL) * √(S.g (z₁ s₁)) := by rw [hsplit]; ring
  have hsq0 : √H₂ = 0 := Real.sqrt_eq_zero'.2 hH₂
  -- distance right after the impact
  have hD : ‖z₁ τ₁ - z₂ τ₁‖ ≤ S.driftB δ a b := by
    refine (S.drift hz₁ hz₂ h0 τ₁ hτ₁).trans ?_
    unfold driftB
    gcongr
    exact hτ₁.2
  have hjump : ‖w₁ τ₁ - z₂ τ₁‖ ≤ S.driftB δ a b
      + (1 + Er) * S.MV * (aU * √(2 / aL)) * |√(S.g (z₁ s₁)) - √H₂| := by
    rw [hr₁, reset, hsq0, sub_zero, abs_of_nonneg (Real.sqrt_nonneg _)]
    have hsplit : z₁ τ₁ - ((1 + Er) * S.g₁ (z₁ τ₁)) • S.V (z₁ τ₁) - z₂ τ₁
        = (z₁ τ₁ - z₂ τ₁) - ((1 + Er) * S.g₁ (z₁ τ₁)) • S.V (z₁ τ₁) := by abel
    rw [hsplit]
    refine (norm_sub_le _ _).trans (add_le_add hD ?_)
    rw [norm_smul, Real.norm_eq_abs, abs_mul, abs_of_nonneg hE]
    have hV := S.bddV _ (hz₁ τ₁ hτ₁).2
    calc (1 + Er) * |S.g₁ (z₁ τ₁)| * ‖S.V (z₁ τ₁)‖
        ≤ (1 + Er) * (aU * √(2 / aL) * √(S.g (z₁ s₁))) * S.MV := by
          gcongr
      _ = (1 + Er) * S.MV * (aU * √(2 / aL)) * √(S.g (z₁ s₁)) := by ring
  -- Gronwall after the impact: run 2 is free on `[τ₁, b]`
  have hg := S.drift (Setting.IsTraj.mono S hw₁ le_rfl) (Setting.IsTraj.mono S hz₂ hτ₁.1) le_rfl t
    ⟨ht₁, htb⟩
  have hexp : exp (S.K * (t - τ₁)) ≤ exp (S.K * (b - a)) := by
    gcongr
    linarith [hτ₁.1]
  calc ‖w₁ t - z₂ t‖ ≤ ‖w₁ τ₁ - z₂ τ₁‖ * exp (S.K * (t - τ₁)) := hg
    _ ≤ (S.driftB δ a b + (1 + Er) * S.MV * (aU * √(2 / aL)) * |√(S.g (z₁ s₁)) - √H₂|)
          * exp (S.K * (b - a)) :=
        mul_le_mul hjump hexp (Real.exp_pos _).le ((norm_nonneg _).trans hjump)
    _ = _ := by ring

end Setting

end ContactDrift.Curved
