# Imitation error under impact dynamics: 1D theorem and proof (draft, Dec 18, 2026)

> Version 1.0.1 correction note (Dec 19, 2026, updated Dec 20, 2026): this is a hand-proof draft, not the governing statement. Version 1.0.0 was posted on December 19, 2026 and withdrawn the same day. Its DOI now resolves to a tombstone and should not be cited. The corrected manuscript is not published. Where it differs from paper/main.tex or the Lean statements, those govern. In particular: the average case needs the spacing threshold; the fixed-spacing worst case is an abstract-recursion result; separated means the eps-dependent spacing condition; Proposition 3b is a one-step algebraic statement about the learner's own margin, with no multi-event consequence claimed from the sign alone; several contacts need the summed event-bound hypothesis (for orthogonal same-step walls Lean proves only that the velocity terms add, with separate apex deviations; no composition into the summed state bound, and the summed bound is not proved for general non-positive coupling either: the version 1.0.0 claim that non-positive coupling suffices is withdrawn and unproved, with no counterexample claimed here, manuscript Section 6); curved-wall event bounds have explicit conditions, an error term depending on the second apex height, and no Lean composition theorem into the recursion; the fixed-spacing result needs K > 0 and 0 < rho < 1; the halving statement is conditional, with c, C, eps > 0, x_0 >= eps for the lower bound and 0 <= x_0 <= eps for the upper bound, together with its step inequalities; with positive coupling the fourth-root term has order H1^(1/4) at an exact second graze and also as H1 -> 0+ when H2 = c sqrt(H1^+) + o(sqrt(H1^+)) with c + gamma > 0 and beta fixed, while for fixed H2 > 0 it tends to sqrt(H2^+).

Status: human-readable proof draft, tightened Dec 18 (Proposition 1b added; Assumption (AC) corrected; the
condition M >= sup D removed). Lemma 1 and the integrals are checked symbolically (symbolic_checks.py,
tighten_checks.py); the recursion arguments are checked by hand and by simulation of the abstract recursion.
Lean formalization (Dec 18, later): Lemma 2, Theorems 1 and 2, Propositions 1b, 3 (conditional square-root iteration) and 3b, and the
corollary are checked in Lean 4 for the abstract recursion of Section 3; Lemma 1 in the constant-acceleration
model. See ../ContactDrift/ and the README section "Lean formalization" for the theorem names. The formalization
corrected two constants (Correction 3, marked below). Not peer reviewed.

Credit. The square-root jump at a grazing impact is classical (Nordmark 1991; di Bernardo, Budd, Champneys &
Kowalczyk 2008, discontinuity mappings). That additive noise near grazing gives sqrt(eps)-sized responses is
known in the stochastic-dynamics literature (Simpson, Hogan & Kuske, arXiv 1207.2703). Anti-concentration
("directional smoothness") as a tool for discontinuous dynamics in learning is from Block, Simchowitz & Tedrake
(arXiv 2301.11187), for prediction in piecewise-affine systems. The new part here, as far as the Dec 18-19 clearance
found, is the imitation-learning statement: tight worst case, mean deviation at most of order eps under per-event margin
anti-concentration, no compounding across events separated enough for Theorem 1, exponent loss for clustered events, and the
chunking question, which is open: no theorem here replaces eps by a chunk constant. No compounding is claimed only across events separated enough for Theorem 1, and exponent loss only under the conditional step inequalities of Proposition 3.

## 1. Setting

State z = (x, v) in R^2, wall at x = 0, admissible x <= 0. Between impacts, x' = v, v' = g(x, v, u), g smooth.
Impact when x = 0 with v > 0: v -> -E v, restitution E in [0, 1].

Control at steps t = 0, 1, ..., T-1 with zero-order hold over a step of length dt. Expert policy pi*;
closed-loop step map z_{t+1} = Phi_t(z_t, u_t). Learner u^_t = pi*(z^_t) + e_t, |e_t| <= eps (any
sequence, adversarial allowed). Deviation delta_t = ||z^_t - z_t|| in a fixed norm.

Grazing margin. If the expert's free (wall-removed) flight in step t reaches a local maximum of x, let
h(z, u) be that maximum height (h > 0: the free flight would penetrate, so an impact happens; h <= 0: no
impact). A step whose expert apex is within the contact neighbourhood is an event step; its margin is
m_j = h(z_{t_j}, u_{t_j}). Non-degeneracy: at an apex, v' = -a with a in [a_min, a_max], a_min > 0.

