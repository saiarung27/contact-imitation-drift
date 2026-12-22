import Mathlib

/-!
# Corners: the worst case is `O(1)` (Proposition 4, worst case)

An explicit corner with sequential Newton impacts, checked trajectory by trajectory.

Plane `ℝ²`. Wall A is `x ≤ 0` (normal `n_A = (1, 0)`), wall B is `x + y ≤ 0` (normal
`n_B = (1, 1)`). The admissible region is the `135°` wedge between them, with the corner at the
origin. Impacts are plastic (`E = 0`): `v⁺ = v - (n·v / n·n) n`. There is no force, so the
velocity is constant between impacts.

Two runs start with the same velocity `(1, 1)` and positions `2η` apart:

* run A starts at `(-1, -1 - η)`: it hits wall A at time `1`, slides along A into the corner,
  hits wall B there at time `1 + η` and leaves along B with velocity `(-1/2, 1/2)`;
* run B starts at `(-1, -1 + η)`: it hits wall B first at time `1 - η/2`, where `(1, 1)` is normal
  to B, so the plastic impact stops it: velocity `(0, 0)`.

For every `η ∈ (0, 1)`, at every time `t > 1 + η` the velocities differ by
`(-1/2, 1/2)`, whatever `η` is (`corner_O1`). The statement is for those later times,
after run A has taken its second impact at `t = 1 + η`. Each run is checked as a solution: it is continuous, stays in the wedge, moves
with the stated constant velocity between impacts, and at each contact the velocity before
points into the wall and the velocity after is the Newton update. After the last impact neither
velocity points into either wall, so no further impact occurs.
-/

namespace ContactDrift.Corner

/-- Wall A: `x ≤ 0`. -/
def φA (p : ℝ × ℝ) : ℝ := p.1

/-- Wall B: `x + y ≤ 0`. -/
def φB (p : ℝ × ℝ) : ℝ := p.1 + p.2

/-- Dot product in `ℝ²`. -/
def dot (u v : ℝ × ℝ) : ℝ := u.1 * v.1 + u.2 * v.2

def nA : ℝ × ℝ := (1, 0)
def nB : ℝ × ℝ := (1, 1)

/-- Newton impact with restitution `E` on a wall with normal `n`. -/
noncomputable def newton2 (E : ℝ) (n v : ℝ × ℝ) : ℝ × ℝ := v - ((1 + E) * dot n v / dot n n) • n

open Classical in
/-- Run A: hits wall A at `t = 1`, then wall B at the corner at `t = 1 + η`. -/
noncomputable def runA (η t : ℝ) : ℝ × ℝ :=
  if t ≤ 1 then (-1 + t, -1 - η + t)
  else if t ≤ 1 + η then (0, -η + (t - 1))
  else (-(t - 1 - η) / 2, (t - 1 - η) / 2)

open Classical in
/-- Run B: hits wall B at `t = 1 - η/2` and stops. -/
noncomputable def runB (η t : ℝ) : ℝ × ℝ :=
  if t ≤ 1 - η / 2 then (-1 + t, -1 + η + t) else (-η / 2, η / 2)

lemma hasDerivAt_affine (a b c d t : ℝ) :
    HasDerivAt (fun s : ℝ => (a + c * s, b + d * s)) (c, d) t := by
  have h1 : HasDerivAt (fun s : ℝ => a + c * s) c t := by
    simpa using ((hasDerivAt_id t).const_mul c).const_add a
  have h2 : HasDerivAt (fun s : ℝ => b + d * s) d t := by
    simpa using ((hasDerivAt_id t).const_mul d).const_add b
  exact h1.prodMk h2

section RunA

variable {η : ℝ}

theorem runA_zero : runA η 0 = (-1, -1 - η) := by
  simp [runA]

/-- Run A stays in the wedge. -/
theorem runA_admissible (hη : 0 < η) (t : ℝ) :
    φA (runA η t) ≤ 0 ∧ φB (runA η t) ≤ 0 := by
  unfold runA φA φB
  split_ifs with h1 h2
  · dsimp only
    constructor <;> linarith
  · dsimp only
    constructor <;> linarith
  · push Not at h1 h2
    dsimp only
    constructor <;> linarith

