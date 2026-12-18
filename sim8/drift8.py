"""Wedging test: drift of the tight-slot insertion after a one-step action perturbation.
Population: start offsets x0 uniform in [XL, XH], tilt TH0 deg. Perturbation eps*v at control step KP_ (before first contact),
v a fixed random unit vector per start (x, z target in m, tilt target in rad). Deviation = max over time of
sqrt(dx^2 + dz^2 + (B dth)^2). Outcome: jammed if the final bottom depth is above -0.5."""
import numpy as np, json, sys, time
from mjslot import Slot, B
mu=float(sys.argv[1]); TH0=float(sys.argv[2]); XL,XH=float(sys.argv[3]),float(sys.argv[4]); N=int(sys.argv[5]); T=int(sys.argv[6]) if len(sys.argv)>6 else 80
KP_=2; EPS=[1e-10,1e-9,1e-8,1e-7,1e-6,1e-5,1e-4,1e-3,1e-2]
S=Slot(C=0.005,mu=mu); z0=B+0.02; th0=np.radians(TH0); rng=np.random.default_rng(7)
xs=rng.uniform(XL,XH,N); V=rng.standard_normal((N,3)); V/=np.linalg.norm(V,axis=1,keepdims=True)
dev=np.zeros((N,len(EPS))); flip=np.zeros((N,len(EPS)),bool); jam0=np.zeros(N,bool); t0=time.time()
for i,x in enumerate(xs):
    Q0,_=S.run(x,z0,th0,T=T); jam0[i]=Q0[-1,1]-B>-0.5
    for j,e in enumerate(EPS):
        Q,_=S.run(x,z0,th0,T=T,pert=(KP_,e*V[i]))
        dev[i,j]=np.sqrt(((Q[:,:2]-Q0[:,:2])**2).sum(1)+(B*(Q[:,2]-Q0[:,2]))**2).max()
        flip[i,j]=(Q[-1,1]-B>-0.5)!=jam0[i]
    if (i+1)%200==0: print(f"{i+1}/{N} starts, {time.time()-t0:.0f}s",flush=True)
r=dev/np.array(EPS)[None,:]; le=np.log10(EPS)
slope=lambda y: float(np.polyfit(le,np.log10(y),1)[0])
out=dict(mu=mu,TH0=TH0,XL=XL,XH=XH,N=N,T=T,EPS=EPS,jam_fraction=float(jam0.mean()),
 mean_over_eps=r.mean(0).tolist(),median_over_eps=np.median(r,0).tolist(),max_over_eps=r.max(0).tolist(),
 flip_fraction=flip.mean(0).tolist(),
 mean_over_eps_noflip=[float(r[~flip[:,j],j].mean()) for j in range(len(EPS))],
 max_over_eps_noflip=[float(r[~flip[:,j],j].max()) for j in range(len(EPS))],
 slope_mean=slope(dev.mean(0)),slope_median=slope(np.median(dev,0)),slope_max=slope(dev.max(0)),
 slope_flipfrac=slope(np.maximum(flip.mean(0),1e-12)) if flip.mean(0).min()>0 else None)
print(json.dumps({k:v for k,v in out.items()},indent=None))
np.savez(f"drift8_mu{mu}_th{TH0}_T{T}.npz",xs=xs,V=V,dev=dev,flip=flip,jam0=jam0,EPS=EPS)
json.dump(out,open(f"drift8_mu{mu}_th{TH0}_T{T}.json","w"),indent=1)