## 2. Lemmas 1 and 2 (square-root jump, classical; elementary G bound)

Constant-acceleration model near the apex: x(t) = h - a t^2 / 2 (apex at t = 0). If h > 0 the impact is at
t = -sqrt(2h/a) with speed sqrt(2ah). At any time s > 0 after both runs have left the wall,

    v_hit(s) - v_free(s) = -(1 + E) sqrt(2 a h),
    x_hit(s) - x_free(s) = -(1 + E) (sqrt(2 a h) s + 2h).

(Checked with sympy, symbolic_checks.py; on the exact simulator, the measured jump / sqrt(h) drifts
from 0.088 (E = 0) and 0.132 (E = 0.5) at h = 1e-9, ratio 1.50 = (1+0.5)/(1+0), to 0.083 and
0.124 at h = 1e-6, so it is not constant over h = 1e-9..1e-6; fitted exponent 0.475 for
h <= 1e-5 against the predicted 0.5, lemma1_check.py.)

Consequence (local velocity event bound only). For two states whose apex heights are h1, h2 and
that are otherwise delta-close, the velocity part of the post-event deviation is bounded in this
constant-acceleration reading by L delta + K |sqrt(h1+) - sqrt(h2+)| with h+ = max(h, 0) and
K = (1 + E) sqrt(2 a_max) (1 + dt) + O(dt), where dt is the reading offset after impact and L is a
Lipschitz constant of the smooth parts. That K is not derived for the full state at arbitrary apex
heights: the position formula above contains 2h as well as sqrt(2 a h) s, and
2|h1+ - h2+| divided by |sqrt(h1+) - sqrt(h2+)| grows with the heights. A full-state bound of the
same form needs bounded apex heights, or a reading time and state norm in which the position term
has also been bounded; neither is supplied by the velocity bound alone. For general smooth g the
velocity form holds to leading order by the classical zero-time discontinuity mapping
(di Bernardo et al. 2008); we use it as an assumption-level citation, not a new result.

Lemma 2 (elementary; seeded numerical check in symbolic_checks.py on 2e5 random cases gives max ratio 1.3817 <= sqrt 2 = 1.4142, reproduced by scripts/reproduce.sh quick). If |h_i - m| <= D
for i = 1, 2, then |sqrt(h1+) - sqrt(h2+)| <= 2 G(m, D), where G is defined by
G(0, D) = sqrt(D) and, for m != 0, G(m, D) = min( sqrt(D), D / sqrt|m| ). The
m = 0 case is a convention, not the formula D / sqrt|m|, which is undefined
there; it is the value the Lean definition `G` takes at m = 0.
Proof: the hypotheses give D >= 0, and G(m, D) >= 0. The cases (ii), (iii) and (iv) below cover every
m (m >= 2D, m <= -D, or -D < m < 2D), with m = 0 handled by the convention in (iv) when D > 0
and in the D = 0 subcase of (ii); case (i) is
the estimate used in (iv). (i) sqrt is 1/2-Holder on [0, inf), so the difference is
<= sqrt|h1+ - h2+| <= sqrt|h1 - h2| <= sqrt(2D) always. (ii) If m >= 2D and m > 0, both
h_i >= m - D >= m/2 > 0, so h_i+ = h_i and |h1 - h2| <= 2D; sqrt is Lipschitz there with
constant 1/(2 sqrt(m/2)), giving
<= 2D / (2 sqrt(m/2)) = sqrt(2) D / sqrt(m) <= 2 D / sqrt(m); and D / sqrt(m) <= sqrt(D/2) < sqrt(D)
when D > 0 (both sides are 0 when D = 0), so min(sqrt D, D/sqrt|m|) = D/sqrt(m) and the difference
is <= 2 G(m, D). The remaining subcase m >= 2D with m = 0 forces D = 0 and h1 = h2 = 0, so the
difference is 0 <= 2 G(0, 0) = 0. (iii) If m <= -D, both h_i <= m + D <= 0, both positive parts are
0 and the difference is 0 <= 2 G(m, D). (iv) If -D < m < 2D and m != 0, then |m| < 2D (so D > 0) and
D / sqrt|m| > sqrt(D/2), so by (i) the difference is <= sqrt(2D) <= 2 min(sqrt D, D/sqrt|m|)
= 2 G(m, D); if m = 0, G(0, D) = sqrt(D) by the convention above and by (i) the difference is
<= sqrt(2D) <= 2 sqrt(D) = 2 G(0, D).
So the bound holds with constant 2 in all cases (the seeded random check above reaches 1.3817, below sqrt 2). Below we absorb the constant into K.

