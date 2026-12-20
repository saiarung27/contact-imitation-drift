"""1D tapping test in MuJoCo (a simulation engine; no real robot). Body of mass 1 on a slide joint, PD actuator (kp=40, kv=10) driven at
20 Hz by the same expert as sim2 (reference taps r(t) = A sin^2, feedback 0.8 on position, 0.3 on velocity).
Walls are boxes; the body is a sphere of radius 0.05. Contact parameters are set per run (stiffness and damping via
MuJoCo's negative solref, near-constant impedance), or MuJoCo's defaults."""
import numpy as np, mujoco
DT = 0.05; KP, KD = 40.0, 10.0; FB_X, FB_V = 0.8, 0.3; T0 = 1.0; RAD = 0.05

def xml(wall_r, wall_l, solref, solimp, dt, integrator="RK4", walls_on=True):
    """Walls at x = wall_r and x = -wall_l (faces). MuJoCo's broadphase works in single precision, which drops
    penetrations below ~1e-7 at coordinates near 1. So each wall's face is placed at world x = 0 and the body
    carries one sphere per wall, offset so that sphere touches its wall exactly when qpos = wall_r - RAD
    (right) or qpos = -wall_l + RAD (left). Sphere R collides only with wall R, sphere L only with wall L."""
    on = 1 if walls_on else 0
    sr = f'solref="{solref[0]} {solref[1]}"' if solref is not None else ''
    si = f'solimp="{" ".join(map(str, solimp))}"' if solimp is not None else ''
    offR = -wall_r; offL = wall_l
    return f"""<mujoco><option timestep="{dt}" integrator="{integrator}" gravity="0 0 0" tolerance="1e-15" iterations="200" ls_tolerance="1e-15"/>
<worldbody>
 <geom name="wr" type="plane" size="0 0 1" pos="0 0 0" zaxis="-1 0 0" contype="{2*on}" conaffinity="0" condim="1" {sr} {si}/>
 <geom name="wl" type="plane" size="0 0 1" pos="0 0 0" zaxis="1 0 0" contype="{4*on}" conaffinity="0" condim="1" {sr} {si}/>
 <body name="b" pos="0 0 0"><joint name="x" type="slide" axis="1 0 0" damping="0"/>
  <geom name="sR" type="sphere" size="{RAD}" pos="{offR} 0 0" mass="0.5" contype="0" conaffinity="2" condim="1" {sr} {si}/>
  <geom name="sL" type="sphere" size="{RAD}" pos="{offL} 0 0" mass="0.5" contype="0" conaffinity="4" condim="1" {sr} {si}/></body>
</worldbody>
<actuator><position joint="x" kp="{KP}" kv="{KD}" ctrllimited="false"/></actuator></mujoco>"""

def ref(t, amps, tap_d):
    r = 0.0; dr = 0.0
    for j, a in enumerate(amps):
        t0 = T0 + j*tap_d; u = (t - t0)/tap_d
        if 0 <= u < 1:
            r += a*np.sin(np.pi*u)**2; dr += a*np.pi*np.sin(2*np.pi*u)/tap_d
    return r, dr

class Sim:
    def __init__(self, wall_r, wall_l, solref=None, solimp=None, dt=1e-5, walls_on=True, integrator="RK4"):
        self.m = mujoco.MjModel.from_xml_string(xml(wall_r, wall_l, solref, solimp, dt, integrator, walls_on))
        self.d = mujoco.MjData(self.m); self.nsub = int(round(DT/dt))
    def run(self, amps, tap_d, n_steps, noise=None, record_fine=False):
        m, d = self.m, self.d; mujoco.mj_resetData(m, d)
        X = np.zeros(n_steps); fine = []
        for k in range(n_steps):
            r, dr = ref(k*DT, amps, tap_d)
            u = r + FB_X*(r - d.qpos[0]) + FB_V*(dr - d.qvel[0])
            if noise is not None: u += noise[k]
            d.ctrl[0] = u
            if record_fine:
                for _ in range(self.nsub):
                    mujoco.mj_step(m, d); fine.append(d.qpos[0])
            else:
                mujoco.mj_step(m, d, nstep=self.nsub)
            X[k] = d.qpos[0]
        return X, (np.array(fine) if record_fine else None)

def apex_of(fine, dt):
    """Largest value of a finely sampled signal, refined by a parabola through the three samples around the max."""
    i = int(np.argmax(fine)); y0, y1, y2 = fine[i-1], fine[i], fine[i+1]
    den = y0 - 2*y1 + y2
    return y1 - 0.125*(y2 - y0)**2/den if den != 0 else y1
