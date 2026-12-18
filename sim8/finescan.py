import numpy as np, sys
from mjslot import Slot, B
mu=float(sys.argv[1]); th=np.radians(float(sys.argv[2])); lo,hi,n=float(sys.argv[3]),float(sys.argv[4]),int(sys.argv[5])
S=Slot(C=0.005,mu=mu); z0=B+0.02
Q1,_=S.run(-0.0004,z0,th,T=80); Q2,_=S.run(-0.0004,z0,th,T=80); print("repeat identical:", np.array_equal(Q1,Q2))
out=[]
for x in np.linspace(lo,hi,n):
    Q,_=S.run(x,z0,th,T=80); out.append((x,Q[-1,1]-B,np.degrees(Q[-1,2])))
s="".join('J' if d>-0.5 else '.' for _,d,_ in out); print(s)
np.save(f"finescan_mu{mu}_th{sys.argv[2]}_{lo}_{hi}.npy",np.array(out))
