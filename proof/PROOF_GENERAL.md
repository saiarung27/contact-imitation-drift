# General dimension and several contacts (draft, Dec 18, 2026)

> Version 1.0.1 correction note (Dec 19, 2026): this is a hand-proof draft, not the governing statement. Version 1.0.0 was posted on December 19, 2026 and withdrawn the same day. Its DOI now resolves to a tombstone and should not be cited. The corrected manuscript is not published. Where it differs from paper/main.tex or the Lean statements, those govern. In particular: the average case needs the spacing threshold; the fixed-spacing worst case is an abstract-recursion result; separated means the eps-dependent spacing condition; Proposition 3b is a one-step algebraic statement about the learner's own margin, with no multi-event consequence claimed from the sign alone; several contacts need the summed event-bound hypothesis (for orthogonal same-step walls Lean proves only that the velocity terms add, with separate apex deviations; no composition into the summed state bound, and not for general non-positive coupling); curved-wall event bounds have explicit conditions and no Lean composition theorem into the recursion.

Builds on PROOF_1D.md. The abstract recursion (A), (B), (S), (I) and Theorems 1-2 never used dimension; what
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
Instance: a point bouncing off a round obstacle (Curved.Obstacle.setting). Lean (CurvedB, Dec 19): with the gap g
L_g-Lipschitz on the region the apex heights differ by at most L_g delta', so |sqrt H1 - sqrt H2| <= 2 G(m, L_g delta')
and both curved event bounds hold with that $G$ term in place of the square-root gap (Curved.Setting.event_bound_B, event_bound_one_B). Composing those bounds into the abstract recursion is a separate modelling step. The round obstacle has
L_g = 2Q (Curved.Obstacle.setting_g_lip). In a sampled-data loop these bounds supply (B) only when no sampling
instant of a loop that reads velocity falls between the two runs' impacts (sampling straddle, see PROOF_1D.md).]
Near a non-degenerate grazing of constraint i, the step map satisfies, to leading order,
    Phi(z) = Phi_free(z) + sqrt(h_i(z)+) w_i(z) + O(h_i+),
