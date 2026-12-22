import ContactDrift.Basic

/-!
# Worst case: Theorem 1, Proposition 1b, conditional square-root iteration, Proposition 3b

The abstract deviation recursion of `proof/PROOF_1D.md`, Section 3:

* (A) off events: `δ (t+1) ≤ ρ δ t + b ε`, with `0 ≤ ρ < 1`;
* (B) at an event step `t` with incoming `D = δ t + ε`:
  `δ (t+1) ≤ ρ̄ D + K G(m t, D)`;
* (S) two event steps `i < t` satisfy `i + τ ≤ t`;
* (I) `δ 0 ≤ b / (1 - ρ) * ε` (the initial deviation need not be zero).

The theorems also carry the positivity hypotheses in their statements
(`0 ≤ ρ < 1`, `0 ≤ b`, `0 ≤ ρ̄`, `0 ≤ K`, `0 ≤ ε`, and strict positivity
where a statement says so, for instance `K > 0` and `0 < ρ < 1` in
Proposition 1b and `c, C, ε > 0` in the conditional iteration bounds).

`A₀ = b / (1 - ρ) + 1`. Event steps are a fixed set `ev : ℕ → Prop`; margins `m t` are arbitrary
(adversarial).

## Correction to the hand statement

An earlier hand draft of Theorem 1 stated `sup δ ≤ J = 2 ρ̄ A₀ ε + K √(2 A₀ ε)`, while its proof
noted that between events `δ ≤ max (J, A₀ ε)`. The current hand proof states the `max` form. The
Lean statement keeps the `max`: before the first
event the deviation can reach `(A₀ - 1) ε`, which exceeds `J` when `ρ̄` and `K` are small. The
order `√ε` is unchanged (`theorem1_sqrt`).
-/

namespace ContactDrift

open Real

/-- `A₀ = b / (1 - ρ) + 1`: the off-contact steady deviation plus one step of error, per unit `ε`. -/
noncomputable def A0 (ρ b : ℝ) : ℝ := b / (1 - ρ) + 1

/-- `J1 = 2 ρ̄ A₀ ε + K √(2 A₀ ε)`, the post-event bound of Theorem 1. The full
bound over all steps is `max (J1, A₀ ε)`, not `J1` alone. -/
noncomputable def J1 (ρ b ρbar K ε : ℝ) : ℝ := 2 * ρbar * A0 ρ b * ε + K * √(2 * A0 ρ b * ε)

lemma A0_mul (ρ b ε : ℝ) : A0 ρ b * ε = b / (1 - ρ) * ε + ε := by
  unfold A0; ring

lemma one_le_A0 {ρ b : ℝ} (hρ1 : ρ < 1) (hb : 0 ≤ b) : 1 ≤ A0 ρ b := by
  unfold A0
  have : 0 ≤ b / (1 - ρ) := div_nonneg hb (by linarith)
  linarith

/-! ### The envelope

Both theorems bound a sequence (the deviation, or its mean) by the same deterministic envelope:
it starts at the steady level `s`, jumps to `J` right after an event, and relaxes towards `s` at
rate `ρ` between events. -/

open Classical in
/-- Envelope: `B 0 = s`, `B (t+1) = J` after an event, `B (t+1) = ρ B t + (1 - ρ) s` otherwise. -/
noncomputable def envelope (ev : ℕ → Prop) (ρ s J : ℝ) : ℕ → ℝ
  | 0 => s
  | t + 1 => if ev t then J else ρ * envelope ev ρ s J t + (1 - ρ) * s

section Envelope

variable {ev : ℕ → Prop} {ρ s J : ℝ}

lemma envelope_zero : envelope ev ρ s J 0 = s := rfl

lemma envelope_succ_of_ev {t : ℕ} (h : ev t) : envelope ev ρ s J (t + 1) = J := by
  simp only [envelope, ite_eq_left h]

lemma envelope_succ_of_not {t : ℕ} (h : ¬ ev t) :
    envelope ev ρ s J (t + 1) = ρ * envelope ev ρ s J t + (1 - ρ) * s := by
  simp only [envelope, ite_eq_right h]

lemma envelope_nonneg (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1) (hs : 0 ≤ s) (hJ : 0 ≤ J) :
    ∀ t, 0 ≤ envelope ev ρ s J t := by
  intro t
  induction t with
  | zero => exact hs
  | succ t ih =>
    by_cases h : ev t
    · rw [envelope_succ_of_ev h]; exact hJ
    · rw [envelope_succ_of_not h]
      have : 0 ≤ 1 - ρ := by linarith
      positivity

/-- Between events the envelope never exceeds `max J s`. -/
lemma envelope_le_max (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1) :
    ∀ t, envelope ev ρ s J t ≤ max J s := by
  intro t
  induction t with
  | zero => exact le_max_right _ _
  | succ t ih =>
    by_cases h : ev t
    · rw [envelope_succ_of_ev h]; exact le_max_left _ _
    · rw [envelope_succ_of_not h]
      have h1 : 0 ≤ 1 - ρ := by linarith
      have hsM : s ≤ max J s := le_max_right _ _
      nlinarith

