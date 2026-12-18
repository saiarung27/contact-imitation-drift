import numpy as np, time, sys
from mjslot import Slot, B
mu = float(sys.argv[1]); S = Slot(C=0.005, mu=mu)
z0 = B + 0.02
t=time.time()
for th_deg in [0, 2, 4, 6, 8, 10, 12, 15]:
    row=[]
    for x0 in [-0.025,-0.015,-0.005,0.005,0.015,0.025]:
        Q, NC = S.run(x0, z0, np.radians(th_deg), T=80)
        row.append(f"{Q[-1,1]-B:+.3f}/{np.degrees(Q[-1,2]):+.1f}")
    print(f"th0={th_deg:2d}:", "  ".join(row), flush=True)
print("time", time.time()-t)
