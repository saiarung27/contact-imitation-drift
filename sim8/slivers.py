import numpy as np, sys, json
from mjslot import Slot, B
S=Slot(C=0.005,mu=1.0); z0=B+0.02; th=np.radians(8)
f=lambda x: S.run(x,z0,th,T=80)[0][-1,1]-B
base=-0.000390625
s="".join('J' if f(base+k*1e-13)>-0.5 else '.' for k in range(-40,41)); print("steps 1e-13 around -0.000390625:", s, flush=True)
rng=np.random.default_rng(0); xs=np.sort(rng.uniform(-0.0006,0.0,400))
d=np.array([f(x) for x in xs]); J=d>-0.5
print("random 400 points in [-6e-4,0]:"); print("".join('J' if j else '.' for j in J))
np.save("slivers_random.npy", np.c_[xs,d])
