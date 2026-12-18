"""Does the jam/insert band pattern survive a halved time step, softer contacts and the default solver?"""
import numpy as np
from mjslot import Slot, B
z0=B+0.02; th=np.radians(8); xs=np.linspace(-0.004,0.004,160)
for label,kw in [("dt 0.0005 tight (baseline)",{}),("dt 0.00025 tight",dict(dt=0.00025)),("solref 0.005",dict(solref="0.005 1")),("default solver",dict(tight=False)),("noslip 20",dict(noslip=20))]:
    S=Slot(C=0.005,mu=1.0,**kw)
    s="".join('J' if S.run(x,z0,th,T=80)[0][-1,1]-B>-0.5 else '.' for x in xs)
    print(f"{label:28s} {s}",flush=True)
