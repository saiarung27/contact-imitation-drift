import numpy as np, mujoco
from mjslot import Slot, B, KP, KD, KTH, DTH, DTC
z=np.load("drift8_mu1.0_th8.0_T80.npz"); xs,V,dev,flip,jam0=z['xs'],z['V'],z['dev'],z['flip'],z['jam0']
r=dev[:,0]/1e-10
order=np.argsort(-r)[:8]
print("worst at eps 1e-10: idx, x0, jammed, D/eps per eps")
for i in order: print(i, f"{xs[i]:+.6f}", jam0[i], " ".join(f"{v:.1e}" for v in dev[i]/np.array(z['EPS'])))
print("fraction of starts with D/eps>100 at 1e-10: jammed", (r[jam0]>100).mean(), "inserted", (r[~jam0]>100).mean())
S=Slot(C=0.005,mu=1.0); z0=B+0.02; th=np.radians(8)
i=order[0]
def run(x0,pert):
    m,d=S.m,S.d; mujoco.mj_resetData(m,d); d.qpos[:]=[x0,z0,th]; mujoco.mj_forward(m,d); Q=[];NC=[]
    for k in range(80):
        u=np.array([0.0,max(z0-0.4*DTC*k,-0.85+B),0.0])
        if pert is not None and k==2: u=u+pert
        for _ in range(S.nsub):
            q,v=d.qpos,d.qvel
            d.qfrc_applied[:]=[KP*(u[0]-q[0])-KD*v[0],KP*(u[1]-q[1])-KD*v[1],KTH*(u[2]-q[2])-DTH*v[2]]
            mujoco.mj_step(m,d); Q.append(d.qpos.copy()); NC.append(d.ncon)
    return np.array(Q),np.array(NC)
Q0,N0=run(xs[i],None)
for e in [1e-14,1e-13,1e-12,1e-11,1e-10]:
    Q,_=run(xs[i],e*V[i]); dv=np.sqrt(((Q[:,:2]-Q0[:,:2])**2).sum(1)+(B*(Q[:,2]-Q0[:,2]))**2)
    js=np.where(dv[1:]/np.maximum(dv[:-1],1e-300)>100)[0]
    print(f"eps {e:.0e}: D/eps {dv.max()/e:.2e}; steps where dev grows >100x in one step: {js[:5]+1}, dev there {[f'{dv[j]:.1e}->{dv[j+1]:.1e}' for j in js[:3]]}")
print("contacts over time (every 100 steps):", N0[::100])
print("growth profile (dev at physics steps), worst start:")
for e in [1e-14,1e-10,1e-6]:
    Q,N=run(xs[i],e*V[i]); dv=np.sqrt(((Q[:,:2]-Q0[:,:2])**2).sum(1)+(B*(Q[:,2]-Q0[:,2]))**2)
    print(f"eps {e:.0e}:", " ".join(f"{s}:{dv[s]:.1e}" for s in [850,900,950,1000,1050,1100,1150,1200,1250,1300,1350,1500,2000,4000,7999]))
# where in the contact phase: tilt and contact forces of the nominal run
m,d=S.m,S.d
print("nominal tilt deg at steps:", " ".join(f"{s}:{np.degrees(Q0[s,2]):.2f}" for s in [900,1000,1100,1200,1300]))
print("small-eps check at step 4000 and max over time:")
for e in [1e-16,1e-15,1e-14,1e-13,1e-12]:
    Q,_=run(xs[i],e*V[i]); dv=np.sqrt(((Q[:,:2]-Q0[:,:2])**2).sum(1)+(B*(Q[:,2]-Q0[:,2]))**2)
    print(f"eps {e:.0e}: dev@4000/eps {dv[4000]/e:.2e}  max dev/eps {dv.max()/e:.2e} at step {dv.argmax()}")
c=(N0>0).astype(int); starts=np.where(np.diff(c)==1)[0]+1; ends=np.where(np.diff(c)==-1)[0]+1
print("contact episodes (start..end physics step):", list(zip(starts.tolist(),ends.tolist()))[:40], "count", len(starts))
