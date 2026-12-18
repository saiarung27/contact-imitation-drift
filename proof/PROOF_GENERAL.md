# General dimension and several contacts (draft, Dec 18, 2026)

Builds on PROOF_1D.md. The abstract recursion (A), (B), (S) and Theorems 1-2 never used dimension; what
changes is the local event bound (B), which in n dimensions comes from the classical many-degree-of-freedom
grazing analysis (Fredriksson & Nordmark, Proc. R. Soc. A, 1997, "Bifurcations caused by grazing incidence in
many degrees of freedom impact oscillators"; title confirmed by search, paper not read here; also
di Bernardo et al. 2008). We cite it, we do not re-derive it.

## Setting
Configuration q in R^n, velocity v, state z = (q, v) in R^{2n}, mass matrix M(q), smooth controlled dynamics
between impacts. c frictionless unilateral constraints phi_i(q) >= 0. Impact on constraint i (phi_i = 0,
grad phi_i . v < 0): Newton restitution along the constraint normal in the mass metric,
    v+ = v- - (1 + E_i) (n_i . v-) M^-1 n_i / (n_i^T M^-1 n_i),  n_i = grad phi_i(q).
Margin of constraint i in a step: h_i = -(minimum of phi_i along the wall-removed flight), positive when the
free flight would penetrate. Non-degenerate grazing: at a free-flight minimum of phi_i, d^2 phi_i / dt^2 >= a_min > 0.

## Local event bound in n-D (classical input)
[Lean (FlatWall.lean): for a flat wall under constant acceleration, in any dimension, this is proved exactly, for
two different states with their own apex times (event_bound_v, event_bound_q). Lean (CurvedApex, CurvedGap,
CurvedStep): for curved walls, state-dependent forces and a mass matrix, the step-map bound in the difference form
used below is proved directly, comparing two runs with Gronwall and bounds on the gap curvature (no differentiation
of the flow): Curved.Setting.event_bound (both runs impact), event_bound_one (one run impacts). Conditions: Lipschitz
dynamics and gap derivatives on a region, curvature of the gap in [a_L, a_U] along the runs, runs stay in the region.
Instance: a point bouncing off a round obstacle (Curved.Obstacle.setting).]
Near a non-degenerate grazing of constraint i, the step map satisfies, to leading order,
    Phi(z) = Phi_free(z) + sqrt(h_i(z)+) w_i(z) + O(h_i+),
