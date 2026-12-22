import ContactDrift.CurvedStep

/-!
# A curved instance: a round obstacle

The hypotheses of `Curved.Setting` are satisfiable by a genuinely curved wall. Here the state is
`(q, v) ∈ W × W` for any real inner product space `W`, the free motion is straight-line
(`q' = v`, `v' = 0`), and the obstacle is the ball of radius `R` at the origin; the admissible side
is outside, `g(q, v) = R² - ‖q‖² ≤ 0`. Then

* `g₁ = -2 ⟪q, v⟫`, `g₂ = -2 ‖v‖²`, so the gap curvature `-g₂ = 2 ‖v‖²` is positive whenever the
  point moves: a straight line grazing a ball is a non-degenerate graze;
* the Newton impact direction is `V(q, v) = (0, -q / (2 ‖q‖²))`, the normal direction in velocity
  space scaled so that `g₁(z - c V z) = g₁(z) - c`.

`setting` builds the structural `Setting` on the region `R/2 ≤ ‖q‖ ≤ Qm`, `‖v‖ ≤ Vm`, with
explicit Lipschitz constants, and `setting_g_lip` gives the Lipschitz gap there. The parameters
need care: the formal construction assumes `0 < R`, `0 ≤ Qm` and `0 ≤ Vm`, but the region is empty
unless `R/2 ≤ Qm`, and a nonempty region still does not give a physical bouncing instance or the
event-bound hypotheses. Applying `Setting.event_bound` or `Setting.event_bound_one` still needs
runs staying in that region and obeying the free dynamics, the apex, curvature and impact-window
hypotheses of the theorem being used, post-impact free trajectories from the resets, and, for the
both-impact form, its speed bound. A positive lower speed bound along the relevant runs is still
needed, since the curvature `-g₂ = 2 ‖v‖²` must stay at least `a_L > 0` there.
-/

namespace ContactDrift.Curved.Obstacle

open Real InnerProductSpace Set

variable {W : Type*} [NormedAddCommGroup W] [InnerProductSpace ℝ W]

/-- Gap to the ball of radius `R`: `R² - ‖q‖²`. -/
def gObs (R : ℝ) (z : W × W) : ℝ := R ^ 2 - ‖z.1‖ ^ 2

/-- Gap rate: `-2 ⟪q, v⟫`. -/
def g₁Obs (z : W × W) : ℝ := -2 * ⟪z.1, z.2⟫_ℝ

/-- Gap curvature term: `-2 ‖v‖²`. -/
def g₂Obs (z : W × W) : ℝ := -2 * ‖z.2‖ ^ 2

/-- Straight-line motion. -/
def FObs (z : W × W) : W × W := (z.2, 0)

/-- Newton impact direction: `(0, -q / (2 ‖q‖²))`. -/
noncomputable def VObs (z : W × W) : W × W := (0, (-(1 / 2) : ℝ) • ((‖z.1‖ ^ 2)⁻¹ • z.1))

/-- The region `R/2 ≤ ‖q‖ ≤ Q`, `‖v‖ ≤ V_m`. -/
def UObs (R Qm Vm : ℝ) : Set (W × W) := {z | R / 2 ≤ ‖z.1‖ ∧ ‖z.1‖ ≤ Qm ∧ ‖z.2‖ ≤ Vm}

noncomputable def DgObs (z : W × W) : W × W →L[ℝ] ℝ :=
  -(2 • ((innerSL ℝ) z.1).comp (ContinuousLinearMap.fst ℝ W W))

noncomputable def Dg₁Obs (z : W × W) : W × W →L[ℝ] ℝ :=
  (-2 : ℝ) • (fderivInnerCLM ℝ (z.1, z.2)).comp
    ((ContinuousLinearMap.fst ℝ W W).prod (ContinuousLinearMap.snd ℝ W W))

theorem hasFDerivAt_gObs (R : ℝ) (z : W × W) : HasFDerivAt (gObs R) (DgObs z) z := by
  have := (hasFDerivAt_fst (𝕜 := ℝ) (p := z)).norm_sq.const_sub (R ^ 2)
  exact this