with w_i the (smooth, bounded) impulse direction; h_i is smooth with bounded gradient. Hence
    ||Phi(z) - Phi(z')|| <= L ||z - z'|| + K_i |sqrt(h_i(z)+) - sqrt(h_i(z')+)|,
which with Lemma 2 of PROOF_1D.md is exactly (B) with G(m, D) = min(sqrt D, D / sqrt|m|).

## Several contacts
Events are indexed over all constraints. Two different constraints grazing in the same step add their
terms only under the summed-bound hypothesis, K_1 G(m_1, D) + K_2 G(m_2, D). That hypothesis is not
proved in general. For two flat walls with orthogonal normals, Lean proves that the velocity terms
add, each with its own apex deviation (`FlatWall.two_walls_add`, `FlatWall.event_bound_two_orthogonal`).
Composing those terms into the summed state bound is not proved, so even the orthogonal case leaves
the summed bound as a hypothesis. Where (A), (S) and (I) hold with the summed bound in place of (B), the worst case is still order
sqrt(eps) under the spacing condition of Theorem 1 with K summed, and the expectation is order eps
provided each margin satisfies (AC), each corner gap has a bounded density given the incoming
deviation, and rho^(tau-1)L <= 1/2 with the corner terms included in L.

[Correction 5, from the Lean check (FlatWall.lean): the wall-1 impulse changes wall 2's apex height by
gamma sqrt(H_1+) + beta H_1+, with gamma = -(1+E_1) sqrt(2 a_1) <n_1, n_2> <n_2, v> / a_2 and beta >= 0
(FlatWall.wall2_after_wall1). Orthogonal normals give gamma = beta = 0, and the velocity terms add
with separate apex deviations. If gamma > 0 (wall 2 still approached, <n_1, n_2> < 0) the wall-2 square
root at an exact graze is of order H_1^(1/4) and no bound C sqrt(H_1) holds (FlatWall.wall2_not_sqrt).
That calculation is separate from Proposition 3b. Non-positive coupling alone does not prove the summed bound
either: gamma < 0 tuned against D can still give a sqrt(D) wall-2 term while the summed G terms are
O(D). The claim that non-positive coupling suffices appeared in version 1.0.0, posted on December 19,
2026 and withdrawn the same day, and it is false.] Theorems 1 and 2 then hold under (A), (S) and (I) with the summed bound assumed in place of (B),
with K replaced by sum_i K_i over constraints that can be active in one step, under the spacing
conditions of those theorems and, for the average, (AC) for each margin, bounded corner-gap
densities and rho^(tau-1)L <= 1/2.

## Theorem 1G / 2G (statement, tightened Dec 18)
Under the abstract recursion (A), (S) and (I) with the summed event bound assumed in place of (B).
A physical reading additionally needs that summed bound, and (A), discharged for the system in
question, which is not done in general here: frictionless unilateral constraints with Newton
restitution, non-degenerate grazing and incremental exponential stability off impacts are the
modelling setting, not a discharge of the summed bound.
  (1G) if events are separated by at least about log(1/eps) / (2 log(1/rho)) steps (the spacing
       condition of Theorem 1, with K summed), sup_t delta_t = O(sqrt(eps)), and this is tight in the
       constant-acceleration graze. In the abstract recursion at a fixed spacing, adversarial margins reach an eps-independent level after about log2 log(1/eps) events (PROOF_1D.md, Proposition 1b); physical realization is separate.
  (2G) if each event margin satisfies (AC) (density <= p near zero given the incoming deviation) and
       each corner gap has a bounded density given the incoming deviation, then at a fixed spacing
       tau satisfying rho^(tau-1)L <= 1/2 with the corner terms in L, E delta_t <= C eps for
       all t, and the expected imitation gap of a Lipschitz cost is O(T eps). Fixed spacing alone,
       without (AC), the corner densities and the threshold, gives no such bound.
  (3G) in the abstract recursion, close events can lose a factor 2 in the Holder exponent per event.
       Proposition 3b is only a one-step algebraic statement about the learner's own margin. It does
       not compare the learner's kick with the expert's, so a non-positive coupling alone does not
       rule out a larger deviation when the expert takes the larger kick. No multi-event consequence
       is claimed from the sign alone. Geometrically, an impulse along a normal pushes away from the
       same constraint and toward an opposing one. The 1D simulations test exact expert grazes with
       learner overshoots.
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
  worst case: in the explicit wedge below, an O(1) jump for runs arbitrarily close together (no
  Holder bound at all). In a given system a corner or straddle term is O(1) only when the quantity
  setting its size is bounded below; for a sampling straddle that quantity is the feedback gain
  times the impact speed, and neither the wedge nor the upper bound J_max supplies a lower bound.
  [Lean: Corner.corner_O1, an explicit 135 degree wedge with plastic impacts; runs 2 eta apart end with velocities
  (-1/2, 1/2) apart for every eta in (0, 1). The jump is at most 2|v| for any impact order (FlatWall.corner_jump_le).]
  average: if s_j, conditional on D_j, has density <= p_s near zero, E[jump | D_j] <= 2 p_s L_s J_max D_j
  while L_s D_j stays inside the density window, which is linear; the averaged conclusion then needs
  (A), (S), (I), the summed event bound, (AC) for each margin, bounded densities for each corner
  gap, and rho^(tau-1)L <= 1/2 with the corner terms in L.
  [Correction 4, from the Lean check: 2 p_s L_s J_max D_j needs L_s D_j inside the window where the density bound
  holds. With the density bound on [-S, S], the bound for every D_j is (2 p_s + 1/S) L_s J_max D_j. Lean:
  measure_abs_le_le, theorem2_multi, assuming the corner jump bound J_max and one corner per event step.]
Credit: this is the jump-discontinuity mechanism with anti-concentration of Block, Simchowitz & Tedrake
(arXiv 2301.11187), applied to corner impacts; it is not new as a technique. Status (updated Dec 18): the
worst case (Corner.corner_O1), the jump bound (FlatWall.corner_jump_le) and the averaged recursion
(theorem2_multi) are in Lean; the step "the order can differ only if |s_j| <= L_s D_j" enters theorem2_multi
as the form of the corner term and is argued by hand. Not checked in simulation. Corner models other than sequential Newton impacts (e.g. simultaneous impulse laws) are not covered.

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
  E = 0 and 0.5 and linear over offsets 1e-8 to 1e-4. Those are the measured coupling signs in this tested setup; Proposition 3b is a one-step statement about the learner's own margin and neither predicts nor is confirmed by them. Magnitudes match the
  1D runs because this controller is diagonal and the 5 degree tilt couples the axes only weakly.
- Exact grazes (sim3/peg2d_close.py): alternating walls, exponent per tap 0.50, 0.25, 0.13, 0.07, 0.04 (0.5 s, E=0) and
  0.50, 0.28, 0.15, 0.08, 0.04 (1.0 s, E=0); E=0.5 similar. Same wall: 0.50 to 0.51 on every tap. 4 s spacing: 0.50-0.51.
- Caveat: with alternating walls at 0.5 s and 1.0 s, rounding error in the expert's tuned grazes (about 1e-16) itself grows
  tap by tap (expert run with walls minus free run: 5e-9, 2e-5, 8e-4, 7e-3 at 0.5 s), so the later "exact grazes" are slightly
  past grazing. This is the chaining effect acting on rounding error. Single-wall experts stay within 1e-8.
- Average case (tap amplitudes spread +-2%): mean deviation exponent 1.00 to 1.13 in every setup; mean dev/eps 0.4 to 1.7.
- Not covered by this check: friction at the walls, peg orientation (a point peg has no jamming or wedging), a
  non-diagonal controller.

## Rigid peg with friction and tilt; real engines; a learned policy (numerical, Dec 18)
- Rigid tilting peg, Coulomb friction mu in {0, 0.3}, restitution E in {0, 0.5} (sim4/rigidpeg.py, exact events,
  self-tested): the same pattern as 1D and 2D in all 24 configurations. Friction and tilt changed nothing measurable.
  Caveat: the tuned expert never tilts, so tilt is only excited by the learner's own error.
- Compliant contact (an engine's model, not a rigid wall). Let a = acceleration away from the wall at the free apex,
  k = contact stiffness per unit mass, h = how far the free apex would pass the wall.
  Drake (Hunt-Crossley point contact): D ~ c k h^(3/2) for h << a/k (c = 0.022 in the test tap; mechanism: impulse
  ~ k h^(3/2) a^(-1/2), the soft-impact normal form of Ma et al. 2008), at stiff contact k = 1e8, an intermediate square-root range appears above the crossover. Its local slope is 0.50 to 0.55 at intermediate margins and rises to 0.71 at the largest margins without damping and 0.68 with damping. The value 0.74 occurs only at k = 1e6 without damping, where no intermediate square-root range is claimed, and neither range is claimed at k = 1e4.
  MuJoCo (soft constraints): exactly zero force for h < h*, with h*/(a/k) -> 1 as k grows (0.9992 at k = 1e8),
  because the constraint force is zero while the free acceleration exceeds aref = -b v - k r; just above h*,
  D ~ 2e6 (h - h*)^(3/2), the same constant as Drake's, and at k = 1e8 the local slope likewise rises to 0.71 at the largest margins, with 0.74 only at k = 1e6. So MuJoCo ~ Drake shifted by a/k.
  Consequence: the velocity jump is of order sqrt(a h), so propagated over a time tau the position deviation is of order tau sqrt(a h). At the crossover h ~ a/k, D is of order tau a/sqrt(k). With eps of order h, the gain D/eps is of order tau sqrt(k), and a cancels. Below the crossover the gain falls off. The square-root range is therefore an intermediate stiff-contact reading rather than a large-margin limit.
- Learned chunked policy in robosuite NutAssemblySquare (MuJoCo 3.3.2, CPU; sim7): one-step action perturbations of
  size eps near nut-peg contact, saved outputs not rerun from a clean copy. Robosuite's default solver settings (tolerance 1e-8, line-search 1e-2) add a floor
  from the solver stopping early (largest D/eps 560 at eps 1e-6 over 40 windows, with mean 55.4 and median 0.046, so 560 is a maximum, not typical; a separate floor check in one window gives D of about 5e-4 m nearly independent of eps, and with tight settings the same window gives D/eps 0.02 to 0.45; sim7/RESULTS.md). With tight
  settings there were 20 held-out seeds, 11 reaching the peg, giving 88 windows with eps from 1e-6 to 1e-2.
  The slope of D against eps is 1.01 for the median (linear), 0.52 for the mean and 0.46 for the maximum.
  Separately, the share of windows with D/eps > 1 is 18% at eps 1e-6, 40% at 3e-5 and 0% at 1e-2, and jumps of
  about 10 to 100 micrometres appear nearly independently of eps, also in windows where the nut-peg contact
  does not change; those are different statistics, not one claim about the same windows. The worst case
  is worse than sqrt and the mean is not linear, which fits chained, densely spaced events where the
  spacing conditions of Theorems 1G/2G fail, but the cause of the jumps is not explained and the mechanism
  of each jump was not isolated.

## Tight slot with jamming: numerical check, Dec 18

MuJoCo, chamfered slot with 5 mm clearance per side, compliant wrist, friction 1.0 (the only tested value that jams),
tight solver, smooth sphere-corner contacts (MuJoCo's box-box contacts were discontinuous here; sim8/RESULTS.md item 2).
Over 1000 starts and a one-step action perturbation eps in [1e-10, 1e-2]:
- Jam/insert flips: none at eps <= 1e-6, then 0.4%, 3.2%, 10%, 35% at 1e-5..1e-2; each flip moves the peg by about
  0.78, and the largest deviation is already 0.783 at eps = 1e-5 (max_over_eps 78322.878 in the saved
  json), so the worst case is O(1) (exponent 0) for eps >= 1e-5. The flip percentages grow
  sublinearly, by factors of about 8.0, 3.2 and 3.5 per decade of eps. Their mean contribution
  therefore scales roughly like eps^0.65 over the measured range, which is worse than linear. No
  O(eps) mean contribution is claimed from these runs.
- Rattling: about 2% of inserted starts bounce between the walls about 20 times after a near-jam; the linear gain grows about 3x per
  bounce, to 1e8..1e11, so the deviation saturates at the clearance scale for eps above about 1e-13. The mean is
  therefore linear only for eps below about 1e-13. This is allowed by Theorem 2G (its constant grows with the number of
  events) but makes it useless in practice when bounces are many.
- The interleaved jam/insert bands near the boundary move with time step and contact softness: not converged.

## Explicitly not covered (open)
- Friction in general (2D friction cones, direction changes, Painleve paradoxes): no theorem. One 1D
  stick-slip case was checked numerically and looks Lipschitz (above).
- Corners: only the sequential-Newton model (Proposition 4); worst case O(1) in Lean (Corner.corner_O1), jump
  bound and averaged recursion in Lean, the order-switch window by hand; no simulation.
- Lift-off from persistent contact when the contact force touches zero tangentially (a different grazing
  type). Not claimed.
- Zeno chatter (bouncy pressed contact): margins accumulate at zero, the density assumption fails; the
  simulator's heavier tail for E = 0.5 is consistent with this. Open.
- Checking the margin-density assumption on real manipulation data. Open, and the most important empirical
  question for whether 2G applies to real robots.
- Which contact event produces each jump in the robosuite runs (grasp slip, nut-peg onset, contact-point changes);
  the multiccd flag did not remove the one jump examined. Open.
- A diffusion policy: the small one trained here (MLP denoiser, CPU) missed the grasp every time, so no drift data.
- Rattling (repeated full impacts in a tight slot): sensitivity grows exponentially in the number of bounces. No bound
  on the bounce count or the growth factor is claimed. Open.
- Jamming boundaries in a rigid Coulomb model (two-point contact with self-locking geometry is non-unique): not treated;
  the MuJoCo check uses compliant contact. Open.