## 3. Abstract deviation recursion (what the proofs use)

(A) Between events: delta_{t+1} <= rho delta_t + b eps, rho in [0, 1)  (incremental exponential stability
    of the expert closed loop off contact, in a suitable norm).
(B) At event step t_j with incoming D_j = delta_{t_j} + eps:
    delta_{t_j + 1} <= rhobar D_j + K G(m_j, D_j),  rhobar >= 1 allowed.
(S) Separation: t_{j+1} - t_j >= tau.
(I) Initial deviation: delta_0 <= b eps / (1 - rho).
The theorems below are statements about this recursion under (A), (B), (S) and (I); they apply to a
physical system only where those assumptions are discharged for it.
Let A0 = b/(1 - rho) + 1 (so the off-contact steady deviation plus one step of error is <= A0 eps).

## 4. Theorem 1 (worst case: order sqrt(eps) when events are well separated, and this is tight)

Upper bound. Under (A), (B), (S) and (I), with 0 <= rho < 1, b, rhobar, K >= 0
and eps >= 0, and with the spacing condition rho^(tau-1) J1 <= A0 eps where
J1 = 2 rhobar A0 eps + K sqrt(2 A0 eps) (for 0 < rho < 1 and eps > 0 this holds
once tau >= 1 + log( J1 / (A0 eps) ) / log(1/rho), which for small eps is about
log(1/eps) / (2 log(1/rho)) steps; the logarithmic form needs rho > 0, while
the spacing condition itself also makes sense at rho = 0), every incoming
D_j <= 2 A0 eps and

    sup_t delta_t <= max(2 rhobar A0 eps + K sqrt(2 A0 eps), A0 eps),

which is O(sqrt(eps)) for eps <= 1, as an upper bound.

[Correction 3, from the Lean check: an earlier draft stated the bound without the max.
Before the first event delta can reach (A0 - 1) eps, so the max with A0 eps is needed, as
the last line of the proof says. Lean: theorem1, theorem1_sqrt.]

Proof. The initial deviation need not be zero: (I) allows any
delta_0 <= b eps / (1 - rho) = (A0 - 1) eps. Off events, (A) preserves the
bound delta_t <= (A0 - 1) eps, since rho (A0 - 1) eps + b eps = (A0 - 1) eps
because b = (A0 - 1)(1 - rho); so before the first event D_1 = delta + eps
<= A0 eps. Induction on j: suppose D_j <= 2 A0 eps. Then
delta_{t_j+1} <= J1 := 2 rhobar A0 eps + K sqrt(2 A0 eps). By (A) over the
tau - 1 steps to the next event,
delta <= rho^(tau-1) J1 + (A0 - 1) eps, so
D_{j+1} <= rho^(tau-1) J1 + A0 eps <= 2 A0 eps by the spacing condition.
Between events delta is at most max(J1, A0 eps): after an event it is at most
J1 and then relaxes towards (A0 - 1) eps, and before the first event it is at
most (A0 - 1) eps. QED.

