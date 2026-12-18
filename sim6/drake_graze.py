"""Square-root law in Drake (compliant point contact, Hunt-Crossley). Same tap as sim5/mj_graze.py: the wall is
placed so the free apex passes it by h; D(h) = max over 20 Hz samples of |x_wall - x_free|.
Prediction for a compliant contact whose force grows from zero with penetration: D ~ sqrt(h) for h >> a/k, and
D ~ h^(3/2) (impulse ~ k h^(3/2) a^(-1/2)) for h << a/k, with no dead zone. Usage: python3 drake_graze.py k d"""
import numpy as np, json, sys, time, drake1d as Dk, mj1d as M
k, d = float(sys.argv[1]), float(sys.argv[2])
TAPD = 1.0; NS = int(round((M.T0 + TAPD + 1.0)/M.DT))
APEX, TAPEX, ACC = 0.856734287814, 1.60046, 18.822      # from drake_selftest.py (free run)
H = np.logspace(-10, -2, 33); D = []; t0 = time.time()
for h in H:
    w = 2*np.sqrt(8*h/ACC) + 4/np.sqrt(k) + 3e-3
    hs = min(1e-6, np.sqrt(2*h/ACC)/20, 0.05/np.sqrt(k))
    win = (TAPEX - w, TAPEX + w)
    Xf, _ = Dk.DrakeSim(5.0, walls_on=False).run([1.0], TAPD, NS, window=win, h_small=hs)
    Xw, _ = Dk.DrakeSim(APEX + M.RAD - h, k=k, d=d).run([1.0], TAPD, NS, window=win, h_small=hs)
    D.append(np.abs(Xw - Xf).max())
    print(f"h={h:.3e} D={D[-1]:.4e} D/sqrt(h)={D[-1]/np.sqrt(h):.4g} D/h^1.5={D[-1]/h**1.5:.4g} ({time.time()-t0:.0f}s)", flush=True)
D = np.array(D); sl = np.diff(np.log(D))/np.diff(np.log(H))
print("local slope:", " ".join(f"{x:.2f}" for x in sl), f"\ncrossover a/k = {ACC/k:.2e}")
json.dump(dict(k=k, d=d, H=H.tolist(), D=D.tolist(), local_slope=sl.tolist(), a_over_k=ACC/k),
          open(f"drake_graze_k{k:g}_d{d:g}.json", "w"), indent=1)
