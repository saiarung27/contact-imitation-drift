"""Just above MuJoCo's zero-force depth h*: is the onset continuous? Prediction from the reference-acceleration rule:
force ~ max(0, k*depth - a), so the impulse grows like (h - h*)^(3/2). k = 1e8, no damping, h* from mj_threshold."""
import numpy as np, json, mj1d as M
TAPD = 1.0; NS = int(round((M.T0 + TAPD + 1.0)/M.DT)); DTE = 1e-5
hstar = json.load(open("mj_threshold.json"))["k1e+08_b0"]["threshold"]
free = M.Sim(5.0, 5.0, walls_on=False, dt=DTE); Xf, fine = free.run([1.0], TAPD, NS, record_fine=True); apex = M.apex_of(fine, DTE)
for dl in [1e-1, 3e-2, 1e-2, 3e-3, 1e-3]:
    h = hstar*(1 + dl)
    X, _ = M.Sim(apex + M.RAD - h, 5.0, (-1e8, 0.0), (0.9999, 0.9999, 0.001, 0.5, 2), dt=DTE).run([1.0], TAPD, NS)
    D = np.abs(X - Xf).max(); print(f"h = h*(1+{dl:g}): D = {D:.3e}, D/(h-h*)^1.5 = {D/(h-hstar)**1.5:.3g}", flush=True)