Lower bound (tightness). Take the 1D wall with a controller for which the apex height h depends
on the action u, and an expert that grazes exactly, so the expert apex height is zero. Suppose
the sensitivity dh/du at the expert action has absolute value at least c > 0. Choose the single
error e before the apex with the sign of that sensitivity and with |e| = eps. The sign matters:
with the opposite sign the apex height would move the other way and the learner would miss the
wall. For small eps, continuity of the sensitivity along the segment from the expert action to
the perturbed action gives a learner apex height h^ of at least c eps / 2. Lemma 1 then gives a
post-event velocity deviation of at least (1 + E) sqrt(2 a_min c eps / 2), where a_min is the lower end of the acceleration range [a_min, a_max] at the apex, which is Omega(sqrt(eps)). The lower bound uses a_min, not an unspecified a in that range.
So no O(eps) worst-case bound holds for this event map under those hand assumptions: an error
of size eps applied at that step with the sign chosen as above, apex sensitivity of absolute
value at least c > 0 with the continuity just stated, and an exact expert graze. This is a hand observation about the single event, not a Lean
statement and not a theorem about chunked policies: whether an eps-sized
error inside a chunk reaches the apex in this form is part of the open
chunking question (Section 7), and no claim is made here for any chunk size.
Simulation: peak max deviation / eps near grazing (|m| <= 3.2e-4) grows by about x2.5-2.9 per decade of eps
(margin_map.json: 1.27, 3.47, 10.18 for E = 0; 2.18, 5.46, 15.52 for E = 0.5, at eps = 1e-3, 1e-4, 1e-5;
corrected Dec 18, the earlier 1.3, 3.3, 9.7 read only every other margin). The same map has a second band at
m = 5.623e-4 and 1e-3. Only at m = 1e-3 is the absolute worst of 200 runs roughly constant over
eps = 1e-3, 1e-4, 1e-5, shrinking only slightly (at E = 0, from 1.565e-3 to 1.370e-3; max Dx/eps
1.56, 13.91, 137.04 for E = 0 and 2.23, 20.75, 205.40 for E = 0.5). At m = 5.623e-4 and E = 0 the
absolute worst is 1.322e-3, 1.027e-4 and 7.835e-5 at the same eps values, a drop by a factor of
about 17, so it is not roughly constant there. The control step in that setting is 0.05 s and the
physics substep is 5 ms; 1e-3 and 5.623e-4 are margins, not steps. Diagnosed Dec 19 as a sampling straddle (sim2/diag_band.py): the
expert's impact falls just after a sampling instant and the learner's just before it, so a feedback loop that
reads velocity sees one run before its impact and the other after. Between the impacts the
sampled velocities differ by about (1+E) times the impact speed. When the effective path from
that jump, through the feedback map and the held input to the deviation over the hold period,
gives a term that does not shrink with D, (B) with fixed constants then fails for all
sufficiently small D, since the right-hand side of (B) tends to zero as D -> 0. A nonzero gain
and a nonzero impact speed are not enough on their own: if the feedback projects the jump away,
or the propagation cancels it, there is no such failure, and zero gain or zero impact speed
also gives none. It has the corner form J_s 1{|s| <= L_phase D} with s the time from the
expert's impact to the nearest sampling instant, D the incoming deviation and L_phase the
coefficient converting a state difference into an impact-time difference (not the corner-gap
gradient bound L_s), where J_s is an upper bound built from gain,
(1+E), impact speed and propagation, so the mean deviation is O(eps) as an upper bound, not
exactly linear, when s has a density (corner term
of theorem2_multi, under (A), (S), (I), the summed event bound, (AC) for each margin, a bounded phase density and rho^(tau-1)L <= 1/2), while the contribution of this term at a single event is at most J_s; no accumulated worst-case bound over many events follows without spacing or contraction control. It is O(1) only when the effective term actually attained is bounded below on straddling geometries. J_s alone gives no matching lower bound. The square-root worst case needs impacts away from sampling
instants.

Proposition 1b (fixed spacing does not suffice, under positivity; added in the tightening pass). Fix
tau, and assume K > 0 and 0 < rho < 1; both are hypotheses of the Lean statement, and without K > 0
the conclusion is false, since K = 0 removes the square-root term. The adversarial trajectory in Lean
has exact grazes (m_j = 0) every tau steps and satisfies (A), (B), (S) and (I) with equality in the
recursion. Along its event subsequence the incoming deviations satisfy D_{j+1} >= rho^(tau-1) K
sqrt(D_j), so the conditional lower iteration bound applies and, once log(1/eps) <= 2^k log 2, that
is after about log2 log2(1/eps) events, for eps small enough that log2 log2(1/eps) is positive, the post-event deviation is at least
K sqrt(min(c, c^2)/2) with c = rho^(tau-1) K, a level independent of eps. So in this abstract model,
with K > 0, 0 < rho < 1 and adversarial exact-graze margins at a fixed spacing, no bound vanishing
with eps follows. Physical realization of those margins is separate. Check (tighten_checks.py, rho = 0.8, rhobar = 1.5,
K = 1, tau = 12, 60 events): sup = 0.121, 0.113, 0.113, 0.113, 0.113 for eps = 1e-4 ... 1e-12, matching the
predicted post-event level rhobar D* + K sqrt(D*) = 0.113. With tau = floor(log(1/eps)/log(1/rho)) + 2 in tighten_checks.py (twice the logarithmic scale
log(1/eps)/(2 log(1/rho)), rounded down, plus two steps; not twice the full spacing threshold of
Theorem 1, which also carries constants),
sup / sqrt(eps) = 2.54, 2.45, 2.45 for eps = 1e-4, 1e-8, 1e-12.

## 5. Theorem 2 (mean deviation at most of order eps under margin anti-concentration, at a fixed separation satisfying the threshold rho^(tau-1)(rhobar + K kappa) <= 1/2)