theorem hasFDerivAt_g₁Obs (z : W × W) : HasFDerivAt g₁Obs (Dg₁Obs z) z := by
  have := ((hasFDerivAt_fst (𝕜 := ℝ) (p := z)).inner ℝ (hasFDerivAt_snd (p := z))).const_mul (-2)
  exact this

theorem DgObs_F (z : W × W) : DgObs z (FObs z) = g₁Obs z := by
  simp [DgObs, FObs, g₁Obs]

theorem Dg₁Obs_F (z : W × W) : Dg₁Obs z (FObs z) = g₂Obs z := by
  simp [Dg₁Obs, FObs, g₂Obs, fderivInnerCLM_apply, real_inner_self_eq_norm_sq]

omit [InnerProductSpace ℝ W] in
/-- The gap curvature is `2 ‖v‖²`. -/
theorem curvature (z : W × W) : -g₂Obs z = 2 * ‖z.2‖ ^ 2 := by
  simp [g₂Obs]

/-- `‖x / ‖x‖² - y / ‖y‖²‖ = ‖x - y‖ / (‖x‖ ‖y‖)` (inversion in the unit sphere). -/
theorem norm_inversion_sub {x y : W} (hx : x ≠ 0) (hy : y ≠ 0) :
    ‖(‖x‖ ^ 2)⁻¹ • x - (‖y‖ ^ 2)⁻¹ • y‖ = ‖x - y‖ / (‖x‖ * ‖y‖) := by
  have hx' : 0 < ‖x‖ := norm_pos_iff.2 hx
  have hy' : 0 < ‖y‖ := norm_pos_iff.2 hy
  rw [← Real.sqrt_sq (norm_nonneg _), ← Real.sqrt_sq (by positivity : 0 ≤ ‖x - y‖ / (‖x‖ * ‖y‖))]
  congr 1
  rw [norm_sub_sq_real, div_pow, norm_sub_sq_real, norm_smul, norm_smul, real_inner_smul_left,
    real_inner_smul_right, Real.norm_eq_abs, Real.norm_eq_abs,
    abs_of_pos (by positivity : 0 < (‖x‖ ^ 2)⁻¹), abs_of_pos (by positivity : 0 < (‖y‖ ^ 2)⁻¹)]
  field_simp
  ring

