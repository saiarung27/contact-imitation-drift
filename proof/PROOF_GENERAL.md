# General dimension and several contacts (draft, Dec 18, 2026)

> Version 1.0.1 correction note (Dec 19, 2026, updated Dec 20, 2026): this is a hand-proof draft, not the governing statement. Version 1.0.0 was posted on December 19, 2026 and withdrawn the same day. Its DOI now resolves to a tombstone and should not be cited. The corrected manuscript is not published. Where it differs from paper/main.tex or the Lean statements, those govern. In particular: the average case needs the spacing threshold; the fixed-spacing worst case is an abstract-recursion result; separated means the eps-dependent spacing condition; Proposition 3b is a one-step algebraic statement about the learner's own margin, with no multi-event consequence claimed from the sign alone; several contacts need the summed event-bound hypothesis (for orthogonal same-step walls Lean proves only that the velocity terms add, with separate apex deviations; no composition into the summed state bound, and the summed bound is not proved for general non-positive coupling either: the version 1.0.0 claim that non-positive coupling suffices is withdrawn and unproved, with no counterexample claimed here, manuscript Section 6); curved-wall event bounds have explicit per-case conditions; only the both-impact forms carry error terms proportional to e sqrt(H2^+) at the explicit time and speed coefficients stated below and a speed bound M, so any clean constant for those forms depends on H2 unless H2 is bounded, while the one-impact forms carry no e term and no M and event_bound_one assumes no apex, curvature bound or no-impact condition for the second run; no sampling-straddle condition is a Lean hypothesis, and there is no Lean composition theorem into the recursion; the fixed-spacing result needs K > 0 and 0 < rho < 1; the halving statement is conditional, with c, C, eps > 0, x_0 >= eps for the lower bound and 0 <= x_0 <= eps for the upper bound, together with its step inequalities; with positive coupling the fourth-root term has order H1^(1/4) at an exact second graze and also as H1 -> 0+ when H2 = c sqrt(H1^+) + o(sqrt(H1^+)) with c + gamma > 0 and beta fixed, while for fixed H2 > 0 it tends to sqrt(H2^+).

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
[Lean (FlatWall.lean): for a flat wall under constant acceleration, in any dimension, velocity and
position event bounds are proved for two different states with their own apex times
(event_bound_v, event_bound_q). Those bounds are ingredients, not assumption (B) itself and not a
general proved event bound: the velocity bound carries ||v1 - v2|| plus a G term with separate apex
deviations, and the position bound event_bound_q carries further terms that are not bounded by the
incoming deviation alone, namely a free-flight difference, a term proportional to |s - t*_1| G(m, D),
a term speed_2 |t*_1 - t*_2| with the second run's impact speed unbounded in the statement, and
2 |H1 - H2|. No Lean theorem composes these flat-wall bounds into (B) or into the summed state bound.
Lean (CurvedApex, CurvedGap, CurvedStep): for curved walls, state-dependent forces and a mass matrix,
step-map event bounds are proved directly, comparing two runs with Gronwall and bounds on the gap
curvature (no differentiation of the flow): Curved.Setting.event_bound (both runs impact),
event_bound_one (one run impacts). The shared setting has Lipschitz dynamics on a region U, g and g1 differentiable
on U, and g1 and g2 Lipschitz there (g2 not assumed differentiable). The remaining conditions
differ by case. Both runs impact: curvature of the gap in [a_L, a_U] with a_L > 0 along both runs,
apex and impact-window bounds for both runs, free runs obeying the free dynamics and staying in U
on [a, b], post-impact runs that are free trajectories from the Newton resets to b staying in U,
and a speed bound M for the second free run and both post-impact runs. Only that form carries the
error terms proportional to e sqrt(H2^+): the impact-time term has coefficient sqrt(2 a_U)/a_L^2 in the Lean bound, and the speed term has an extra a_U factor together with e sqrt(2 H2^+/a_L). Here e = L_2 delta' + L_2 M (L_1 delta' / a_L) and
delta' = delta e^{L_F (b-a)}, so any constant in a clean linear reading of it depends on H2 unless
H2 is bounded. Only the first run impacts: event_bound_one assumes the apex, curvature window and
post-impact free trajectory for the first run only. It assumes no apex, curvature bound, speed
bound M or no-impact condition for the second run, H2 <= 0 is only a nonpositive parameter there,
and its bound has no e term. event_bound_one_B adds a second apex with H2 <= 0 and curvature
bounds along the second run, still with no e term and no M. Staying in U alone is not the
hypothesis in any case, and no sampling-straddle condition is a hypothesis of any of these Lean
statements. Here delta >= 0 bounds the initial distance between the two free runs and H_i is the
apex height g(z_i(s_i)) of run i where an apex is assumed. The round obstacle satisfies the
structural setting and the Lipschitz gap (L_g = 2 Q_m, Curved.Obstacle.setting_g_lip) on its region,
which can be empty unless R/2 <= Qm, but applying the bounds there still needs runs staying in
that region, apex and impact windows, and a positive lower speed bound so a_L > 0.
Lean (CurvedB, Dec 19): with the gap g L_g-Lipschitz on the region the apex heights differ by at most
L_g delta', where delta' = delta e^{L_F (b-a)} with L_F the Lipschitz constant of the free dynamics (not the event-bound constant K of (B)), so |sqrt(H1^+) - sqrt(H2^+)| <= 2 G(m, L_g delta'), with the positive parts kept because an apex height can be negative for a run that misses and both curved event bounds hold with that
G term in place of the square-root gap (Curved.Setting.event_bound_B, event_bound_one_B), with the
e dependence and speed bound M only in the both-impact form. Composing
either bound into the abstract recursion is a separate modelling step. In a sampled-data loop,
reading any of these bounds as (B) also needs impacts kept away from sampling instants of a loop
that reads velocity, or a straddle term; that is part of the modelling step, not a Lean hypothesis
(sampling straddle, see PROOF_1D.md).]
Near a non-degenerate grazing of constraint i, the classical discontinuity mapping gives, to leading
order,
    Phi(z) = Phi_free(z) + sqrt(h_i(z)+) w_i(z) + O(h_i+),