Assumption (AC). For each event j, conditional on D_j, the margin m_j has a density at most p on [-M, M].
(Corrected in the tightening pass. The first draft conditioned on "everything up to step t_j"; that cannot
hold, because m_j is a function of the expert state at t_j. What the proof needs is the conditional law of
m_j given the incoming deviation D_j.) A sufficient condition: m_j = mt_j + xi_j, where xi_j (for example a
random offset in the wall or object position) has density at most p and is independent of (mt_j, D_j). For that sufficient
condition the offset must be fresh at each event and independent of the base margin mt_j as well
as of the incoming deviation and the past, entering the margin additively with a bounded density;
independence from the incoming deviation and the past alone would not suffice, since the offset
could then cancel the base margin. Merely unseen geometry does not by
itself give it: a fixed object position or surface offset drawn once can be depended on by later
incoming deviations and the past, the margin need not shift additively with it, and its law may have
atoms or an unbounded density. Unseen geometry is heuristic motivation only. (AC) can also fail when
the policy's error before contact is correlated with the contact geometry, for example a vision
policy whose error depends on where the object is. The action errors
e_t may otherwise be adversarial. No assumption M >= sup D is needed (see the key bound below).

Statement. Work on a probability space with a fixed set of event steps. If (A), (B), (S), (I) and (AC) hold, the deviation delta_t is measurable and nonnegative, the margins m_t are measurable, and tau is large enough that rho^(tau-1) (rhobar + K kappa) <= 1/2, with kappa = 4 p sqrt(M) + 1/sqrt(M), then for all t

    E delta_t <= C eps,   where C := max(2 (rhobar + K kappa), 1) A0.

[Correction 3, from the Lean check: an earlier draft defined C as 2 (rhobar + K kappa) A0. That
definition is wrong before the first event, where E delta_t can reach (A0 - 1) eps; with
rhobar = K = 0 the old C is 0 while that pre-event level need not be. The corrected C above is
the one used in the corollary below. It reduces to the old value when rhobar + K kappa >= 1/2.
Lean: theorem2. The key bound
below holds for every D > 0 from G(m, D) <= D / sqrt|m| alone, an estimate that holds only for
m != 0 (at m = 0, G(0, D) = sqrt(D) and D / sqrt|m| is undefined) and hence for almost every m,
which is all the integral uses (Lean: lintegral_G_le_kappa, via G_le_div at m != 0).]

with C independent of eps, T and the number of events N. The required tau does not depend on eps.

Proof. Key bound: E[ G(m_j, D_j) | D_j ] <= kappa D_j for every D_j > 0. For D <= M, the integral
int_{-M}^{M} min( sqrt(D), D / sqrt|m| ) dm = 4 D sqrt(M) - 2 D^(3/2) <= 4 D sqrt(M) (sympy-verified;
the integrand equals G(m, D) for m != 0, hence almost everywhere, so the value at m = 0 does not
affect the integral). For D > M, G(m, D) = sqrt(D) for every m in [-M, M]: for m != 0 the minimum in the
definition is sqrt(D), since D / sqrt|m| >= D / sqrt(M) > sqrt(D), and at m = 0 the value
sqrt(D) is the convention in the definition, so the minimum formula is not read at m = 0.
The integral over [-M, M] is therefore 2 M sqrt(D) <= 2 D sqrt(M) (sympy-verified). The
single point m = 0 does not affect the integral in any case, so the integrand statement
needed here holds almost everywhere on [-M, M] as well. Outside [-M, M],
G <= D / sqrt(M) and the probability is at most 1. Random check over 2e4 pairs (M, D) spanning nine decades:
max E[G] / (kappa D) = 0.662 in that sweep, with margins uniform on [-M, M] so p = 1/(2M) (tighten_checks.py). That is a uniform-margin numerical value, not a value for a general margin distribution. Taking expectations, E delta_{t_j+1} <= (rhobar + K kappa) E D_j;
off events E delta_{t+1} <= rho E delta_t + b eps. Over one gap, E D_{j+1} <= rho^(tau-1) (rhobar + K kappa) E D_j
+ A0 eps <= E D_j / 2 + A0 eps, so E D_j <= 2 A0 eps for all j and the bound on E delta_t follows. QED.