/-- Either no event has happened yet (`B t ≤ s`), or some earlier event `i` bounds
`B t ≤ ρ^(t-i-1) J + s`. -/
lemma envelope_cases (hρ0 : 0 ≤ ρ) (hs : 0 ≤ s) :
    ∀ t, envelope ev ρ s J t ≤ s ∨
      ∃ i < t, ev i ∧ envelope ev ρ s J t ≤ ρ ^ (t - i - 1) * J + s := by
  intro t
  induction t with
  | zero => left; exact le_rfl
  | succ t ih =>
    by_cases h : ev t
    · right
      refine ⟨t, Nat.lt_succ_self t, h, ?_⟩
      rw [envelope_succ_of_ev h, show t + 1 - t - 1 = 0 by omega, pow_zero, one_mul]
      linarith
    · rw [envelope_succ_of_not h]
      rcases ih with hle | ⟨i, hi, hev, hle⟩
      · left; nlinarith
      · right
        refine ⟨i, by omega, hev, ?_⟩
        rw [show t + 1 - i - 1 = (t - i - 1) + 1 by omega, pow_succ]
        nlinarith

/-- At an event step the envelope plus one step of error is at most `2 (s + ε)`, provided events
are spaced by `τ` and `ρ^(τ-1) J ≤ s + ε`. -/
lemma envelope_event {τ : ℕ} {ε : ℝ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ ≤ 1) (hs : 0 ≤ s) (hJ : 0 ≤ J)
    (hε : 0 ≤ ε) (hS : ∀ i t, ev i → ev t → i < t → i + τ ≤ t) (hτ : ρ ^ (τ - 1) * J ≤ s + ε) :
    ∀ t, ev t → envelope ev ρ s J t + ε ≤ 2 * (s + ε) := by
  intro t ht
  rcases envelope_cases (ev := ev) (J := J) hρ0 hs t with hle | ⟨i, hi, hev, hle⟩
  · linarith
  · have hgap : i + τ ≤ t := hS i t hev ht hi
    have hpow : ρ ^ (t - i - 1) ≤ ρ ^ (τ - 1) := pow_le_pow_of_le_one hρ0 hρ1 (by omega)
    have : ρ ^ (t - i - 1) * J ≤ ρ ^ (τ - 1) * J := mul_le_mul_of_nonneg_right hpow hJ
    linarith

end Envelope

/-! ### Theorem 1 -/

/-- **Theorem 1 (worst case, upper bound).** Under (A), (B), (S) and (I),
with `0 ≤ ρ < 1`, `0 ≤ b`, `0 ≤ ρ̄`, `0 ≤ K`, `0 ≤ ε` and spacing
`ρ^(τ-1) J ≤ A₀ ε`, every deviation is at most `max (J, A₀ ε)`, and every
incoming deviation at an event is at most `2 A₀ ε`. Margins `m` are
arbitrary. -/
theorem theorem1 (ev : ℕ → Prop) (δ m : ℕ → ℝ) {ρ b ρbar K ε : ℝ} {τ : ℕ}
    (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hK : 0 ≤ K) (hε : 0 ≤ ε)
    (hδ0 : δ 0 ≤ b / (1 - ρ) * ε)
    (hA : ∀ t, ¬ ev t → δ (t + 1) ≤ ρ * δ t + b * ε)
    (hB : ∀ t, ev t → δ (t + 1) ≤ ρbar * (δ t + ε) + K * G (m t) (δ t + ε))
    (hS : ∀ i t, ev i → ev t → i < t → i + τ ≤ t)
    (hτ : ρ ^ (τ - 1) * J1 ρ b ρbar K ε ≤ A0 ρ b * ε) :
    ∀ t, δ t ≤ max (J1 ρ b ρbar K ε) (A0 ρ b * ε) ∧ (ev t → δ t + ε ≤ 2 * A0 ρ b * ε) := by
  set s := b / (1 - ρ) * ε with hs_def
  set J := J1 ρ b ρbar K ε with hJ_def
  have h1ρ : 0 < 1 - ρ := by linarith
  have hs : 0 ≤ s := by positivity
  have hA0 : A0 ρ b * ε = s + ε := A0_mul ρ b ε
  have hbε : b * ε = (1 - ρ) * s := by
    rw [hs_def]; field_simp
  have hA0pos : 0 ≤ A0 ρ b := (zero_le_one.trans (one_le_A0 hρ1 hb))
  have hJ : 0 ≤ J := by rw [hJ_def]; unfold J1; positivity
  have hJeq : J = ρbar * (2 * (s + ε)) + K * √(2 * (s + ε)) := by
    rw [hJ_def]; unfold J1
    rw [show 2 * ρbar * A0 ρ b * ε = ρbar * (2 * (A0 ρ b * ε)) by ring,
      show 2 * A0 ρ b * ε = 2 * (A0 ρ b * ε) by ring, hA0]
  have hτ' : ρ ^ (τ - 1) * J ≤ s + ε := by rw [← hA0]; exact hτ
  have hev := envelope_event (ev := ev) hρ0 hρ1.le hs hJ hε hS hτ'
  -- the deviation stays below the envelope
  have main : ∀ t, δ t ≤ envelope ev ρ s J t := by
    intro t
    induction t with
    | zero => exact hδ0
    | succ t ih =>
      by_cases h : ev t
      · rw [envelope_succ_of_ev h]
        have hD : δ t + ε ≤ 2 * (s + ε) := by linarith [hev t h]
        calc δ (t + 1) ≤ ρbar * (δ t + ε) + K * G (m t) (δ t + ε) := hB t h
          _ ≤ ρbar * (δ t + ε) + K * √(δ t + ε) := by gcongr; exact G_le_sqrt _ _
          _ ≤ ρbar * (2 * (s + ε)) + K * √(2 * (s + ε)) := by gcongr
          _ = J := hJeq.symm
      · rw [envelope_succ_of_not h]
        calc δ (t + 1) ≤ ρ * δ t + b * ε := hA t h
          _ ≤ ρ * envelope ev ρ s J t + (1 - ρ) * s := by rw [hbε]; gcongr
  intro t
  refine ⟨?_, fun ht => ?_⟩
  · calc δ t ≤ envelope ev ρ s J t := main t
      _ ≤ max J s := envelope_le_max hρ0 hρ1.le t
      _ ≤ max J (A0 ρ b * ε) := by rw [hA0]; exact max_le_max le_rfl (by linarith)
  · have := hev t ht
    have := main t
    linarith