with w_i the (smooth, bounded) impulse direction and h_i smooth with bounded gradient. That cited
form motivates an event bound of the shape
    ||Phi(z) - Phi(z')|| <= L ||z - z'|| + K_i |sqrt(h_i(z)+) - sqrt(h_i(z')+)|,
which with Lemma 2 of PROOF_1D.md has the shape of (B) with G(0, D) = sqrt(D) by convention and, for m != 0, G(m, D) = min(sqrt D, D / sqrt|m|). It is
not proved here in that generality, and the Lean flat-wall and curved-wall bounds above do not by
themselves discharge (B) for a given system.

## Several contacts
Events are indexed over all constraints. Two different constraints grazing in the same step add their
terms only under the summed-bound hypothesis, K_1 G(m_1, D) + K_2 G(m_2, D). That hypothesis is not
proved in general. For two flat walls in the physical model the normals are unit and
a_i > 0 is defined by <n_i, g> = -a_i for i = 1, 2. For orthogonal normals, Lean proves that the
velocity terms add, each with its own apex deviation, under the hypotheses of
`FlatWall.two_walls_add` (a1, a2 > 0, <n2, g> = -a2 and <n1, n2> = 0).
`FlatWall.event_bound_two_orthogonal` is an algebraic bound on the resulting
velocity expression (unit normals, E_i >= 0, apex-deviation bounds) and has no orthogonality or g
hypothesis of its own, so it is an ingredient only together with `two_walls_add`.
Composing those terms into the summed state bound is not proved, so even the orthogonal case leaves
the summed bound as a hypothesis. Where (A), (S) and (I) hold with the summed bound in place of (B), the worst case is still order
sqrt(eps) under the spacing condition of Theorem 1 with K summed (theorem1_multi, which has no
corner term), and the mean deviation is O(eps) as an upper bound, not exactly linear, under the further summed bound with finitely many
corner terms (theorem2_multi), provided each margin satisfies (AC), each corner gap has a bounded
density given the incoming deviation, and rho^(tau-1)L <= 1/2 with the corner terms included in L.
The corner windows |s_k| <= L_k D and jump sizes J_k in that bound are modelling hypotheses, as is
the summed bound itself.

[Correction 5, from the Lean check (FlatWall.lean): the wall-1 impulse
changes wall 2's apex height by gamma sqrt(H_1+) + beta H_1+, with
gamma = -(1+E_1) sqrt(2 a_1) <n_1, n_2> <n_2, v> / a_2, where v is the
velocity at the wall-1 impact, and beta >= 0 (FlatWall.wall2_after_wall1).
Orthogonal normals give gamma = beta = 0, and the velocity terms add with
separate apex deviations; composing those terms into the summed state
bound is not proved. If gamma > 0 (wall 2 still approached, <n_1, n_2> < 0)
the wall-2 term is sqrt((H2 + gamma sqrt(H_1^+) + beta H_1^+)^+). At an
exact second graze (H2 = 0), as H_1 decreases to 0 through positive
values, it is of order H_1^(1/4) and is not
O(sqrt(H_1^+)) (FlatWall.wall2_not_sqrt). The same fourth-root order
holds in the regime H_1 -> 0+ with H2 = c sqrt(H_1^+) + o(sqrt(H_1^+)),
c + gamma > 0, and beta and gamma fixed. For fixed H2 > 0 it instead tends to sqrt(H2^+) as
H1 -> 0. That term alone does not
construct a failure of the summed bound, and none is claimed here. That calculation is separate
from Proposition 3b. Non-positive coupling does not by itself prove the
summed bound either, and no proof of it is given here: the claim that
non-positive coupling suffices appeared in version 1.0.0, posted on
December 19, 2026 and withdrawn the same day, and it remains unproved. No
counterexample to that claim is claimed here either, so its truth is left
open in this draft and the summed bound remains a hypothesis in the
non-positive case as well.] Theorems 1 and 2 then hold under (A), (S) and
(I) with the summed bound assumed in place of (B), with K replaced by
sum_i K_i over constraints that can be active in one step, under the
spacing conditions of those theorems and, for the average, (AC) for each
margin, bounded corner-gap densities and rho^(tau-1)L <= 1/2.

## Theorem 1G / 2G (statement, tightened Dec 18)
Under the abstract recursion (A), (S) and (I) with the summed event bound assumed in place of (B).
A physical reading additionally needs that summed bound, and (A), discharged for the system in
question, which is not done in general here: frictionless unilateral constraints with Newton
restitution, non-degenerate grazing and incremental exponential stability off impacts are the
modelling setting, not a discharge of the summed bound.
  (1G) if the event spacing tau satisfies the exact spacing condition rho^(tau-1) J_1 <= A0 eps of
       Theorem 1, with K summed over finitely many contacts (for 0 < rho < 1 and 0 < eps <= 1 that
       condition has the asymptotic scale tau of order log(1/eps) / (2 log(1/rho)) steps, but the
       logarithmic scale alone is not the hypothesis), sup_t delta_t = O(sqrt(eps)), and this is tight in the
       constant-acceleration graze. In the abstract recursion with K > 0 and 0 < rho < 1, at a fixed spacing, adversarial exact-graze margins reach an eps-independent level after about log2 log2(1/eps) events, for eps small enough that log2 log2(1/eps) is positive (PROOF_1D.md, Proposition 1b); with K = 0 there is no such term, and physical realization is separate.
  (2G) on a probability space with a fixed set of event steps, measurable nonnegative deviation and
       measurable margins and corner gaps, over finitely many contacts and corner terms, if each event
       margin satisfies (AC) in kernel form (conditional law given the incoming deviation, density
       at most p on [-M, M]) and each corner gap has a bounded conditional density given the incoming
       deviation, then at a fixed spacing
       tau satisfying rho^(tau-1)L <= 1/2, where L = rhobar + sum_i K_i kappa(p_i, M_i) + sum_k J_k (2 p_k + 1/S_k) L_k collects the margin and corner terms (p_k, L_k, J_k >= 0, S_k > 0), E delta_t <= C eps as an upper bound for
       all t with C = max(2L, 1) A0, not exactly linear in eps. The imitation gap bound additionally needs the pointwise
       cost bound |cL_t - cE_t| <= L_c delta_t, measurability and nonnegativity of delta, and
       C, eps >= 0; Lipschitz cost alone is not that hypothesis. Fixed spacing alone,
       without (AC), the corner densities and the threshold, gives no such bound.
  (3G) conditional iteration only: with c, C, eps > 0, if a deviation sequence satisfies x_0 >= eps and x_{k+1} >= c sqrt(x_k) throughout, or 0 <= x_0 <= eps and x_{k+1} <= C sqrt(x_k) throughout, then the corresponding Holder-exponent bound halves per step. The abstract recursion alone does not imply either step inequality for close events; for |m| >= c > 0, G(m, D) equals D/sqrt|m| only when D <= |m| and equals sqrt(D) when D > |m|, with G(m, D) <= D/sqrt(c) in both cases; with K = 0 there is no square-root term.
       Proposition 3b is only a one-step algebraic statement about the learner's own margin. It does
       not compare the learner's kick with the expert's, so a non-positive coupling alone does not
       rule out a larger deviation when the expert takes the larger kick. No multi-event consequence
       is claimed from the sign alone. Geometrically, an impulse along a normal pushes away from the
       same constraint and toward an opposing one. The 1D simulations test exact expert grazes with
       learner overshoots.
Proof: the recursion arguments are the 1D ones, conditional on the summed event bound as a hypothesis; the local event bound is not discharged in general by the flat-wall or curved-wall ingredients above.
The recursion arguments are dimension-free and are the ones checked in Lean. Given the summed event bound as a hypothesis, Lean checks 1G with K summed over constraints and no corner term (theorem1_multi) and 2G with several contacts and finitely many corner terms (theorem2_multi, ../ContactDrift/Several.lean). The general n-D local bound itself is the cited many-DOF grazing map and is not formalized; the flat-wall and curved-wall bounds are ingredients under their own hypotheses, with no composition into the summed bound.

## Corners (simultaneous impacts on two constraints): Proposition 4, added Dec 18
Where two constraints are hit in the same instant, swapping the order of the two Newton impacts changes the outcome by the exact formula in FlatWall.newton_comm, in the Euclidean case. That identity is for the Euclidean update v -> v - (1 + E) <nu, v> nu. It is algebraic and needs no unit-normal hypothesis; the speed and corner-jump bounds do need unit normals with restitution in [0, 1]. The change vanishes when the normals are orthogonal in that Euclidean inner product, so Euclidean orthogonality is sufficient for those updates to commute. It is not necessary, since equal normals with the velocity along them also give a zero change. This is not the mass-metric update in the setting above, where the impulse direction is M^-1 n / (n^T M^-1 n). No swap formula or commutation condition for that mass-metric update is proved here, and Euclidean orthogonality of the normals is not claimed to be the condition for it. Only the Euclidean formula and that sufficiency are claimed.
In the non-commuting case the step map has a jump of size up to J_max (bounded by the velocities involved)
across the surface where the two impact times are equal. Let s_j be the expert's impact-time gap at a corner
event, a smooth function of the state with gradient bounded by L_s. The order can differ between expert and
learner only if |s_j| <= L_s D_j. So:
  worst case: in the explicit wedge below, an O(1) jump for runs arbitrarily close together (no
  Holder bound at all). In a given system a corner or straddle term is O(1) only when the term
  actually attained is bounded below. For a sampling straddle that is the effective term after
  the feedback map and the hold period have acted on the velocity jump, with no projection or
  cancellation removing it. The product of feedback gain, (1+E), impact speed and the
  hold-period propagation factor bounds that term above. It does not bound it below, and
  neither the wedge nor the upper bound J_max supplies a lower bound.
  [Lean: Corner.corner_O1, an explicit 135 degree wedge with plastic impacts; runs 2 eta apart have velocities
  (-1/2, 1/2) apart at every time t > 1 + eta, for every eta in (0, 1). The jump is at most
  2|v| for any impact order, for unit normals with restitution in [0, 1] (FlatWall.corner_jump_le).]
  average: if s_j, conditional on D_j, has density <= p_s near zero, E[jump | D_j] <= 2 p_s L_s J_max D_j
  while L_s D_j stays inside the density window, which is linear; the averaged conclusion then needs
  (A), (S), (I), the summed event bound, (AC) for each margin, bounded densities for each corner
  gap, and rho^(tau-1)L <= 1/2 with the corner terms in L.
  [Correction 4, from the Lean check: 2 p_s L_s J_max D_j needs L_s D_j inside the window where the density bound
  holds. With the density bound on [-S, S], S > 0, the bound for every D_j >= 0, when p_s, L_s and J_max are nonnegative, is (2 p_s + 1/S) L_s J_max D_j. It is not a bound for negative D_j or negative constants. Lean:
  measure_abs_le_le and theorem2_multi, the latter with finitely many corners per event step (indexed by Fin nc), each with its own window and jump-size hypothesis.]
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
  0.50, 0.28, 0.15, 0.08, 0.04 (1.0 s, E=0); E=0.5 similar. Same wall or 4 s spacing: 0.498 to 0.515 on every tap.
- Caveat: with alternating walls, rounding-level error in the expert's tuned grazes is amplified tap by tap in the saved log (expert-versus-free deviation 6.5e-3 at 0.5 s, E=0, and 1.3e-3 at 1.0 s, E=0), so the later "exact grazes" are slightly past grazing. The per-tap intermediate values quoted in earlier drafts are not in the saved output and are not claimed here.
- Average case (tap amplitudes spread +-2%): mean deviation exponent 1.00 to 1.13 in every setup; mean dev/eps 0.391 to 3.657 over the full saved table (the narrower ranges quoted earlier were endpoint or subset readings).
- Not covered by this check: friction at the walls, peg orientation (a point peg has no jamming or wedging), a
  non-diagonal controller.

## Rigid peg with friction and tilt; simulation engines; a learned policy (numerical, Dec 18, 2026)
- Rigid tilting peg, Coulomb friction mu in {0, 0.3}, restitution E in {0, 0.5} (sim4/rigidpeg.py, exact events,
  self-tested): the same pattern as 1D and 2D in all 24 configurations. The fitted exponents with friction and tilt stayed in the same ranges as without them in those configurations; that is not a claim that friction or tilt changed no deviation at all.
  Caveat: the tuned expert never tilts, so tilt is only excited by the learner's own error.
- Compliant contact (an engine's model, not a rigid wall). Let a = acceleration away from the wall at the free apex,
  k = contact stiffness per unit mass, h = how far the free apex would pass the wall.
  Drake (Hunt-Crossley point contact): D ~ c k h^(3/2) for h << a/k (c = 0.022 in the test tap; mechanism: impulse
  ~ k h^(3/2) a^(-1/2), the soft-impact normal form of Ma et al. 2008), at stiff contact k = 1e8, an intermediate square-root range appears above the crossover. Its local slope is 0.50 to 0.55 at intermediate margins and rises to 0.71 at the largest margins without damping and 0.68 with damping. The value 0.74 occurs only at k = 1e6 without damping, where no intermediate square-root range is claimed; the damped k = 1e6 sweep reaches 0.73 and ends at 0.70. Neither range is claimed at k = 1e4.
  MuJoCo (soft constraints): exactly zero force for h < h*, with h*/(a/k) = 0.9992 at k = 1e8, 0.72 at k = 1e6 and 0.62 at k = 1e4, so h* is close to a/k only in the stiff setting,
  because the constraint force is zero while the free acceleration exceeds aref = -b v - k r; just above h*,
  D/(h - h*)^(3/2) ranges over 1.32e6 to 2.04e6 across the sampled offsets at k = 1e8
  (sim5/mj_onset.log), the same order as Drake's c k = 2.2e6 rather than a single shared
  constant, and at k = 1e8 the local slope likewise rises to 0.71 at the largest margins, with
  0.74 only at k = 1e6. So MuJoCo ~ Drake shifted by a/k, at that order-of-magnitude level.
  Local scaling reading only: the rigid velocity jump is proportional to sqrt(a h), constants omitted. If that velocity difference persisted for a short local time tau_loc to where the deviation is read, with no restoring feedback in between, the position deviation would be proportional to tau_loc sqrt(a h). Here tau_loc is that local propagation time, not an event spacing. At the crossover h ~ a/k that gives D proportional to tau_loc a/sqrt(k), and with eps comparable to h a gain D/eps proportional to tau_loc sqrt(k). That is a crossover scaling estimate, not a bound for a general loop. Below the crossover the gain falls off in these runs. The square-root range is therefore an intermediate stiff-contact reading rather than a large-margin limit.
- Learned chunked policy in robosuite NutAssemblySquare (MuJoCo 3.3.2, CPU; sim7): one-step action perturbations of
  size eps near nut-peg contact, saved outputs not rerun from a clean copy. Robosuite's default solver settings (tolerance 1e-8, line-search 1e-2) add a floor
  from the solver stopping early. In the saved subset sim7/drift_mlp_2000.json (40 windows, the subset the default summary is over, not every drift_mlp_*.json file) the largest D/eps at eps 1e-6 is 560, with mean 55.4 and median 0.046, so 560 is a maximum, not typical; including drift_mlp_2010.json gives 48 windows and mean 67.0. A historical floor check with no saved output and no rerun reported D of about 5e-4 m nearly independent of eps in one window, and tight-settings D/eps 0.02 to 0.45 in the same window; those numbers are not verified here. The MLP's reported 15-of-30 success count is likewise historical, with no saved output, not rerun and not verified here. With tight
  settings there were 20 held-out seeds, 11 reaching the peg, giving 88 windows with eps from 1e-6 to 1e-2.
  Over the measured eps range in 88 windows, the fitted slope of D against eps is 1.01 for the median, close to 1, 0.52 for the mean and 0.46 for the maximum. Those are fitted slopes over those windows, not exact rates.
  Separately, the share of windows with D/eps > 1 is 18% at eps 1e-6, 40% at 3e-5 and 0% at 1e-2. A historical diagnostic run with no saved output and no rerun described jumps of
  about 10 to 100 micrometres appearing nearly independently of eps, also in windows where the nut-peg contact
  does not change, one 1e-5 m grasp slip not removed by multiccd, and a window with fitted gain 0.0185 before jumping; each of those diagnostic numbers is historical, has no saved output, was not rerun, and is not verified here, and they are different statistics, not one claim about the same windows. The worst case
  is worse than sqrt and the mean is not linear, which fits chained, densely spaced events where the
  spacing conditions of Theorems 1G/2G fail, but the cause of the jumps is not explained and the mechanism
  of each jump was not isolated.

## Tight slot with jamming: numerical check, Dec 18

MuJoCo, chamfered slot with 5 mm clearance per side, compliant wrist, friction 1.0 (the only tested value that jams;
that friction-sweep statement is sim8/RESULTS.md item 1 and rests on the boundary and floor checks that were not
rerun in the historical Dec 19, 2026 rerun, with no saved output in this repository mapping it to a rerun, unlike
the drift numbers below, which are item 4),
tight solver, smooth sphere-corner contacts (MuJoCo's box-box contacts were discontinuous here; sim8/RESULTS.md item 2).
Over 1000 starts and a one-step action perturbation eps in [1e-10, 1e-2]:
- Jam/insert flips: none at eps <= 1e-6, then 0.4%, 3.2%, 10.2%, 35.3% at 1e-5..1e-2; each flip moves the peg by about
  0.78, and the largest deviation is already 0.783 at eps = 1e-5 (max_over_eps 78322.878 in the saved
  json), so the worst case is O(1) (exponent 0 over the measured range) at each measured eps from 1e-5 to 1e-2, the top of that range. The flip percentages grow
  sublinearly, by factors of about 8.0, 3.2 and 3.5 per decade of eps. A log-log fit of the flip percentages gives exponent 0.634 and the endpoint ratio, using the exact flip fractions 0.004 and 0.353, gives 0.649. Their mean contribution
  therefore scales roughly like eps^0.63 to eps^0.65 over the measured range, which is worse than linear. No
  O(eps) mean contribution is claimed from these runs. The median deviation divided by eps is about 0.13 only for eps <= 1e-5 in the saved data.
- Rattling: historical runs with no saved output in this repository and no rerun reported about 2% of inserted starts bouncing between the walls about 20 times after a near-jam, with linear gain growing about 3x per
  bounce to 1e8..1e11, so the deviation would saturate near 1e-3, below the 5 mm clearance per side, for eps above about 1e-13; those numbers are not verified here. Such behaviour would not contradict Theorem 2G as stated, but not because its constant grows with the number of events: the constant max(2L, 1) A0 eps is event-independent. It would instead mean the hypotheses fail for those runs (for example the spacing threshold rho^(tau-1)L <= 1/2, the summed bound, or the densities), or that L itself is enormous for that system.
- The interleaved jam/insert bands near the boundary move with time step and contact softness: not converged
  (sim8/RESULTS.md item 3, with the same provenance as item 1 above: it rests on the boundary and floor checks
  that were not rerun in the historical Dec 19, 2026 rerun, with no saved output in this repository mapping
  it to a rerun, unlike item 4's drift output).

## Explicitly not covered (open)
- Friction in general (2D friction cones, direction changes, Painleve paradoxes): no theorem. One 1D
  stick-slip case was checked numerically and looks Lipschitz (above).
- Corners: only the sequential-Newton model (Proposition 4); worst case O(1) in Lean (Corner.corner_O1), jump
  bound and averaged recursion in Lean, the order-switch window by hand; no simulation.
- Lift-off from persistent contact when the contact force touches zero tangentially (a different grazing
  type). Not claimed.
- Zeno chatter (bouncy pressed contact): margins can accumulate at zero, so the density
  assumption can fail. The heavier fitted tail at E = 0.5 in the 1D runs is consistent with
  that picture, but it does not prove a Zeno sequence in those runs. Open.
- Checking the margin-density assumption on real manipulation data. Open, and the most important empirical
  question for whether 2G applies to real robots.
- Which contact event produces each jump in the robosuite runs (grasp slip, nut-peg onset, contact-point changes);
  the multiccd flag did not remove the one jump examined. Open.
- A diffusion policy: the small one trained here (MLP denoiser, CPU) missed the grasp every time, so no drift data.
- Rattling (repeated full impacts in a tight slot): the numbers quoted above are historical
  runs with no saved output in this repository, not rerun and not verified here. No bound on
  the bounce count or the growth factor is claimed. Open.
- Jamming boundaries in a rigid Coulomb model (two-point contact with self-locking geometry is non-unique): not treated;
  the MuJoCo check uses compliant contact. Open.