What this does and does not say. The bound is on E delta_t at each time, not on E sup_t delta_t. Combined
with Proposition 1b it gives a sharp contrast inside the abstract model: when
K > 0 and 0 < rho < 1, at a fixed spacing with adversarial exact-graze margins
the worst case reaches an eps-independent level after about
log2 log2(1/eps) events, for eps small enough that log2 log2(1/eps) is positive (with K = 0 there is no square-root term and no such
conclusion), while under (AC) and the threshold above the mean deviation is O(eps) as an upper bound. Check (tighten_checks.py, same constants, tau = 12,
60 events, margins uniform on [-0.5, 0.5]): max_t E delta_t / eps = 37.7, 38.6, 38.8, 39.4 for
eps = 1e-4 ... 1e-10, and the fraction of runs ending above sqrt(eps) falls roughly in proportion to eps (2.3e-2, 2.3e-4, 1e-5, 0).

Corollary (imitation gap). If C, eps >= 0, L_c >= 0, the deviation process is measurable and
nonnegative, every per-step mean deviation is at most C eps, and the cost difference satisfies
|cL_t - cE_t| <= L_c delta_t pointwise at every step, then
E|sum_{t<T} (cL_t - cE_t)| <= L_c C T eps as an upper bound. The pointwise cost bound is the
hypothesis. It follows when the per-step cost is L_c-Lipschitz in the state and delta_t bounds the
state distance, but Lipschitz cost alone, without that link to delta_t, is not the statement.

Tail. Take margins with density at most p on [-M, M], with p >= 0 and M > 0, and take
0 < D <= M. The ratio statements below need D > 0. For |m| > D the
ratio G/D equals |m|^(-1/2), apart from the single point m = 0. For y with
M^(-1/2) < y < D^(-1/2), the event G/D > y is the event |m| < y^-2, and y^-2 lies inside
the margin support [-M, M], so P(G/D > y) <= 2p / y^2. The upper bound alone does not give attainment in order. Attainment in
order needs the margin density to be comparable to p on the whole interval [-y^-2, y^-2] for the
y in the range above, not merely bounded above by p or comparable at a point. With that
comparability on that interval, the tail is comparable to y^-2 on that range of y, a Pareto tail
with index 2 there. It is
cut off at the worst case G/D = D^(-1/2), and for y at or below M^(-1/2) the probability is
not given by the y^-2 formula, since y^-2 then reaches outside the support. The second
moment carries a log on the same range: for D <= M, the integral over [-M, M] of
min(D, D^2/|m|) dm, with the integrand at m = 0 read as D, equals
2 D^2 (1 + log(M/D)) (sympy). Simulation: in e1.json, with margins spread over +-2 percent
at E = 0 and eps = 1e-5, the fitted Dx tail index is 2.07 at k = 10 and 2.75 at k = 1.
Those are fitted indices for that run, not a proved tail index for other E, k or eps. In the
same file the mean Dx/eps at E = 0 and k = 1 stays at 0.40-0.42 from eps = 1e-2 to 1e-5.

## 6. Proposition 3 (no compounding beyond the uniform bound across events separated enough for Theorem 1; conditional exponent loss only under the step inequalities)

Separated events. Under Theorem 1's separation condition, the incoming deviation before each
event is brought back to at most the off-contact level in the bound, not exactly to that level.
Every post-event deviation is therefore bounded by the same uniform bound J1,
whatever the number of events. That bound is not domination by the largest actual jump. Simulation
(e2, 4 taps): worst case of Dx/eps for 1 vs 4 grazing taps 9.8 vs 11.3 (E = 0; two taps already 11.3), 14.9 vs 17.2 (E = 0.5); final-state
deviation summaries nearly unchanged: for N_g <= 3 within 1e-10 relative of N_g = 0, while at
N_g = 4 the mean differs by about 1.7e-6 in Dx/eps units (about 1.3e-5 relative, E = 0, k = 1)
and the saved quantiles by up to about 1.6e-4 relative.

Close events. Proposition 3 is a conditional iteration statement, not a consequence of the abstract
recursion alone. With c, C, eps > 0: if a deviation sequence satisfies
x_{j+1} >= c sqrt(x_j) at every step with x_0 >= eps, then
x_n >= c^(2 - 2^(1-n)) eps^(2^-n); if it satisfies x_{j+1} <= C sqrt(x_j) at
every step with 0 <= x_0 <= eps, then x_n <= C^(2 - 2^(1-n)) eps^(2^-n). In either conditional case the Holder exponent
in the bound halves per step. But (B) alone does not give either step inequality for close grazes:
for |m| >= c > 0, G(m, D) equals D/sqrt|m| only when D <= |m| and equals sqrt(D) when D > |m|,
with G(m, D) <= D/sqrt(c) in both cases, and with K = 0 there is no square-root term at all. The adversarial trajectory of Proposition 1b does satisfy a lower step inequality along
its event subsequence, but its deviation is not asserted to equal the lower bound. Whether a physical
task produces sequences satisfying such a step inequality is a separate modelling question. The
one-step sign statement below does not settle it, because it does not compare the learner's kick with
the expert's.

