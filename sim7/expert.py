"""Scripted expert for robosuite NutAssemblySquare (Panda, OSC_POSE delta control, 20 Hz). Uses privileged state
(nut pose, peg position). Phases: approach handle, descend, close, lift, carry over the peg while aligning the nut's
yaw to the square peg, descend onto the peg, release."""
import numpy as np, robosuite as suite
from robosuite.controllers import load_composite_controller_config

def make_env(seed=None, horizon=400):
    cfg = load_composite_controller_config(controller="BASIC", robot="Panda")
    return suite.make("NutAssemblySquare", robots="Panda", controller_configs=cfg, has_renderer=False,
                      has_offscreen_renderer=False, use_camera_obs=False, control_freq=20, horizon=horizon,
                      ignore_done=True, seed=seed)

def wrap(a): return (a + np.pi) % (2*np.pi) - np.pi

class Expert:
    def __init__(self, env, finger_axis=0):
        self.env = env; self.fa = finger_axis; self.phase = 0; self.t_phase = 0
        m = env.sim.model; nut = env.nuts[env.nut_id]
        self.bid = m.body_name2id(nut.root_body); self.hid = m.site_name2id(nut.important_sites["handle"])
        self.sid = env.robots[0].eef_site_id["right"]
    def state(self):
        d = self.env.sim.data
        R = d.site_xmat[self.sid].reshape(3, 3); q = d.body_xquat[self.bid]
        nut_yaw = 2*np.arctan2(q[3], q[0])
        return d.site_xpos[self.sid].copy(), R, d.site_xpos[self.hid].copy(), d.body_xpos[self.bid].copy(), nut_yaw
    def act(self):
        p, R, h, c, nyaw = self.state(); peg = self.env.sim.data.body_xpos[self.env.peg1_body_id]
        f = R[:, self.fa]; fyaw = np.arctan2(f[1], f[0])
        if self.phase <= 2:                       # fingers close across the handle: along the nut's y axis
            yaw_err = wrap(nyaw + np.pi/2 - fyaw); yaw_err = wrap(yaw_err) if abs(wrap(yaw_err)) <= np.pi/2 else wrap(yaw_err + np.pi)
        else:                                     # square nut aligned to the square peg: nut yaw a multiple of 90 deg
            ks = [k for k in range(4) if np.cos(k*np.pi/2) < 0.5]          # handle must not point away from the robot
            yk = min(ks, key=lambda k: abs(wrap(k*np.pi/2 - nyaw)))
            yaw_err = wrap(yk*np.pi/2 - nyaw)
        grip = -1.0; g = 1.0
        if self.phase == 0:   tgt = h + [0, 0, 0.08]
        elif self.phase == 1: tgt = h + [0, 0, 0.006]; g = 0.5
        elif self.phase == 2: tgt = h + [0, 0, 0.006]; grip = 1.0
        elif self.phase == 3: tgt = np.array([p[0], p[1], 0.96]); grip = 1.0
        elif self.phase == 4: tgt = np.r_[p[:2] + (peg[:2] - c[:2]), 1.02]; grip = 1.0
        elif self.phase == 5: tgt = np.r_[p[:2] + (peg[:2] - c[:2]), p[2] - (c[2] - 0.835)]; grip = 1.0; g = 0.4
        else:                 tgt = p.copy(); grip = -1.0
        err = tgt - p; self.t_phase += 1
        z = R[:, 2]; tilt = np.cross(z, [0, 0, -1.0])
        a = np.zeros(7)
        a[:3] = np.clip(g*err/0.05*1.5, -g, g)
        a[3:5] = np.clip(tilt[:2]*2, -1, 1); a[5] = np.clip(2*yaw_err, -1, 1); a[6] = grip
        e = np.linalg.norm(err)
        if (self.phase == 0 and e < 0.01 and abs(yaw_err) < 0.03) or (self.phase == 1 and e < 0.012) or \
           (self.phase == 2 and self.t_phase > 12) or (self.phase == 3 and e < 0.02) or \
           (self.phase == 4 and np.linalg.norm(err[:2]) < 0.004 and abs(yaw_err) < 0.02 and self.t_phase > 5) or \
           (self.phase == 5 and (c[2] < 0.845 or self.t_phase > 60)):
            self.phase += 1; self.t_phase = 0
        return a

if __name__ == "__main__":
    import sys
    fa = int(sys.argv[1]) if len(sys.argv) > 1 else 0
    succ = 0; N = 20
    for ep in range(N):
        env = make_env(seed=ep); env.reset(); ex = Expert(env, fa); ok = False
        for t in range(400):
            env.step(ex.act())
            if ex.phase == 6 and ex.t_phase > 15: ok = env._check_success(); break
        print(f"ep {ep}: phase {ex.phase} t {t} success {ok} nut z {ex.state()[3][2]:.3f}", flush=True); succ += ok
    print("success rate", succ/N)
