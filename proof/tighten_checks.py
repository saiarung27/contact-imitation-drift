"""Checks for the Dec 18 tightening pass.
(1) The kappa bound E[G|D] <= kappa D holds for every D, including D >= M (so 'M >= sup D' is not needed).
(2) Worst case with a FIXED event separation tau: adversarial margins drive the deviation to an
    eps-independent level, so Theorem 1's log(1/eps) separation is needed, not an artifact.
(3) The mean deviation (Theorem 2) at the same fixed tau is at most of order eps as an upper bound under (AC) and the spacing threshold, not exactly linear in eps.
"""
import numpy as np, sympy as sp

# np.trapezoid is numpy >= 2.0; np.trapz is the same rule on older numpy.
# Choose lazily: getattr(np, 'trapezoid', np.trapz) would evaluate np.trapz
# even on numpy >= 2.0, where that alias is deprecated.
_trapezoid = np.trapezoid if hasattr(np, 'trapezoid') else np.trapz

D, M, m = sp.symbols('D M m', positive=True)
# D >= M: on |m| <= M, D/sqrt|m| >= D/sqrt(M) >= sqrt(D), so min = sqrt(D)
I_big = 2*M*sp.sqrt(D)
print("(1) D>=M: 2 M sqrt(D) <= 2 D sqrt(M) ?", sp.simplify((2*D*sp.sqrt(M) - I_big).subs(D, M*(1+sp.Symbol('s', positive=True)))) )
# numeric sweep of the exact integral over m in [-M, M] against kappa*D, p = 1/(2M) (uniform), any D
rng = np.random.default_rng(1)
worst = 0.0
for _ in range(20000):
    Mv = 10**rng.uniform(-3, 1); Dv = Mv*10**rng.uniform(-6, 3); p = 1/(2*Mv)
    ms = np.linspace(-Mv, Mv, 4000)
    Gv = np.minimum(np.sqrt(Dv), Dv/np.sqrt(np.abs(ms)))
    EG = _trapezoid(Gv, ms)*p
    kappa = 4*p*np.sqrt(Mv) + 1/np.sqrt(Mv)
    worst = max(worst, EG/(kappa*Dv))
print(f"(1) max over random (M, D) of E[G]/(kappa D) = {worst:.3f}  (must be <= 1)")

rho, rhobar, b, K = 0.8, 1.5, 1.0, 1.0
A0 = b/(1-rho) + 1
def adversarial(eps, tau, N):
    d = 0.0; sup = 0.0
    for _ in range(N):
        for _ in range(tau-1):
            d = rho*d + b*eps; sup = max(sup, d)
        Dj = d + eps; d = rhobar*Dj + K*np.sqrt(Dj); sup = max(sup, d)
    return sup
print("(2) adversarial sup, fixed tau = 12, N = 60 events:")
for eps in (1e-4, 1e-6, 1e-8, 1e-10, 1e-12):
    s = adversarial(eps, 12, 60)
    print(f"    eps={eps:.0e}: sup = {s:.4f}   sup/sqrt(eps) = {s/np.sqrt(eps):10.1f}")
r = rho**11
D_star = (r*K/(1-r*rhobar))**2
print(f"    predicted incoming fixed point D* ~ (r K/(1 - r rhobar))^2 = {D_star:.4f}; "
      f"predicted post-event level rhobar D* + K sqrt(D*) = {rhobar*D_star + K*np.sqrt(D_star):.4f}")
print("(2b) tau needed for the sqrt(eps) regime, ~ log(1/eps)/(2 log(1/rho)):")
for eps in (1e-4, 1e-8, 1e-12):
    print(f"    eps={eps:.0e}: {np.log(1/eps)/(2*np.log(1/rho)):.1f} steps; sup/sqrt(eps) at tau=2x that: "
          f"{adversarial(eps, int(2*np.log(1/eps)/(2*np.log(1/rho)))+2, 60)/np.sqrt(eps):.2f}")

print("(3) expectation, fixed tau = 12, N = 60, margins uniform on [-0.5, 0.5]:")
for eps in (1e-4, 1e-6, 1e-8, 1e-10):
    R = 100000; d = np.zeros(R); mean_sup_t = 0.0
    for _ in range(60):
        for _ in range(11):
            d = rho*d + b*eps; mean_sup_t = max(mean_sup_t, d.mean())
        Dj = d + eps; mm = rng.uniform(-0.5, 0.5, R)
        d = rhobar*Dj + K*np.minimum(np.sqrt(Dj), Dj/np.sqrt(np.abs(mm))); mean_sup_t = max(mean_sup_t, d.mean())
    print(f"    eps={eps:.0e}: max_t E delta_t / eps = {mean_sup_t/eps:7.2f}   P(delta_end > sqrt eps) = {(d > np.sqrt(eps)).mean():.2e}")