Proposition 3b (one-step sign statement; added Dec 18 after the physical test). Write the learner's
margin at the next event as h^_{j+1} = m_{j+1} + l_{j+1} + gamma_j sqrt(h^_j+) + r_j, where
l_{j+1} is the part carried linearly from the ordinary deviation, gamma_j sqrt(h^_j+) is the part
carried from the learner's impact impulse at event j, and r_j is one exact remainder term, the same
term on both sides of the comparison below. Writing O(D_j) on both sides would not be valid, since
two O(D_j) terms need not be equal or ordered. If gamma_j <= 0, then
sqrt(h^_{j+1}+) <= sqrt((m_{j+1} + l_{j+1} + r_j)+). That is an algebraic comparison between two
expressions for the learner's margin, with the identical remainder r_j in both. It is not a comparison with the expert. If both runs' next margins were written in the same form, with s_L and s_E the
learner's and expert's square-root kicks, then gamma_j (s_L - s_E) would be
one contribution to the difference between the two next margins, alongside
linear and remainder terms; the deviation after the next event depends on the
square roots of those margins, not on that contribution or on the sign of
gamma_j alone, and nothing here bounds the margin difference. No multi-event claim follows
from the sign alone, in either direction: not that non-positive coupling throughout keeps the worst
case at order sqrt(eps), and not that a larger expert kick produces a larger deviation from an
eps-sized start. Either claim would require control of the expert's kick against the learner's at
every event, with remainder and spacing control, and no such control is proved or assumed here. If
gamma_j > 0, the learner's next square root is
sqrt((m_{j+1} + l_{j+1} + r_j + gamma_j sqrt(h^_j+))^+). At an exact graze
(m_{j+1} + l_{j+1} + r_j = 0) it has the fourth-root form sqrt(gamma_j) (h^_j+)^(1/4) in
the Lean statement. As h_j -> 0+, if m_{j+1} + l_{j+1} + r_j = c sqrt(h_j^+) + o(sqrt(h_j^+)) with c + gamma > 0, the next square root is likewise of order (h_j^+)^(1/4). For a fixed positive value of
m_{j+1} + l_{j+1} + r_j it instead tends to the square root of that value as h^_j -> 0. In the tested 1D setups, repeated contacts with the same wall
under an overdamped controller give gamma < 0, while contacts on opposite walls give gamma > 0.
Those tests use exact expert grazes and learner overshoots, so they do not test the expert-kick case.
Physical test (sim2/close_contacts.py, close_coupling.py, two_walls.py; exact event simulator; 5 taps tuned so
the expert grazes exactly; Gaussian action noise; exponent of the max over 300 seeds fitted over eps = 1e-4..1e-8):
- One wall, overdamped control: measured gamma/deviation = -0.23 (0.5 s spacing) and -0.03 (1.0 s), exactly
  linear over offsets 1e-10..1e-4. Exponent per tap 0.50, 0.50, 0.50, 0.52, 0.53 at 0.5 s spacing: no chaining.
- Two opposite walls, alternating taps: exponent per tap 0.50, 0.28, 0.13, 0.06, 0.01 (1.0 s spacing, E = 0)
  and 0.50, 0.26, 0.14, 0.09, 0.05 (0.5 s), against the conditional-iteration exponents 0.5, 0.25, 0.125, 0.0625, 0.03125, until the
  deviation saturates at an eps-independent level (max deviation / eps reaches 1.9e6 at eps = 1e-8). With E = 0.5
  the same pattern: 0.51, 0.27, 0.11, 0.01, 0.00. With 4 s spacing: 0.503 to 0.517 for every tap (separated, no chaining in this setup).
- Same setups with margins spread +-2% (the average case): exponent of the mean deviation 1.00 to 1.13 over the full saved table (`sim2/two_walls.json` spread rows), and mean deviation / eps 0.317 to 5.105 over that table; narrower ranges quoted earlier were subset or endpoint readings.
- Prior work (quick check, Dec 18): how the square-root term propagates through later iterates of an impact map
  is studied in dynamics; Simpson & Ghosh (arXiv 2602.22797, Feb 2026) treat resonant cases where it vanishes in
  some iterate. That is related and gets credit. No learning or imitation result using this one-step sign statement turned up (two web searches; no Google Scholar).
