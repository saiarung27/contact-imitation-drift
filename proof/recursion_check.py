"""Monte Carlo of the abstract recursion (A),(B),(S): checks Theorems 1-2 and the clustered-event exponent."""
import numpy as np
rho, rhobar, b, K, tau, N = 0.8, 1.5, 1.0, 1.0, 40, 10
rng = np.random.default_rng(0)
for eps in (1e-3, 1e-4, 1e-5, 1e-6):
    R = 200000; d = np.zeros(R); worst_path = 0.0; sup = np.zeros(R)
    for j in range(N):
        for _ in range(tau - 1):
            d = rho*d + b*eps; sup = np.maximum(sup, d)
        D = d + eps; m = rng.uniform(-0.5, 0.5, R)             # density p = 1 on [-M, M], M = 0.5
        G = np.minimum(np.sqrt(D), D/np.sqrt(np.abs(m)))
        d = rhobar*D + K*G; sup = np.maximum(sup, d)
    # adversarial worst case: margin exactly 0 at every event
    dw = 0.0; supw = 0.0
    for j in range(N):
        for _ in range(tau - 1):
            dw = rho*dw + b*eps; supw = max(supw, dw)
        D = dw + eps; dw = rhobar*D + K*np.sqrt(D); supw = max(supw, dw)
    print(f"eps={eps:.0e}: mean sup/eps {sup.mean()/eps:6.2f}  p99.9 sup/eps {np.quantile(sup,0.999)/eps:8.2f}  adversarial sup/eps {supw/eps:8.1f}  adversarial sup/sqrt(eps) {supw/np.sqrt(eps):.2f}")
print("clustered events (tau=1, margins 0), eps=1e-8:")
exponents = []
for n_ev in range(1, 6):
    dd = 1e-8
    for _ in range(n_ev): dd = K*np.sqrt(dd)
    exponent = np.log(dd) / np.log(1e-8)
    exponents.append(exponent)
    print(f"  after {n_ev} back-to-back grazes: deviation {dd:.3e}  ~ eps^{exponent:.3f} (predicted 2^-{n_ev} = {2**-n_ev:.3f})")

# Quoted halving exponents are asserted so reproduce.sh fails if they change.
for exponent, quoted in zip(exponents[1:], (0.25, 0.125, 0.0625, 0.03125)):
    assert abs(exponent - quoted) < 0.0005, (exponent, quoted)
print("recursion quoted exponents asserted")