/-- **Theorem 1, order `√ε`.** Under the hypotheses of Theorem 1 ((A), (B),
(S), (I), the positivity hypotheses and the spacing condition) and for
`ε ≤ 1`, the bound of Theorem 1 is at most
`(2 ρ̄ A₀ + K √(2 A₀) + A₀) √ε`. -/
theorem theorem1_sqrt (ev : ℕ → Prop) (δ m : ℕ → ℝ) {ρ b ρbar K ε : ℝ} {τ : ℕ}
    (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hK : 0 ≤ K) (hε : 0 ≤ ε)
    (hε1 : ε ≤ 1)
    (hδ0 : δ 0 ≤ b / (1 - ρ) * ε)
    (hA : ∀ t, ¬ ev t → δ (t + 1) ≤ ρ * δ t + b * ε)
    (hB : ∀ t, ev t → δ (t + 1) ≤ ρbar * (δ t + ε) + K * G (m t) (δ t + ε))
    (hS : ∀ i t, ev i → ev t → i < t → i + τ ≤ t)
    (hτ : ρ ^ (τ - 1) * J1 ρ b ρbar K ε ≤ A0 ρ b * ε) :
    ∀ t, δ t ≤ (2 * ρbar * A0 ρ b + K * √(2 * A0 ρ b) + A0 ρ b) * √ε := by
  intro t
  have h := (theorem1 ev δ m hρ0 hρ1 hb hρbar hK hε hδ0 hA hB hS hτ t).1
  have hA0 : 0 ≤ A0 ρ b := zero_le_one.trans (one_le_A0 hρ1 hb)
  have hse : ε ≤ √ε := by
    have h1 : √ε ≤ 1 := Real.sqrt_le_one.2 hε1
    have h2 : √ε * √ε = ε := Real.mul_self_sqrt hε
    nlinarith [Real.sqrt_nonneg ε]
  have hJ : J1 ρ b ρbar K ε ≤ 2 * ρbar * A0 ρ b * √ε + K * √(2 * A0 ρ b) * √ε := by
    unfold J1
    rw [Real.sqrt_mul (by positivity) ε]
    have : 2 * ρbar * A0 ρ b * ε ≤ 2 * ρbar * A0 ρ b * √ε := by gcongr
    linarith
  have hJ0 : 0 ≤ J1 ρ b ρbar K ε := by unfold J1; positivity
  have hAe : A0 ρ b * ε ≤ A0 ρ b * √ε := by gcongr
  calc δ t ≤ max (J1 ρ b ρbar K ε) (A0 ρ b * ε) := h
    _ ≤ J1 ρ b ρbar K ε + A0 ρ b * ε := max_le (by linarith [mul_nonneg hA0 hε]) (by linarith)
    _ ≤ (2 * ρbar * A0 ρ b + K * √(2 * A0 ρ b) + A0 ρ b) * √ε := by nlinarith

/-! ### The spacing condition -/

/-- The spacing condition in logarithmic form: if `n ≥ log (J / X) / log (1 / ρ)`, then
`ρ^n J ≤ X`. With `n = τ - 1`, `J = J1`, `X = A₀ ε` this is the hand proof's condition
`τ ≥ 1 + log (J / (A₀ ε)) / log (1/ρ)`. -/
theorem spacing_of_log {ρ J X : ℝ} {n : ℕ} (hρ0 : 0 < ρ) (hρ1 : ρ < 1) (hJ : 0 < J) (hX : 0 < X)
    (hn : Real.log (J / X) / Real.log (1 / ρ) ≤ n) : ρ ^ n * J ≤ X := by
  have hl : 0 < Real.log (1 / ρ) := Real.log_pos (one_lt_one_div hρ0 hρ1)
  rw [div_le_iff₀ hl] at hn
  have h1 : Real.log (1 / ρ) = -Real.log ρ := by rw [one_div, Real.log_inv]
  have h2 : Real.log (J / X) = Real.log J - Real.log X := Real.log_div hJ.ne' hX.ne'
  rw [← Real.log_le_log_iff (by positivity) hX, Real.log_mul (by positivity) hJ.ne',
    Real.log_pow]
  rw [h1, h2] at hn
  linarith