with w_i the (smooth, bounded) impulse direction; h_i is smooth with bounded gradient. Hence
    ||Phi(z) - Phi(z')|| <= L ||z - z'|| + K_i |sqrt(h_i(z)+) - sqrt(h_i(z')+)|,
which with Lemma 2 of PROOF_1D.md is exactly (B) with G(m, D) = min(sqrt D, D / sqrt|m|).

## Several contacts
Events are indexed over all constraints. Two different constraints grazing in the same step, with
linearly independent normals and no simultaneous impact, add their terms: K_1 G(m_1, D) + K_2 G(m_2, D),
still order sqrt(D) worst case and order D in expectation (linearity of expectation; each margin needs the
conditional density bound).
[Correction 5, from the Lean check (FlatWall.lean): this holds when the normals are orthogonal, not in general.
The wall-1 impulse changes wall 2's apex height by gamma sqrt(H_1+) + beta H_1+, with
gamma = -(1+E_1) sqrt(2 a_1) <n_1, n_2> <n_2, v> / a_2 and beta >= 0 (FlatWall.wall2_after_wall1). Orthogonal
normals give gamma = beta = 0 and the terms add (FlatWall.two_walls_add). If gamma > 0 (wall 2 still approached,
<n_1, n_2> < 0) the wall-2 square root at an exact graze is of order H_1^(1/4) and no bound C sqrt(H_1) holds
(FlatWall.wall2_not_sqrt): Proposition 3b inside one step. So the summed form below needs orthogonal normals or
gamma <= 0.] Theorems 1 and 2 then hold with K replaced by sum_i K_i over constraints that can
be active in one step, and N counting events over all constraints.

## Theorem 1G / 2G (statement, tightened Dec 18)
Under: frictionless unilateral constraints with Newton restitution; non-degenerate grazing; no simultaneous
impacts on two constraints at the same instant (corners: see below); incremental exponential stability of the
expert closed loop off impacts, including phases of persistent contact, with rate rho < 1:
  (1G) if events are separated by at least about log(1/eps) / (2 log(1/rho)) steps, sup_t delta_t = O(sqrt(eps)),
       and this is tight (any single non-degenerate grazing with control authority over h). At a fixed
       spacing the worst case over geometries reaches an eps-independent level after about log2 log(1/eps)
       events (PROOF_1D.md, Proposition 1b).
  (2G) if each event margin, conditional on the incoming deviation, has density <= p near zero (Assumption
       (AC) of PROOF_1D.md), then at a fixed spacing tau that does not depend on eps, E delta_t <= C eps for
       all t, and the expected imitation gap of a Lipschitz cost is O(T eps): the smooth-case rate survives
       impacts on average.
  (3G) close events lose a factor 2 in the Holder exponent per event only when the coupling is aligned: the
       impulse w_i at one event raises the margin of a later event (grad h_k . (propagated w_i) > 0). When every
       such coupling is <= 0, close events cannot chain (PROOF_1D.md, Prop. 3b). Geometrically, an impulse along
       a normal pushes away from the same constraint (non-aligned under damped control in the 1D test) and toward
       an opposing one (aligned: channels, clearances, two fingers). Checked in 1D simulation only.
Proof: identical to the 1D proofs, with the local bound above in place of Lemma 1.
The recursion arguments are dimension-free and are the ones checked in Lean. Given the n-D event bound as a
hypothesis, Lean checks 1G with K summed over constraints (theorem1_multi) and 2G with several contacts and a corner
term (theorem2_multi, ../ContactDrift/Several.lean). The n-D local bound itself is the cited many-DOF grazing map
and is not formalized.

## Corners (simultaneous impacts on two constraints): Proposition 4, added Dec 18
Where two constraints are hit in the same instant, the post-impact velocity depends on the order of the two
impacts unless the constraint normals are orthogonal in the mass metric (then the two Newton updates commute).
In the non-commuting case the step map has a jump of size up to J_max (bounded by the velocities involved)
across the surface where the two impact times are equal. Let s_j be the expert's impact-time gap at a corner
event, a smooth function of the state with gradient bounded by L_s. The order can differ between expert and
learner only if |s_j| <= L_s D_j. So:
  worst case: an O(1) jump, for any eps (no Holder bound at all);
  [Lean: Corner.corner_O1, an explicit 135 degree wedge with plastic impacts; runs 2 eta apart end with velocities
  (-1/2, 1/2) apart for every eta. The jump is at most 2|v| for any impact order (FlatWall.corner_jump_le).]
  average: if s_j, conditional on D_j, has density <= p_s near zero, E[jump | D_j] <= 2 p_s L_s J_max D_j,
  which is linear, so Theorem 2's recursion goes through with K kappa replaced by K kappa + 2 p_s L_s J_max.
  [Correction 4, from the Lean check: 2 p_s L_s J_max D_j needs L_s D_j inside the window where the density bound
  holds. With the density bound on [-S, S], the bound for every D_j is (2 p_s + 1/S) L_s J_max D_j. Lean:
  measure_abs_le_le, theorem2_multi, assuming the corner jump bound J_max and one corner per event step.]
Credit: this is the jump-discontinuity mechanism with anti-concentration of Block, Simchowitz & Tedrake
(arXiv 2301.11187), applied to corner impacts; it is not new as a technique. Checked by hand only, not in
simulation. Corner models other than sequential Newton impacts (e.g. simultaneous impulse laws) are not covered.

## Friction: numerical check, Dec 18
1D block with Coulomb friction, exact piecewise integration with velocity-zero events, PD feedback plus a force
pulse whose peak is (1 + m) times the friction limit, so m = 0 is the exact onset of slip (sim2/friction_map.py).
Over margins m = +-1e-7..1e-1 and 200 seeds: peak max deviation / eps = 0.028, 0.025, 0.023 at eps = 1e-3, 1e-4,
1e-5, flat across eps and largest at the biggest margin, not near m = 0. So in this 1D stick-slip case there is
no square-root effect: the map behaves Lipschitz. The same sweep for the wall grew about x3 per decade. This
is one simple case; two-dimensional friction cones, stick-slip with direction changes, and Painleve cases are
untested, and this is a numerical observation, not a proof.

## 2D chamfered hole: numerical check, Dec 18

sim3/peg2d.py: point peg descending at constant speed into a hole with two chamfered walls (5 degrees), PD tracking of
lateral taps, exact event times (quadratic gap per substep), Newton impacts along the wall normal, resting/sliding rule.
Self-tests pass (sim3/peg2d_selftest.log): free step exact, impulse correct, square-root law with fitted exponent 0.507.
- Bug found and fixed before any result was used: v1 (kept as peg2d_v1_buggy.py) could, from rounding of the normal velocity
  after an impact (-1e-17 instead of 0), report a false hit at the end of a substep and snap the run back onto the wall.
  That made the average deviation independent of the noise level. The fix handles a run on the wall by its slope.
- Coupling (sim3/peg2d_coupling.py): tap 2's overshoot per unit tap-1 deviation is +0.215 (0.5 s) and +0.031 (1.0 s) when
  the taps alternate between the two walls, -0.226 and -0.032 when they hit the same wall, about 0 at 4 s; the same for
  E = 0 and 0.5 and linear over offsets 1e-8 to 1e-4. Sign pattern of Proposition 3b confirmed; magnitudes match the
  1D runs because this controller is diagonal and the 5 degree tilt couples the axes only weakly.
- Exact grazes (sim3/peg2d_close.py): alternating walls, exponent per tap 0.50, 0.25, 0.13, 0.07, 0.04 (0.5 s, E=0) and
  0.50, 0.28, 0.15, 0.08, 0.04 (1.0 s, E=0); E=0.5 similar. Same wall: 0.50 to 0.51 on every tap. 4 s spacing: 0.50-0.51.
- Caveat: with alternating walls at 0.5 s and 1.0 s, rounding error in the expert's tuned grazes (about 1e-16) itself grows
  tap by tap (expert run with walls minus free run: 5e-9, 2e-5, 8e-4, 7e-3 at 0.5 s), so the later "exact grazes" are slightly
  past grazing. This is the chaining effect acting on rounding error. Single-wall experts stay within 1e-8.
- Average case (tap amplitudes spread +-2%): mean deviation exponent 1.00 to 1.13 in every setup; mean dev/eps 0.4 to 1.7.
- Not covered by this check: friction at the walls, peg orientation (a point peg has no jamming or wedging), a
  non-diagonal controller.

## Explicitly not covered (open)
- Friction in general (2D friction cones, direction changes, Painleve paradoxes): no theorem. One 1D
  stick-slip case was checked numerically and looks Lipschitz (above).
- Corners: only the sequential-Newton model, and only by hand (Proposition 4); worst case O(1).
- Lift-off from persistent contact when the contact force touches zero tangentially (a different grazing
  type). Not claimed.
- Zeno chatter (bouncy pressed contact): margins accumulate at zero, the density assumption fails; the
  simulator's heavier tail for E = 0.5 is consistent with this. Open.
- Checking the margin-density assumption on real manipulation data. Open, and the most important empirical
  question for whether 2G applies to real robots.
