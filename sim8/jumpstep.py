import numpy as np, mujoco
from mjslot import Slot, B, KP, KD, KTH, DTH, DTC
S=Slot(C=0.005,mu=1.0); z0=B+0.02; th=np.radians(8)
def run(x0, upto):
    m,d=S.m,S.d; mujoco.mj_resetData(m,d); d.qpos[:]=[x0,z0,th]; mujoco.mj_forward(m,d); rec=[]
    n=0
    for k in range(80):
        u=np.array([0.0,max(z0-0.4*DTC*k,-0.85+B),0.0])
        for _ in range(S.nsub):
            q,v=d.qpos,d.qvel
            d.qfrc_applied[:]=[KP*(u[0]-q[0])-KD*v[0],KP*(u[1]-q[1])-KD*v[1],KTH*(u[2]-q[2])-DTH*v[2]]
            mujoco.mj_step(m,d); n+=1
            if n>=upto-6: rec.append((n,d.qpos.copy(),[(d.contact[i].pos.copy(),d.contact[i].dist,d.efc_force[d.contact[i].efc_address]) for i in range(d.ncon)], d.solver_niter[0]))
            if n>=upto: return rec
base=-0.000390625
A=run(base,781); Bb=run(base+1e-13,781)
for a,b in zip(A,Bb):
    print("step",a[0],"dq",np.abs(a[1]-b[1]).max(),"iters",a[3],b[3])
    for ca,cb in zip(a[2],b[2]):
        print("   pos a",ca[0][[0,2]],"b",cb[0][[0,2]]," dpos",np.abs(ca[0]-cb[0]).max()," dist",ca[1],cb[1]," fn",ca[2],cb[2])