/-- An explicit sufficient spacing: with `C' = 2 ρ̄ + K √(2 / A₀)` and `ε ≤ 1`, the condition
`ρ^(τ-1) C' ≤ √ε` implies the spacing hypothesis of Theorem 1. Combined with `spacing_of_log`
(`J = C'`, `X = √ε`) it holds once `τ - 1 ≥ (log C' + ½ log (1/ε)) / log (1/ρ)`, so the required
spacing is about `log (1/ε) / (2 log (1/ρ))` steps, as the hand proof says. -/
theorem spacing_of_sqrt {ρ b ρbar K ε : ℝ} {τ : ℕ} (hρ0 : 0 ≤ ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b)
    (hρbar : 0 ≤ ρbar) (hε0 : 0 ≤ ε) (hε1 : ε ≤ 1)
    (h : ρ ^ (τ - 1) * (2 * ρbar + K * √(2 / A0 ρ b)) ≤ √ε) :
    ρ ^ (τ - 1) * J1 ρ b ρbar K ε ≤ A0 ρ b * ε := by
  set A := A0 ρ b with hA_def
  have hA : 0 < A := lt_of_lt_of_le one_pos (one_le_A0 hρ1 hb)
  have hse : ε ≤ √ε := by
    have h1 : √ε ≤ 1 := Real.sqrt_le_one.2 hε1
    have h2 : √ε * √ε = ε := Real.mul_self_sqrt hε0
    nlinarith [Real.sqrt_nonneg ε]
  have hsq : √(2 / A) * A = √(2 * A) := by
    rw [← Real.sqrt_sq hA.le, ← Real.sqrt_mul (by positivity), Real.sqrt_sq hA.le]
    congr 1
    field_simp
  have hJ : J1 ρ b ρbar K ε ≤ A * √ε * (2 * ρbar + K * √(2 / A)) := by
    unfold J1
    rw [← hA_def, Real.sqrt_mul (by positivity) ε, ← hsq]
    have : 2 * ρbar * A * ε ≤ 2 * ρbar * A * √ε := by gcongr
    nlinarith
  have hpow : 0 ≤ ρ ^ (τ - 1) := pow_nonneg hρ0 _
  calc ρ ^ (τ - 1) * J1 ρ b ρbar K ε ≤ ρ ^ (τ - 1) * (A * √ε * (2 * ρbar + K * √(2 / A))) :=
        mul_le_mul_of_nonneg_left hJ hpow
    _ = A * √ε * (ρ ^ (τ - 1) * (2 * ρbar + K * √(2 / A))) := by ring
    _ ≤ A * √ε * √ε := by gcongr
    _ = A * ε := by rw [mul_assoc, Real.mul_self_sqrt hε0]

/-- `log (C' / √ε) = log C' + ½ log (1/ε)`: the threshold of `spacing_of_sqrt` in closed form. -/
lemma log_div_sqrt {C ε : ℝ} (hC : 0 < C) (hε : 0 < ε) :
    Real.log (C / √ε) = Real.log C + Real.log (1 / ε) / 2 := by
  rw [Real.log_div hC.ne' (Real.sqrt_pos.2 hε).ne', Real.log_sqrt hε.le, one_div, Real.log_inv]
  ring

/-! ### Conditional square-root iteration (Proposition 3)

These are conditional bounds on a sequence satisfying a square-root step inequality at every step.
The abstract recursion alone does not imply either step inequality for close grazes: margins bounded
away from zero give a linear term, and `K = 0` gives no square-root term. -/

/-- **Conditional iteration, lower bound.** With `c > 0` and `ε > 0`, if
`x (k+1) ≥ c √(x k)` for every `k` and `x 0 ≥ ε`, then
`x k ≥ c^(2 - 2·2^(-k)) ε^(2^(-k))`. This assumes the step inequality; it
does not derive it from the abstract recursion or from close grazes. -/
theorem halving_lower {x : ℕ → ℝ} {c ε : ℝ} (hc : 0 < c) (hε : 0 < ε) (h0 : ε ≤ x 0)
    (hstep : ∀ k, c * √(x k) ≤ x (k + 1)) :
    ∀ k, c ^ (2 - 2 * (1 / 2 : ℝ) ^ k) * ε ^ ((1 / 2 : ℝ) ^ k) ≤ x k := by
  intro k
  induction k with
  | zero => simpa using h0
  | succ k ih =>
    have e1 : (2 - 2 * (1 / 2 : ℝ) ^ (k + 1)) = 1 + (2 - 2 * (1 / 2 : ℝ) ^ k) * (1 / 2) := by
      rw [pow_succ]; ring
    have e2 : (1 / 2 : ℝ) ^ (k + 1) = (1 / 2 : ℝ) ^ k * (1 / 2) := pow_succ _ _
    calc c ^ (2 - 2 * (1 / 2 : ℝ) ^ (k + 1)) * ε ^ ((1 / 2 : ℝ) ^ (k + 1))
        = c * √(c ^ (2 - 2 * (1 / 2 : ℝ) ^ k) * ε ^ ((1 / 2 : ℝ) ^ k)) := by
          rw [e1, e2, Real.rpow_add hc, Real.rpow_one, Real.rpow_mul hc.le, Real.rpow_mul hε.le,
            Real.sqrt_eq_rpow, Real.mul_rpow (by positivity) (by positivity)]
          ring
      _ ≤ c * √(x k) := by gcongr
      _ ≤ x (k + 1) := hstep k

