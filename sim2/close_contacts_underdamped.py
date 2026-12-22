"""One wall, lightly damped controller (KD = 1, FB_V = 0), spacing 0.5 s and 1.0 s, where close_coupling_underdamped.py
measured coupling +1.19 and -0.79. Question: does the fitted exponent roughly halve per tap at 0.5 s and stay near 1/2 at 1.0 s in this setup? The sign alone does not imply either.
"""
import numpy as np, json
import exact_sim as S
S.KD = 1.0; S.FB_V = 0.0
from close_contacts import run
eps_list = [1e-4, 1e-5, 1e-6, 1e-7, 1e-8]; N = 5; out = {}
for tap_d in (0.5, 1.0):
    g, res = run(tap_d, N, 0.0, eps_list, R=300)
    T = S.horizon(N)
    pk = S.free_peaks(g[None, :], N)[0] - S.W
    le = np.log10(eps_list)
    amax = [np.polyfit(le, np.log10([res[e]['max'][j] for e in eps_list]), 1)[0] for j in range(N)]
    print(f"underdamped, one wall, spacing {tap_d}s, amps {np.round(g,3)}, expert free peaks - W {np.array2string(pk, precision=1)}")
    print("   exponent of max dev per tap:", " ".join(f"{a:.3f}" for a in amax))
    for e in eps_list:
        print(f"   eps={e:.0e} max/eps:", " ".join(f"{v:10.1f}" for v in res[e]['max']/e))
    out[str(tap_d)] = dict(amps=g.tolist(), alpha_max=amax, peaks_minus_W=pk.tolist())
json.dump(out, open("close_contacts_underdamped.json", "w"), indent=1)
