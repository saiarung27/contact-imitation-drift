"""When and how do two runs 1e-13 apart in start offset separate? Records deviation at every physics step."""
import numpy as np, mujoco, sys
from mjslot import Slot, B, KP, KD, KTH, DTH, DTC
S=Slot(C=0.005,mu=1.0); z0=B+0.02; th=np.radians(8)
def run(x0, T=80):
    m,d=S.m,S.d; mujoco.mj_resetData(m,d); d.qpos[:]=[x0,z0,th]; mujoco.mj_forward(m,d)
    Q=[];NC=[];F=[]
    for k in range(T):
        u=np.array([0.0,max(z0-0.4*DTC*k,-0.85+B),0.0])
        for _ in range(S.nsub):
            q,v=d.qpos,d.qvel
            d.qfrc_applied[:]=[KP*(u[0]-q[0])-KD*v[0],KP*(u[1]-q[1])-KD*v[1],KTH*(u[2]-q[2])-DTH*v[2]]
            mujoco.mj_step(m,d); Q.append(d.qpos.copy()); NC.append(d.ncon)
            F.append(sorted((int(d.contact[i].geom1),int(d.contact[i].geom2)) for i in range(d.ncon)))
    return np.array(Q),np.array(NC),F
base=-0.000390625
Qa,Na,Fa=run(base); Qb,Nb,Fb=run(base+1e-13)
dev=np.sqrt(((Qa[:,:2]-Qb[:,:2])**2).sum(1)+(B*(Qa[:,2]-Qb[:,2]))**2)
names=[S.m.geom(i).name for i in range(S.m.ngeom)]
first=np.argmax(Nb>0); print("first contact at physics step", first, "t=%.4f s"%(first*S.m.opt.timestep))
for thr in [1e-12,1e-11,1e-10,1e-9,1e-8,1e-7,1e-6,1e-5,1e-4,1e-3,1e-2]:
    i=np.argmax(dev>thr) if (dev>thr).any() else -1
    print(f"dev > {thr:.0e} first at step {i} (t={i*S.m.opt.timestep:.4f}s) ncon a/b {Na[i]}/{Nb[i]}  contacts a {[(names[x],names[y]) for x,y in Fa[i]]} b {[(names[x],names[y]) for x,y in Fb[i]]}")
# growth rate in the exponential phase
idx=np.where((dev>1e-11)&(dev<1e-4))[0]
if len(idx)>5:
    t=idx*S.m.opt.timestep; p=np.polyfit(t,np.log(dev[idx]),1); print("fit growth rate %.1f /s over t=%.3f..%.3f s"%(p[0],t[0],t[-1]))
np.save("divergence.npy",dev)