/-- **Conditional iteration, upper bound.** With `C > 0` and `ε > 0`, if
`x (k+1) ≤ C √(x k)` for every `k` and `x 0 ≤ ε` (in particular if
`0 ≤ x 0 ≤ ε`, the form stated in the manuscript), then
`x k ≤ C^(2 - 2·2^(-k)) ε^(2^(-k))`. This assumes the step inequality; it
does not derive it from the abstract recursion or from close grazes. -/
theorem halving_upper {x : ℕ → ℝ} {C ε : ℝ} (hC : 0 < C) (hε : 0 < ε) (h0 : x 0 ≤ ε)
    (hstep : ∀ k, x (k + 1) ≤ C * √(x k)) :
    ∀ k, x k ≤ C ^ (2 - 2 * (1 / 2 : ℝ) ^ k) * ε ^ ((1 / 2 : ℝ) ^ k) := by
  intro k
  induction k with
  | zero => simpa using h0
  | succ k ih =>
    have e1 : (2 - 2 * (1 / 2 : ℝ) ^ (k + 1)) = 1 + (2 - 2 * (1 / 2 : ℝ) ^ k) * (1 / 2) := by
      rw [pow_succ]; ring
    have e2 : (1 / 2 : ℝ) ^ (k + 1) = (1 / 2 : ℝ) ^ k * (1 / 2) := pow_succ _ _
    calc x (k + 1) ≤ C * √(x k) := hstep k
      _ ≤ C * √(C ^ (2 - 2 * (1 / 2 : ℝ) ^ k) * ε ^ ((1 / 2 : ℝ) ^ k)) := by gcongr
      _ = C ^ (2 - 2 * (1 / 2 : ℝ) ^ (k + 1)) * ε ^ ((1 / 2 : ℝ) ^ (k + 1)) := by
          rw [e1, e2, Real.rpow_add hC, Real.rpow_one, Real.rpow_mul hC.le, Real.rpow_mul hε.le,
            Real.sqrt_eq_rpow, Real.mul_rpow (by positivity) (by positivity)]
          ring

/-! ### Proposition 1b: at a fixed spacing, with `K > 0` and `0 < ρ < 1`, the worst case does not vanish -/

/-- Events every `τ` steps: at `τ, 2τ, 3τ, …`. -/
def evEvery (τ t : ℕ) : Prop := 0 < t ∧ τ ∣ t

open Classical in
/-- The adversarial trajectory: (A) and (B) hold with equality, every margin is an exact graze
(`m = 0`, so `G(0, D) = √D`), and events come every `τ` steps. -/
noncomputable def advδ (τ : ℕ) (ρ b ρbar K ε : ℝ) : ℕ → ℝ
  | 0 => 0
  | t + 1 => if evEvery τ t then ρbar * (advδ τ ρ b ρbar K ε t + ε)
      + K * √(advδ τ ρ b ρbar K ε t + ε) else ρ * advδ τ ρ b ρbar K ε t + b * ε

section Adversarial

variable {τ : ℕ} {ρ b ρbar K ε : ℝ}

lemma advδ_succ_of_ev {t : ℕ} (h : evEvery τ t) :
    advδ τ ρ b ρbar K ε (t + 1)
      = ρbar * (advδ τ ρ b ρbar K ε t + ε) + K * √(advδ τ ρ b ρbar K ε t + ε) := by
  simp only [advδ, ite_eq_left h]

lemma advδ_succ_of_not {t : ℕ} (h : ¬ evEvery τ t) :
    advδ τ ρ b ρbar K ε (t + 1) = ρ * advδ τ ρ b ρbar K ε t + b * ε := by
  simp only [advδ, ite_eq_right h]

lemma advδ_nonneg (hρ0 : 0 ≤ ρ) (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hK : 0 ≤ K) (hε : 0 ≤ ε) :
    ∀ t, 0 ≤ advδ τ ρ b ρbar K ε t := by
  intro t
  induction t with
  | zero => exact le_rfl
  | succ t ih =>
    by_cases h : evEvery τ t
    · rw [advδ_succ_of_ev h]; positivity
    · rw [advδ_succ_of_not h]; positivity

