"""Symbolic and numeric checks of the 1D proof steps. These are checks, not a formal proof; the corresponding statements are proved in Lean (see ContactDrift/). Every identity printed below is also asserted, so a failure exits nonzero."""
import sympy as sp, numpy as np
a, h, E, s, D, M, m, y, p = sp.symbols('a h E s Delta M m y p', positive=True)
# Lemma 1: apex at time 0 with height h above the wall (wall at x=0), constant acceleration -a.
tau = sp.sqrt(2*h/a)                     # impact happens at time -tau
x_free = lambda t: h - a*t**2/2
v_free = lambda t: -a*t
assert sp.simplify(x_free(-tau)) == 0
vimp = sp.simplify(v_free(-tau)); assert sp.simplify(vimp - sp.sqrt(2*a*h)) == 0
# after impact at t=-tau: v = -E*vimp, then free flight; evaluate at t = s > 0
T = s + tau
x_hit = -E*vimp*T - a*T**2/2
v_hit = -E*vimp - a*T
dv = sp.simplify(v_hit - v_free(s)); dx = sp.simplify(sp.expand(x_hit - x_free(s)))
assert sp.simplify(dv + (1+E)*sp.sqrt(2*a*h)) == 0
print("dv =", sp.factor(dv), " target -(1+E)sqrt(2ah): True")
assert sp.simplify(dx + (1+E)*(sp.sqrt(2*a*h)*s + 2*h)) == 0
print("dx =", sp.simplify(dx), " target -(1+E)(sqrt(2ah) s + 2h): True")
# Integral bound for the expectation step: int_{-M}^{M} min(sqrt(D), D/sqrt|m|) dm, D<=M
I = 2*(sp.integrate(sp.sqrt(D), (m, 0, D)) + sp.integrate(D/sp.sqrt(m), (m, D, M)))
assert sp.simplify(I - (4*D*sp.sqrt(M) - 2*D**sp.Rational(3, 2))) == 0
print("first moment integral =", sp.simplify(I), "; equals 4 D sqrt(M) - 2 D^(3/2): True")
I2 = 2*(sp.integrate(D, (m, 0, D)) + sp.integrate(D**2/m, (m, D, M)))
assert sp.simplify(I2 - 2*D**2*(1 + sp.log(M/D))) == 0
print("second moment integral =", sp.simplify(I2), "; equals 2 D^2 (1 + log(M/D)): True")
# Case lemma: |sqrt(h1+) - sqrt(h2+)| <= sqrt(2) * min(sqrt(D), D/sqrt|m0|) when |h_i - m0| <= D
rng = np.random.default_rng(0); worst = 0
for _ in range(200000):
    m0 = rng.normal()*10**rng.uniform(-6, 0); Dd = 10**rng.uniform(-7, 0)
    h1, h2 = m0 + Dd*rng.uniform(-1, 1), m0 + Dd*rng.uniform(-1, 1)
    lhs = abs(np.sqrt(max(h1, 0)) - np.sqrt(max(h2, 0)))
    rhs = min(np.sqrt(Dd), Dd/np.sqrt(abs(m0)))
    worst = max(worst, lhs/rhs)
assert worst <= np.sqrt(2), worst
print("max ratio |sqrt(h1+)-sqrt(h2+)| / min(sqrt D, D/sqrt|m|) over 2e5 random cases:", round(worst, 4), "(claim <= sqrt2 = 1.4142): True")