theorem continuous_runA (hη : 0 ≤ η) : Continuous (runA η) := by
  unfold runA
  refine Continuous.if_le (by fun_prop) (Continuous.if_le (by fun_prop) (by fun_prop)
    continuous_id continuous_const ?_) continuous_id continuous_const ?_
  · intro t ht
    rw [ht, Prod.mk.injEq]
    constructor <;> ring
  · intro t ht
    rw [ht, ite_eq_left (by linarith), Prod.mk.injEq]
    constructor <;> ring

/-- Before the first impact: velocity `(1, 1)`. -/
theorem runA_deriv₁ {t : ℝ} (ht : t < 1) : HasDerivAt (runA η) (1, 1) t := by
  have h := hasDerivAt_affine (-1) (-1 - η) 1 1 t
  refine h.congr_of_eventuallyEq ?_
  filter_upwards [Iio_mem_nhds ht] with s hs
  have hs' : s ≤ 1 := le_of_lt (Set.mem_Iio.1 hs)
  show runA η s = (-1 + 1 * s, -1 - η + 1 * s)
  rw [runA, ite_eq_left hs', Prod.mk.injEq]
  constructor <;> ring

/-- Sliding along wall A: velocity `(0, 1)`. -/
theorem runA_deriv₂ {t : ℝ} (ht1 : 1 < t) (ht2 : t < 1 + η) : HasDerivAt (runA η) (0, 1) t := by
  have h := hasDerivAt_affine 0 (-η - 1) 0 1 t
  refine h.congr_of_eventuallyEq ?_
  filter_upwards [Ioo_mem_nhds ht1 ht2] with s hs
  show runA η s = (0 + 0 * s, -η - 1 + 1 * s)
  rw [runA, ite_eq_right (not_le.2 hs.1), ite_eq_left (le_of_lt hs.2), Prod.mk.injEq]
  constructor <;> ring

/-- Leaving the corner along wall B: velocity `(-1/2, 1/2)`. -/
theorem runA_deriv₃ {t : ℝ} (ht : 1 + η < t) (hη : 0 < η) :
    HasDerivAt (runA η) (-1 / 2, 1 / 2) t := by
  have h := hasDerivAt_affine ((1 + η) / 2) (-(1 + η) / 2) (-1 / 2) (1 / 2) t
  refine h.congr_of_eventuallyEq ?_
  filter_upwards [Ioi_mem_nhds ht] with s hs
  have hs0 : 1 + η < s := Set.mem_Ioi.1 hs
  have hs1 : ¬ s ≤ 1 := by linarith
  have hs2 : ¬ s ≤ 1 + η := by linarith
  show runA η s = ((1 + η) / 2 + -1 / 2 * s, -(1 + η) / 2 + 1 / 2 * s)
  rw [runA, ite_eq_right hs1, ite_eq_right hs2, Prod.mk.injEq]
  constructor <;> ring

/-- First impact: at `t = 1` run A is on wall A (not on B), moving into A; Newton (`E = 0`) gives
`(0, 1)`. -/
theorem runA_impact₁ (hη : 0 < η) :
    φA (runA η 1) = 0 ∧ φB (runA η 1) < 0 ∧ 0 < dot nA (1, 1) ∧ newton2 0 nA (1, 1) = (0, 1) := by
  refine ⟨by simp [runA, φA], by simp [runA, φB]; linarith, by norm_num [dot, nA], ?_⟩
  ext <;> norm_num [newton2, dot, nA]

/-- While sliding, run A does not move into wall A (no impact on A). -/
theorem runA_slide_no_impact : dot nA (0, 1) = 0 := by norm_num [dot, nA]

/-- Second impact: at `t = 1 + η` run A reaches wall B (at the corner), moving into B; Newton
gives `(-1/2, 1/2)`. -/
theorem runA_impact₂ (hη : 0 < η) :
    φB (runA η (1 + η)) = 0 ∧ 0 < dot nB (0, 1) ∧ newton2 0 nB (0, 1) = (-1 / 2, 1 / 2) := by
  refine ⟨?_, by norm_num [dot, nB], ?_⟩
  · simp only [runA, φB, ite_eq_right (by linarith : ¬ (1 + η ≤ 1)), ite_eq_left le_rfl]
    ring
  · ext <;> norm_num [newton2, dot, nB]

/-- After the corner, run A moves into neither wall: no further impact. -/
theorem runA_leaves : dot nA (-1 / 2, 1 / 2) ≤ 0 ∧ dot nB (-1 / 2, 1 / 2) ≤ 0 := by
  norm_num [dot, nA, nB]

end RunA

section RunB

variable {η : ℝ}

theorem runB_zero (hη : η < 2) : runB η 0 = (-1, -1 + η) := by
  simp only [runB, ite_eq_left (by linarith : (0 : ℝ) ≤ 1 - η / 2)]
  ext <;> simp

/-- Run B stays in the wedge. -/
theorem runB_admissible (hη0 : 0 < η) (t : ℝ) :
    φA (runB η t) ≤ 0 ∧ φB (runB η t) ≤ 0 := by
  unfold runB φA φB
  split_ifs with h
  · dsimp only
    constructor <;> linarith
  · dsimp only
    constructor <;> linarith

theorem continuous_runB : Continuous (runB η) := by
  unfold runB
  refine Continuous.if_le (by fun_prop) continuous_const continuous_id continuous_const ?_
  intro t ht
  rw [ht, Prod.mk.injEq]
  constructor <;> ring

/-- Before the impact: velocity `(1, 1)`. -/
theorem runB_deriv₁ {t : ℝ} (ht : t < 1 - η / 2) : HasDerivAt (runB η) (1, 1) t := by
  have h := hasDerivAt_affine (-1) (-1 + η) 1 1 t
  refine h.congr_of_eventuallyEq ?_
  filter_upwards [Iio_mem_nhds ht] with s hs
  have hs' : s ≤ 1 - η / 2 := le_of_lt (Set.mem_Iio.1 hs)
  show runB η s = (-1 + 1 * s, -1 + η + 1 * s)
  rw [runB, ite_eq_left hs', Prod.mk.injEq]
  constructor <;> ring

/-- After the impact: at rest. -/
theorem runB_deriv₂ {t : ℝ} (ht : 1 - η / 2 < t) : HasDerivAt (runB η) (0, 0) t := by
  have h := hasDerivAt_affine (-η / 2) (η / 2) 0 0 t
  refine h.congr_of_eventuallyEq ?_
  filter_upwards [Ioi_mem_nhds ht] with s hs
  have hs' : ¬ s ≤ 1 - η / 2 := not_le.2 (Set.mem_Ioi.1 hs)
  show runB η s = (-η / 2 + 0 * s, η / 2 + 0 * s)
  rw [runB, ite_eq_right hs', Prod.mk.injEq]
  constructor <;> ring

/-- The impact: at `t = 1 - η/2` run B is on wall B (not on A), moving into B; Newton (`E = 0`)
stops it. -/
theorem runB_impact (hη0 : 0 < η) :
    φB (runB η (1 - η / 2)) = 0 ∧ φA (runB η (1 - η / 2)) < 0 ∧ 0 < dot nB (1, 1)
      ∧ newton2 0 nB (1, 1) = (0, 0) := by
  refine ⟨?_, ?_, by norm_num [dot, nB], ?_⟩
  · simp only [runB, φB, ite_eq_left le_rfl]; ring
  · simp only [runB, φA, ite_eq_left le_rfl]; linarith
  · ext <;> norm_num [newton2, dot, nB]

/-- After the impact run B moves into neither wall. -/
theorem runB_leaves : dot nA (0, 0) ≤ 0 ∧ dot nB (0, 0) ≤ 0 := by
  norm_num [dot, nA, nB]

end RunB

/-- **Proposition 4, worst case: `O(1)`.** For every `η ∈ (0, 1)` the two runs start `2η`
apart with the same velocity, take the two walls in opposite orders, and at every time
`t > 1 + η` their velocities differ by `(-1/2, 1/2)`, which does not shrink with `η`. -/
theorem corner_O1 {η : ℝ} (hη0 : 0 < η) (hη1 : η < 1) :
    runA η 0 - runB η 0 = (0, -2 * η) ∧
    ∀ t, 1 + η < t → ∃ vA vB : ℝ × ℝ, HasDerivAt (runA η) vA t ∧ HasDerivAt (runB η) vB t
      ∧ vA - vB = (-1 / 2, 1 / 2) := by
  refine ⟨?_, fun t ht => ⟨_, _, runA_deriv₃ ht hη0, runB_deriv₂ (by linarith), ?_⟩⟩
  · rw [runA_zero, runB_zero (by linarith)]
    ext <;> simp; ring
  · ext <;> norm_num

end ContactDrift.Corner