lemma evEvery_spacing : ∀ i t, evEvery τ i → evEvery τ t → i < t → i + τ ≤ t := by
  rintro i t ⟨-, hi⟩ ⟨-, ht⟩ hit
  have hd : τ ∣ t - i := Nat.dvd_sub ht hi
  have := Nat.le_of_dvd (by omega) hd
  omega

/-- Between two events the adversarial deviation decays at most by `ρ` per step. -/
lemma advδ_off (hτ : 1 ≤ τ) (hρ0 : 0 ≤ ρ) (hb : 0 ≤ b) (hε : 0 ≤ ε) (j : ℕ) :
    ∀ k, k ≤ τ - 1 →
      ρ ^ k * advδ τ ρ b ρbar K ε (j * τ + 1) ≤ advδ τ ρ b ρbar K ε (j * τ + 1 + k) := by
  intro k
  induction k with
  | zero => intro; simp
  | succ k ih =>
    intro hk
    have hnot : ¬ evEvery τ (j * τ + 1 + k) := by
      rintro ⟨-, hdiv⟩
      have h2 : τ ∣ j * τ + 1 + k - j * τ := Nat.dvd_sub hdiv (dvd_mul_left τ j)
      rw [show j * τ + 1 + k - j * τ = 1 + k by omega] at h2
      have := Nat.le_of_dvd (by omega) h2
      omega
    rw [show j * τ + 1 + (k + 1) = (j * τ + 1 + k) + 1 by ring, advδ_succ_of_not hnot, pow_succ]
    have := ih (by omega)
    nlinarith [mul_nonneg hb hε]

/-- One gap of the adversarial trajectory: `D_{j+1} ≥ ρ^(τ-1) K √(D_j)` with `D_j = δ(jτ) + ε`. -/
lemma advδ_gap (hτ : 1 ≤ τ) (hρ0 : 0 ≤ ρ) (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hK : 0 ≤ K)
    (hε : 0 ≤ ε) {j : ℕ} (hj : 1 ≤ j) :
    ρ ^ (τ - 1) * K * √(advδ τ ρ b ρbar K ε (j * τ) + ε)
      ≤ advδ τ ρ b ρbar K ε ((j + 1) * τ) + ε := by
  have hev : evEvery τ (j * τ) := ⟨Nat.mul_pos hj hτ, dvd_mul_left τ j⟩
  have hpost : K * √(advδ τ ρ b ρbar K ε (j * τ) + ε) ≤ advδ τ ρ b ρbar K ε (j * τ + 1) := by
    rw [advδ_succ_of_ev hev]
    have := advδ_nonneg (τ := τ) (ρbar := ρbar) (K := K) hρ0 hb hρbar hK hε (j * τ)
    nlinarith
  have hoff := advδ_off (ρbar := ρbar) (K := K) hτ hρ0 hb hε j (τ - 1) le_rfl
  rw [show j * τ + 1 + (τ - 1) = (j + 1) * τ by rw [add_mul, one_mul]; omega] at hoff
  have hpow : 0 ≤ ρ ^ (τ - 1) := pow_nonneg hρ0 _
  calc ρ ^ (τ - 1) * K * √(advδ τ ρ b ρbar K ε (j * τ) + ε)
      = ρ ^ (τ - 1) * (K * √(advδ τ ρ b ρbar K ε (j * τ) + ε)) := by ring
    _ ≤ ρ ^ (τ - 1) * advδ τ ρ b ρbar K ε (j * τ + 1) := mul_le_mul_of_nonneg_left hpost hpow
    _ ≤ advδ τ ρ b ρbar K ε ((j + 1) * τ) := hoff
    _ ≤ advδ τ ρ b ρbar K ε ((j + 1) * τ) + ε := by linarith

end Adversarial

/-- `c^e ≥ min (c, c²)` for `1 ≤ e ≤ 2`. -/
lemma rpow_ge_min {c e : ℝ} (hc : 0 < c) (he1 : 1 ≤ e) (he2 : e ≤ 2) :
    min c (c ^ 2) ≤ c ^ e := by
  rcases le_total 1 c with h1 | h1
  · calc min c (c ^ 2) ≤ c := min_le_left _ _
      _ = c ^ (1 : ℝ) := (Real.rpow_one c).symm
      _ ≤ c ^ e := Real.rpow_le_rpow_of_exponent_le h1 he1
  · calc min c (c ^ 2) ≤ c ^ 2 := min_le_right _ _
      _ = c ^ (2 : ℝ) := by rw [Real.rpow_two]
      _ ≤ c ^ e := Real.rpow_le_rpow_of_exponent_ge hc h1 he2

