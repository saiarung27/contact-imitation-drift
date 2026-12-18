"""Tight slot in MuJoCo (version 2: smooth contact geometry): a 2D peg (x, z, theta) entering a slot with small clearance, Coulomb friction.
Written Dec 18, 2026 for the contact-imitation study (wedging test).
Peg: box half-width A, half-length B, mass 1. Slot: two boxes with faces at x = +-(A + C), top at z = 0, depth 1.
Control (applied every physics step, piecewise constant at 20 Hz): force KP(u - p) - KD v on x, z; torque KTH(u_th - th) - DTH w.
Expert: start above the slot at (x0, z0) with tilt th0, targets x = 0, th = 0, z descending at VZ m/s to ZEND.
Contact geometry: box-box contacts are switched off, because MuJoCo's box-box routine jumps between contact
point sets when a peg edge lies flat on a face (found Dec 18: a 1e-13 change moved the contact points by the peg thickness).
Instead the peg is a box of half sizes (A-R, B-R) plus corner spheres of radius R, and every convex corner of the slot
is a sphere of radius R; peg spheres touch slot boxes and slot spheres, and the peg box touches slot spheres only.
Solver: tight (tolerance 1e-14, 1000 iterations, line search tolerance 1e-10), Newton, elliptic cones, no gravity.
"""
import numpy as np, mujoco

A, B, THK = 0.15, 0.40, 0.05
KP, KD, KTH, DTH = 40.0, 10.0, 5.0, 1.0
DTC = 0.05
INER = (A*A + B*B)/3.0

def xml(C, mu, CH=0.03, R=2e-4, dt=0.0005, solref="0.002 1", noslip=0, impratio=1.0, tight=True):
    opt = (f'timestep="{dt}" gravity="0 0 0" integrator="implicitfast" cone="elliptic" solver="Newton" impratio="{impratio}" '
           + (f'tolerance="1e-14" iterations="1000" ls_tolerance="1e-10" ls_iterations="200" ' if tight else '')
           + f'noslip_iterations="{noslip}"')
    w = 1.0
    return f"""<mujoco><option {opt}><flag warmstart="enable"/></option>
<default><geom friction="{mu} 0.005 0.0001" solref="{solref}" solimp="0.95 0.99 0.001" condim="3" margin="0"/></default>
<worldbody>
 <geom name="Llo" type="box" size="{w/2} 0.3 {(1-CH)/2}" pos="{-(A+C)-w/2} 0 {-CH-(1-CH)/2}" contype="0" conaffinity="4"/>
 <geom name="Rlo" type="box" size="{w/2} 0.3 {(1-CH)/2}" pos="{(A+C)+w/2} 0 {-CH-(1-CH)/2}" contype="0" conaffinity="4"/>
 <geom name="Lhi" type="box" size="{w/2} 0.3 {CH/2}" pos="{-(A+C)-CH-w/2} 0 {-CH/2}" contype="0" conaffinity="4"/>
 <geom name="Rhi" type="box" size="{w/2} 0.3 {CH/2}" pos="{(A+C)+CH+w/2} 0 {-CH/2}" contype="0" conaffinity="4"/>
 <geom name="Lch" type="box" size="{CH*0.70710678} 0.3 0.02" pos="{-(A+C)-CH/2-0.02*0.70710678} 0 {-CH/2-0.02*0.70710678}" euler="0 45 0" contype="0" conaffinity="4"/>
 <geom name="Rch" type="box" size="{CH*0.70710678} 0.3 0.02" pos="{(A+C)+CH/2+0.02*0.70710678} 0 {-CH/2-0.02*0.70710678}" euler="0 -45 0" contype="0" conaffinity="4"/>
 <geom name="Lc1" type="sphere" size="{R}" pos="{-(A+C)-R} 0 {-CH-R*0.41421356}" contype="0" conaffinity="5"/>
 <geom name="Rc1" type="sphere" size="{R}" pos="{(A+C)+R} 0 {-CH-R*0.41421356}" contype="0" conaffinity="5"/>
 <geom name="Lc2" type="sphere" size="{R}" pos="{-(A+C)-CH-R*0.41421356} 0 {-R}" contype="0" conaffinity="5"/>
 <geom name="Rc2" type="sphere" size="{R}" pos="{(A+C)+CH+R*0.41421356} 0 {-R}" contype="0" conaffinity="5"/>
 <body name="peg" pos="0 0 0">
  <joint name="jx" type="slide" axis="1 0 0" damping="0"/>
  <joint name="jz" type="slide" axis="0 0 1" damping="0"/>
  <joint name="jt" type="hinge" axis="0 1 0" damping="0"/>
  <geom name="P" type="box" size="{A-R} {THK} {B-R}" contype="1" conaffinity="0"/>
  <geom name="Pc1" type="sphere" size="{R}" pos="{A-R} 0 {-(B-R)}" contype="4" conaffinity="0"/>
  <geom name="Pc2" type="sphere" size="{R}" pos="{-(A-R)} 0 {-(B-R)}" contype="4" conaffinity="0"/>
  <geom name="Pc3" type="sphere" size="{R}" pos="{A-R} 0 {B-R}" contype="4" conaffinity="0"/>
  <geom name="Pc4" type="sphere" size="{R}" pos="{-(A-R)} 0 {B-R}" contype="4" conaffinity="0"/>
  <inertial pos="0 0 0" mass="1" diaginertia="{INER} {INER} {INER}"/>
 </body>
</worldbody></mujoco>"""

class Slot:
    def __init__(self, C=0.005, mu=0.5, **kw):
        self.m = mujoco.MjModel.from_xml_string(xml(C, mu, **kw)); self.d = mujoco.MjData(self.m)
        self.C = C; self.nsub = int(round(DTC/self.m.opt.timestep))
    def run(self, x0, z0, th0, T=60, pert=None, VZ=0.4, ZEND=-0.85+B):
        """pert = (step, vec3) adds vec3 to the action at that control step. Returns q (T+1,3), contact count per step."""
        m, d = self.m, self.d
        mujoco.mj_resetData(m, d); d.qpos[:] = [x0, z0, th0]; mujoco.mj_forward(m, d)
        Q = [d.qpos.copy()]; NC = []
        for k in range(T):
            u = np.array([0.0, max(z0 - VZ*DTC*k, ZEND), 0.0])
            if pert is not None and k == pert[0]: u = u + pert[1]
            nc = 0
            for _ in range(self.nsub):
                q, v = d.qpos, d.qvel
                d.qfrc_applied[:] = [KP*(u[0]-q[0]) - KD*v[0], KP*(u[1]-q[1]) - KD*v[1], KTH*(u[2]-q[2]) - DTH*v[2]]
                mujoco.mj_step(m, d); nc = max(nc, d.ncon)
            Q.append(d.qpos.copy()); NC.append(nc)
        return np.array(Q), np.array(NC)
