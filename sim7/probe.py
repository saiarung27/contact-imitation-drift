import numpy as np, robosuite as suite
from robosuite.controllers import load_composite_controller_config
cfg = load_composite_controller_config(controller="BASIC", robot="Panda")
print({k: (v.get("type"), v.get("input_type")) for k, v in cfg["body_parts"].items()})
env = suite.make("NutAssemblySquare", robots="Panda", controller_configs=cfg, has_renderer=False,
                 has_offscreen_renderer=False, use_camera_obs=False, control_freq=20, horizon=500, reward_shaping=False)
o = env.reset()
for k, v in o.items(): print(k, np.round(v, 3) if v.size < 20 else v.shape)
print("action dim", env.action_dim, env.action_spec[0], env.action_spec[1])
print("peg pos", env.sim.data.body_xpos[env.peg1_body_id], "timestep", env.sim.model.opt.timestep)
m = env.sim.model
for i in range(m.ngeom):
    n = m.geom(i).name
    if "peg" in n.lower() or "nut" in n.lower() or "Square" in n: print(n, m.geom_size[i], m.geom_solref[i], m.geom_solimp[i], m.geom_friction[i])
print(cfg["body_parts"]["right"])