/-- `ε^(2^(-k)) ≥ 1/2` once `log (1/ε) ≤ 2^k log 2`, i.e. after `k ≈ log₂ log₂ (1/ε)` events. -/
lemma rpow_half_pow_ge {ε : ℝ} {k : ℕ} (hε0 : 0 < ε) (hk : Real.log (1 / ε) ≤ 2 ^ k * Real.log 2) :
    1 / 2 ≤ ε ^ ((1 / 2 : ℝ) ^ k) := by
  rw [Real.rpow_def_of_pos hε0]
  have h2k : (0 : ℝ) < 2 ^ k := by positivity
  have hlog : Real.log ε = -Real.log (1 / ε) := by rw [one_div, Real.log_inv, neg_neg]
  have hpow : (1 / 2 : ℝ) ^ k = 1 / 2 ^ k := by rw [one_div_pow]
  have : -Real.log 2 ≤ Real.log ε * (1 / 2 : ℝ) ^ k := by
    rw [hlog, hpow]
    rw [show -Real.log (1 / ε) * (1 / 2 ^ k) = -(Real.log (1 / ε) / 2 ^ k) by ring, neg_le_neg_iff,
      div_le_iff₀ h2k]
    linarith
  calc (1 / 2 : ℝ) = Real.exp (-Real.log 2) := by
        rw [Real.exp_neg, Real.exp_log two_pos, one_div]
    _ ≤ Real.exp (Real.log ε * (1 / 2 : ℝ) ^ k) := Real.exp_le_exp.2 this

/-- **Proposition 1b.** Fix the spacing `τ ≥ 1` and assume `K > 0` and `0 < ρ < 1`; both positivity
conditions are essential, since `K = 0` removes the square-root term. For every `ε > 0` the
adversarial trajectory (events every `τ` steps, exact grazes) satisfies hypotheses (A), (B), (S)
and (I), and once `log (1/ε) ≤ 2^k log 2` (about `log₂ log₂ (1/ε)` events) its post-event deviation
is at least `K √(min (c, c²) / 2)` with `c = ρ^(τ-1) K`, a level that does not depend on `ε`. So at
a fixed spacing, under those positivity conditions, no bound that vanishes with `ε` follows from
(A), (B), (S) and (I). -/
theorem prop1b {τ : ℕ} (hτ : 1 ≤ τ) {ρ b ρbar K ε : ℝ} (hρ0 : 0 < ρ) (hρ1 : ρ < 1) (hb : 0 ≤ b)
    (hρbar : 0 ≤ ρbar) (hK : 0 < K) (hε0 : 0 < ε) :
    advδ τ ρ b ρbar K ε 0 ≤ b / (1 - ρ) * ε ∧
    (∀ t, ¬ evEvery τ t →
      advδ τ ρ b ρbar K ε (t + 1) ≤ ρ * advδ τ ρ b ρbar K ε t + b * ε) ∧
    (∀ t, evEvery τ t → advδ τ ρ b ρbar K ε (t + 1)
      ≤ ρbar * (advδ τ ρ b ρbar K ε t + ε) + K * G 0 (advδ τ ρ b ρbar K ε t + ε)) ∧
    (∀ i t, evEvery τ i → evEvery τ t → i < t → i + τ ≤ t) ∧
    (∀ k : ℕ, 1 ≤ k → Real.log (1 / ε) ≤ 2 ^ k * Real.log 2 →
      K * √(min (ρ ^ (τ - 1) * K) ((ρ ^ (τ - 1) * K) ^ 2) / 2)
        ≤ advδ τ ρ b ρbar K ε ((k + 1) * τ + 1)) := by
  have h1ρ : 0 < 1 - ρ := by linarith
  refine ⟨by simp only [advδ]; positivity, fun t h => (advδ_succ_of_not h).le,
    fun t h => by rw [G_zero_left]; exact (advδ_succ_of_ev h).le, evEvery_spacing, ?_⟩
  intro k hk1 hk
  set c := ρ ^ (τ - 1) * K with hc_def
  have hc : 0 < c := by positivity
  have hnn := advδ_nonneg (τ := τ) (b := b) (ρbar := ρbar) (K := K) hρ0.le hb hρbar hK.le hε0.le
  -- `x j = D_{j+1} = δ((j+1)τ) + ε`
  set x : ℕ → ℝ := fun j => advδ τ ρ b ρbar K ε ((j + 1) * τ) + ε with hx_def
  have hx0 : ε ≤ x 0 := by simp only [hx_def]; linarith [hnn ((0 + 1) * τ)]
  have hxs : ∀ j, c * √(x j) ≤ x (j + 1) := by
    intro j
    simp only [hx_def]
    exact advδ_gap hτ hρ0.le hb hρbar hK.le hε0.le (by omega)
  have hlow := halving_lower hc hε0 hx0 hxs k
  have hhalf : (1 / 2 : ℝ) ^ k ≤ 1 / 2 := by
    calc (1 / 2 : ℝ) ^ k ≤ (1 / 2) ^ 1 := pow_le_pow_of_le_one (by norm_num) (by norm_num) hk1
      _ = 1 / 2 := pow_one _
  have he1 : 1 ≤ 2 - 2 * (1 / 2 : ℝ) ^ k := by linarith
  have he2 : 2 - 2 * (1 / 2 : ℝ) ^ k ≤ 2 := by
    have : (0 : ℝ) ≤ (1 / 2) ^ k := by positivity
    linarith
  have hmin := rpow_ge_min hc he1 he2
  have heps := rpow_half_pow_ge hε0 hk
  have hmin0 : 0 ≤ min c (c ^ 2) := le_min hc.le (by positivity)
  have hDk : min c (c ^ 2) / 2 ≤ x k := by
    calc min c (c ^ 2) / 2 = min c (c ^ 2) * (1 / 2) := by ring
      _ ≤ c ^ (2 - 2 * (1 / 2 : ℝ) ^ k) * ε ^ ((1 / 2 : ℝ) ^ k) := by
          apply mul_le_mul hmin heps (by norm_num) (by positivity)
      _ ≤ x k := hlow
  have hev : evEvery τ ((k + 1) * τ) := ⟨Nat.mul_pos (by omega) hτ, dvd_mul_left τ (k + 1)⟩
  rw [advδ_succ_of_ev hev]
  have hxk : x k = advδ τ ρ b ρbar K ε ((k + 1) * τ) + ε := rfl
  have : K * √(min c (c ^ 2) / 2) ≤ K * √(advδ τ ρ b ρbar K ε ((k + 1) * τ) + ε) := by
    rw [← hxk]; gcongr
  have := hnn ((k + 1) * τ)
  nlinarith