/-- The round obstacle as a `Setting`, on `R/2 ≤ ‖q‖ ≤ Q`, `‖v‖ ≤ V_m`. -/
noncomputable def setting (R Qm Vm : ℝ) (hR : 0 < R) (hQm : 0 ≤ Qm) (hVm : 0 ≤ Vm) :
    Setting (W × W) where
  U := UObs R Qm Vm
  F := FObs
  K := 1
  hF := LipschitzOnWith.of_dist_le_mul fun z _ z' _ => by
    rw [NNReal.coe_one, one_mul, dist_eq_norm, dist_eq_norm]
    have h : FObs z - FObs z' = ((z - z').2, (0 : W)) := by
      simp [FObs]
    rw [h, Prod.norm_def, norm_zero, max_eq_left (norm_nonneg _)]
    exact norm_snd_le (z - z')
  g := gObs R
  g₁ := g₁Obs
  g₂ := g₂Obs
  Dg := DgObs
  Dg₁ := Dg₁Obs
  hg := fun z _ => hasFDerivAt_gObs R z
  hg₁ := fun z _ => hasFDerivAt_g₁Obs z
  hgF := fun z _ => DgObs_F z
  hg₁F := fun z _ => Dg₁Obs_F z
  L₁ := 2 * (Vm + Qm)
  L₂ := 4 * Vm
  hL₁ := by positivity
  hL₂ := by positivity
  lip₁ := fun z hz z' hz' => by
    have hq := norm_fst_le (z - z')
    have hv := norm_snd_le (z - z')
    simp only [Prod.fst_sub, Prod.snd_sub] at hq hv
    have hsplit : ⟪z.1, z.2⟫_ℝ - ⟪z'.1, z'.2⟫_ℝ = ⟪z.1 - z'.1, z.2⟫_ℝ + ⟪z'.1, z.2 - z'.2⟫_ℝ := by
      rw [inner_sub_left, inner_sub_right]
      ring
    have h1 : |⟪z.1 - z'.1, z.2⟫_ℝ| ≤ ‖z - z'‖ * Vm :=
      (abs_real_inner_le_norm _ _).trans (mul_le_mul hq hz.2.2 (norm_nonneg _) (norm_nonneg _))
    have h2 : |⟪z'.1, z.2 - z'.2⟫_ℝ| ≤ Qm * ‖z - z'‖ :=
      (abs_real_inner_le_norm _ _).trans (mul_le_mul hz'.2.1 hv (norm_nonneg _) hQm)
    calc |g₁Obs z - g₁Obs z'| = 2 * |⟪z.1, z.2⟫_ℝ - ⟪z'.1, z'.2⟫_ℝ| := by
          simp only [g₁Obs]
          rw [show -2 * ⟪z.1, z.2⟫_ℝ - -2 * ⟪z'.1, z'.2⟫_ℝ
              = -2 * (⟪z.1, z.2⟫_ℝ - ⟪z'.1, z'.2⟫_ℝ) by ring, abs_mul]
          norm_num
      _ ≤ 2 * (‖z - z'‖ * Vm + Qm * ‖z - z'‖) := by
          rw [hsplit]
          gcongr
          exact (abs_add _ _).trans (add_le_add h1 h2)
      _ = 2 * (Vm + Qm) * ‖z - z'‖ := by ring
  lip₂ := fun z hz z' hz' => by
    have hv := norm_snd_le (z - z')
    simp only [Prod.snd_sub] at hv
    have hd : |‖z.2‖ - ‖z'.2‖| ≤ ‖z - z'‖ := (abs_norm_sub_norm_le _ _).trans hv
    calc |g₂Obs z - g₂Obs z'| = 2 * (|‖z.2‖ - ‖z'.2‖| * (‖z.2‖ + ‖z'.2‖)) := by
          simp only [g₂Obs]
          rw [show -2 * ‖z.2‖ ^ 2 - -2 * ‖z'.2‖ ^ 2
              = -2 * ((‖z.2‖ - ‖z'.2‖) * (‖z.2‖ + ‖z'.2‖)) by ring, abs_mul, abs_mul,
            abs_of_nonneg (by positivity : 0 ≤ ‖z.2‖ + ‖z'.2‖)]
          norm_num
      _ ≤ 2 * (‖z - z'‖ * (Vm + Vm)) := by
          gcongr
          · exact hz.2.2
          · exact hz'.2.2
      _ = 4 * Vm * ‖z - z'‖ := by ring
  V := VObs
  LV := 2 / R ^ 2
  MV := 1 / R
  hLV := by positivity
  hMV := by positivity
  lipV := fun z hz z' hz' => by
    have hq := norm_fst_le (z - z')
    simp only [Prod.fst_sub] at hq
    have hz0 : 0 < ‖z.1‖ := lt_of_lt_of_le (by positivity) hz.1
    have hz'0 : 0 < ‖z'.1‖ := lt_of_lt_of_le (by positivity) hz'.1
    have hinv := norm_inversion_sub (norm_pos_iff.1 hz0) (norm_pos_iff.1 hz'0)
    have h : VObs z - VObs z' = ((0 : W), (-(1 / 2) : ℝ) •
        ((‖z.1‖ ^ 2)⁻¹ • z.1 - (‖z'.1‖ ^ 2)⁻¹ • z'.1)) := by
      simp [VObs, smul_sub]
    rw [h, Prod.norm_def, norm_zero, max_eq_right (norm_nonneg _), norm_smul, hinv,
      Real.norm_eq_abs, abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2)]
    have hprod : R / 2 * (R / 2) ≤ ‖z.1‖ * ‖z'.1‖ :=
      mul_le_mul hz.1 hz'.1 (by positivity) hz0.le
    calc 1 / 2 * (‖z.1 - z'.1‖ / (‖z.1‖ * ‖z'.1‖))
        ≤ 1 / 2 * (‖z - z'‖ / (R / 2 * (R / 2))) := by
          gcongr
      _ = 2 / R ^ 2 * ‖z - z'‖ := by
          field_simp
          ring
  bddV := fun z hz => by
    have hz0 : 0 < ‖z.1‖ := lt_of_lt_of_le (by positivity) hz.1
    simp only [VObs, Prod.norm_def, norm_zero]
    rw [max_eq_right (norm_nonneg _), norm_smul, norm_smul, Real.norm_eq_abs, Real.norm_eq_abs,
      abs_neg, abs_of_pos (by norm_num : (0 : ℝ) < 1 / 2), abs_of_pos (by positivity)]
    rw [show 1 / 2 * ((‖z.1‖ ^ 2)⁻¹ * ‖z.1‖) = 1 / (2 * ‖z.1‖) by field_simp; ring]
    rw [div_le_div_iff₀ (by positivity) hR]
    linarith [hz.1]
  gV := fun z _ c => by
    simp [gObs, VObs]
  g₁V := fun z hz c => by
    have hz0 : 0 < ‖z.1‖ := lt_of_lt_of_le (by positivity) hz.1
    simp only [g₁Obs, VObs, Prod.fst_sub, Prod.snd_sub, Prod.smul_fst, Prod.smul_snd, smul_zero,
      sub_zero, inner_sub_right, real_inner_smul_right, real_inner_self_eq_norm_sq]
    field_simp
    ring

/-- The gap `R² - ‖q‖²` is `2 Q`-Lipschitz on the region: the extra hypothesis of
`Setting.event_bound_B` and `Setting.event_bound_one_B` holds for the round obstacle. -/
theorem setting_g_lip (R Qm Vm : ℝ) (hR : 0 < R) (hQm : 0 ≤ Qm) (hVm : 0 ≤ Vm) :
    ∀ x ∈ (setting (W := W) R Qm Vm hR hQm hVm).U, ∀ x' ∈ (setting (W := W) R Qm Vm hR hQm hVm).U,
      |(setting (W := W) R Qm Vm hR hQm hVm).g x - (setting (W := W) R Qm Vm hR hQm hVm).g x'|
        ≤ 2 * Qm * ‖x - x'‖ := by
  intro x hx x' hx'
  obtain ⟨_, hq, _⟩ := hx
  obtain ⟨_, hq', _⟩ := hx'
  have h1 : |‖x.1‖ - ‖x'.1‖| ≤ ‖x - x'‖ :=
    (abs_norm_sub_norm_le _ _).trans (by simpa using norm_fst_le (x - x'))
  have hsum : ‖x.1‖ + ‖x'.1‖ ≤ 2 * Qm := by linarith
  have hsplit : (setting (W := W) R Qm Vm hR hQm hVm).g x - (setting (W := W) R Qm Vm hR hQm hVm).g x'
      = -((‖x.1‖ - ‖x'.1‖) * (‖x.1‖ + ‖x'.1‖)) := by
    show gObs R x - gObs R x' = _
    unfold gObs
    ring
  rw [hsplit, abs_neg, abs_mul, abs_of_nonneg (by positivity : (0 : ℝ) ≤ ‖x.1‖ + ‖x'.1‖)]
  calc |‖x.1‖ - ‖x'.1‖| * (‖x.1‖ + ‖x'.1‖) ≤ ‖x - x'‖ * (2 * Qm) :=
        mul_le_mul h1 hsum (by positivity) (norm_nonneg _)
    _ = 2 * Qm * ‖x - x'‖ := by ring

end ContactDrift.Curved.Obstacle
