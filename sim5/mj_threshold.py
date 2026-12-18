"""Find the exact grazing depth below which MuJoCo produces no contact force at all, and compare it with a/k.
Bisection on the wall offset h between 'D == 0' and 'D > 0'. Same tap and body as mj_graze.py."""
import numpy as np, json, mj1d as M
TAPD = 1.0; AMP = 1.0; NS = int(round((M.T0 + TAPD + 1.0)/M.DT)); DTE = 1e-5
free = M.Sim(5.0, 5.0, walls_on=False, dt=DTE)
Xf, fine = free.run([AMP], TAPD, NS, record_fine=True)
apex = M.apex_of(fine, DTE); i = int(np.argmax(fine)); a = -(fine[i+1]-2*fine[i]+fine[i-1])/DTE**2
out = {}
for k, b in [(1e8, 0.0), (1e6, 0.0), (1e4, 0.0), (1e6, 200.0)]:
    def D(h):
        s = M.Sim(apex + M.RAD - h, 5.0, (-k, -b), (0.9999, 0.9999, 0.001, 0.5, 2), dt=DTE)
        X, _ = s.run([AMP], TAPD, NS); return np.abs(X - Xf).max()
    lo, hi = 0.1*a/k, 10*a/k
    assert D(lo) == 0 and D(hi) > 0
    for _ in range(14):
        mid = np.sqrt(lo*hi)
        if D(mid) == 0: lo = mid
        else: hi = mid
    out[f"k{k:g}_b{b:g}"] = dict(threshold=hi, a_over_k=a/k, ratio=hi/(a/k))
    print(f"k={k:g} b={b:g}: zero-force threshold {hi:.4e}, a/k {a/k:.4e}, ratio {hi/(a/k):.4f}", flush=True)
json.dump(out, open("mj_threshold.json", "w"), indent=1)