/-- Proposition 1b in one line, under `K > 0` and `0 < ρ < 1`: there is a level `L > 0` such that
for every `ε > 0` some step of the adversarial trajectory reaches at least `L`. Compare `theorem1_sqrt`, where the bound tends to
`0` with `ε` under the `ε`-dependent spacing. -/
theorem prop1b_not_vanishing {τ : ℕ} (hτ : 1 ≤ τ) {ρ b ρbar K : ℝ} (hρ0 : 0 < ρ) (hρ1 : ρ < 1)
    (hb : 0 ≤ b) (hρbar : 0 ≤ ρbar) (hK : 0 < K) :
    ∃ L > 0, ∀ ε, 0 < ε → ∃ t, L ≤ advδ τ ρ b ρbar K ε t := by
  set c := ρ ^ (τ - 1) * K with hc_def
  have hc : 0 < c := by positivity
  refine ⟨K * √(min c (c ^ 2) / 2), ?_, ?_⟩
  · have : 0 < min c (c ^ 2) := lt_min hc (by positivity)
    positivity
  intro ε hε
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (Real.log (1 / ε) / Real.log 2) (by norm_num : (1 : ℝ) < 2)
  have hk : Real.log (1 / ε) ≤ 2 ^ (max 1 n) * Real.log 2 := by
    have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
    rw [div_lt_iff₀ hl2] at hn
    have : (2 : ℝ) ^ n ≤ 2 ^ (max 1 n) := pow_le_pow_right₀ (by norm_num) (le_max_right _ _)
    nlinarith
  exact ⟨_, (prop1b hτ hρ0 hρ1 hb hρbar hK hε).2.2.2.2 (max 1 n) (le_max_left _ _) hk⟩

/-! ### Proposition 3b: the sign of the impact-to-next-margin coupling -/

/-- **Proposition 3b, non-positive coupling.** Write the learner's next margin as
`m + l + γ √(h_j⁺) + r` (`l`: linear carry-over, `r`: remainder). If `γ ≤ 0`, this algebraic
comparison removes the learner's square-root term from that margin. It does not compare the
learner's kick with the expert's, so it does not by itself rule out a larger deviation when the
expert takes the larger kick. -/
theorem prop3b_nonpos {m l r γ hj : ℝ} (hγ : γ ≤ 0) :
    √(max (m + l + γ * √(max hj 0) + r) 0) ≤ √(max (m + l + r) 0) := by
  apply Real.sqrt_le_sqrt
  apply max_le_max _ le_rfl
  nlinarith [Real.sqrt_nonneg (max hj 0)]

/-- **Proposition 3b, positive coupling.** If `γ > 0` and the learner's next event is an exact
graze (`m + l + r = 0`), the learner's next square root is `√γ · (h_j⁺)^(1/4)`. This
statement is the exact-graze case. In general the next square root is
`√((m + l + r + γ √(h_j⁺))⁺)`, which also has fourth-root order when `m + l + r` is of
order `√(h_j⁺)` with a positive combined coefficient. For a fixed positive value of
`m + l + r` it instead tends to the square root of that value as `h_j → 0`. This is a
one-step algebraic statement, not a multi-event chaining theorem. -/
theorem prop3b_pos {m l r γ hj : ℝ} (hγ : 0 < γ) (hgraze : m + l + r = 0) :
    √(max (m + l + γ * √(max hj 0) + r) 0) = √γ * (max hj 0) ^ (1 / 4 : ℝ) := by
  have hh : 0 ≤ max hj 0 := le_max_right _ _
  have : m + l + γ * √(max hj 0) + r = γ * √(max hj 0) := by linarith
  rw [this, max_eq_left (by positivity), Real.sqrt_mul hγ.le]
  congr 1
  rw [Real.sqrt_eq_rpow, Real.sqrt_eq_rpow, ← Real.rpow_mul hh]
  norm_num

end ContactDrift