- Not settled: a single wall under a lightly damped (ringing) controller. One deterministic coupling measurement
  gave gamma > 0, but tuning exact grazes failed for later taps and a noisy two-tap check showed no chaining, so
  the sign there is unresolved. Ringing makes "the next contact" ill-defined in this tap model.

## 7. Action chunks (open)

Whether Theorems 1 and 2 carry over to open-loop chunks of length k by replacing eps with
C_k eps is open. In that proposed replacement lambda_ol >= 0 would be a per-step open-loop growth
factor for the deviation inside a chunk, a modelling quantity not defined or bounded by Theorems 1
and 2, and C_k = sum_{i<k} lambda_ol^i would collect its powers over the chunk. Whether that
replacement is valid is
open, and no such replacement is claimed here. The hand argument for it has three gaps. Decay:
(A) is contraction under feedback between events, and inside an open-loop chunk there is no
feedback, so the deviation at a chunk start need not be of order eps (after an event it can be of
order sqrt(eps)) and nothing here shows that chunk starts restore (I) or the spacing condition of
Theorem 1. Spacing: (S) counts steps between events, but with chunks it also matters where events
fall inside a chunk, and no spacing condition in those terms is proved. Anti-concentration: (AC)
is a density for each margin given the incoming deviation, and fixing a whole chunk of actions in
advance changes that conditional law, so (AC) inside a chunk, and the threshold
rho^(tau-1)(rhobar + K kappa) <= 1/2 at the new constant, would have to be rechecked. Until those
points are settled the worst- and average-case theorems are not claimed for chunked policies, with
or without the constant C_k. What remains is the simulation below and one elementary observation:
restarting the chunk after an impact cannot change that impact, which has already happened. The
jump itself depends on the two runs' margins and apex heights and on the impact geometry, not on
the incoming deviation D_j alone. Restarting only shortens open-loop propagation afterwards. Simulation (e3, grazing window, eps = 1e-5): at E = 0, mean deviation / eps is 2.01 (k = 1),
4.30 (k = 10 fixed) and 3.32 (k = 10 restart), and the worst robust velocity deviation divided
by eps is unchanged by restarting, at 112.5 in both cases, so that velocity deviation is about
1.12e-3 at eps = 1e-5. At E = 0.5, same window and eps, the k = 10 mean is 6.42 fixed and
4.94 restarted, and the worst robust velocity deviation over eps is 169.9 with or without
restarting.

## 8. Known gaps and open points

- Chatter. On a bouncy wall a pressed contact produces a Zeno sequence of bounces whose apex heights fall
  geometrically, so margins pile up near zero, in which case the density assumption can fail; no claim is made that it must fail in every such system. This plausibly explains the
  heavier tail measured for E = 0.5 (fitted index about 1.0 instead of 2). Not proved; needs a separate result.
- Lemma 1 is proved here for locally constant acceleration; the general smooth case is the classical
  discontinuity mapping, cited, not re-derived.
- The anti-concentration assumption is a statement about the task distribution (initial states, object
  positions). It needs checking on real contact datasets.
- Simulator note: v1 of the simulator missed impacts shallower than about 1e-5 (it checked only the end of
  each substep). Fixed Dec 18. The sim2 experiments quoted in this draft
  (margin map, e1, e2, e3 and the close-contact runs) were rerun with the
  fixed simulator and the numbers above are from the fix; that rerun did not
  cover the later sim3-sim8 experiments, whose provenance is recorded in
  their own RESULTS.md files and in the manuscript's reproducibility table.
- Prior-work gaps: the Google Scholar check and the Semantic Scholar citer sweep of arXiv 2301.11187
  that were outstanding when this draft was written were later done (CLEARANCE.md Checks 5-7 on
  Dec 18, 2026, and the Google Scholar, arXiv and web rerun in Check 11 on Dec 19, 2026; Semantic
  Scholar and OpenAlex were last checked on Dec 18, 2026). The standing gaps are those in
  CLEARANCE.md: indexes lag by weeks, title/snippet scans can miss a result buried in a body,
  scoop risk is high because the groups that posed the problem expect the extension, and
  checks 1, 3, 4, 6 and 7 are to be repeated before any new submission.
