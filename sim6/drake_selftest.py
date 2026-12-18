import numpy as np, time, drake1d as Dk, mj1d as M
TAPD = 1.0; NS = int(round((M.T0 + TAPD + 1.0)/M.DT))
t = time.time()
s = Dk.DrakeSim(5.0, walls_on=False)
X, rec = s.run([1.0], TAPD, NS, window=(1.3, 1.8), h_small=1e-5, fine=(1.3, 1.8, 1e-5))
rec = np.array(rec); i = int(np.argmax(rec[:, 1]))
y0, y1, y2 = rec[i-1:i+2, 1]; apex = y1 - 0.125*(y2-y0)**2/(y0-2*y1+y2); acc = -(y0-2*y1+y2)/1e-10
print(f"Drake free apex {apex:.12f} at t={rec[i,0]:.5f}, deceleration {acc:.3f}  ({time.time()-t:.1f}s)")
mjf = M.Sim(5.0, 5.0, walls_on=False, dt=1e-5); Xm, fine = mjf.run([1.0], TAPD, NS, record_fine=True)
print("MuJoCo free apex", f"{M.apex_of(fine, 1e-5):.12f}", " max |X_drake - X_mujoco| at 20 Hz samples:", np.abs(X - Xm).max())
