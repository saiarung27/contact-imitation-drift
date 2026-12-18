import numpy as np, sys
from mjslot import Slot, B
S=Slot(C=0.005,mu=1.0); z0=B+0.02; th=np.radians(8)
f=lambda x: S.run(x,z0,th,T=80)[0][-1,1]-B
lo,hi=float(sys.argv[1]),float(sys.argv[2])
rng=np.random.default_rng(0); xs=np.sort(rng.uniform(lo,hi,400)); d=np.array([f(x) for x in xs])
print("".join('J' if v>-0.5 else '.' for v in d)); np.save(f"slivers2_{lo}_{hi}.npy",np.c_[xs,d])
b=float(sys.argv[3]); print("1e-13 steps around",b,":","".join('J' if f(b+k*1e-13)>-0.5 else '.' for k in range(-40,41)))
