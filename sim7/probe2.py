import numpy as np, robosuite as suite
from robosuite.controllers import load_composite_controller_config
cfg = load_composite_controller_config(controller="BASIC", robot="Panda")
env = suite.make("NutAssemblySquare", robots="Panda", controller_configs=cfg, has_renderer=False,
                 has_offscreen_renderer=False, use_camera_obs=False, control_freq=20, horizon=500)
o = env.reset(); m, d = env.sim.model, env.sim.data
nut = env.nuts[env.nut_id]; print("nut", nut.name, nut.important_sites)
bid = m.body_name2id(nut.root_body)
for i in range(m.ngeom):
    if m.geom_bodyid[i] == bid: print(m.geom(i).name, "pos in nut frame", m.geom_pos[i], "size", m.geom_size[i], "contype", m.geom_contype[i])
for i in range(m.ngeom):
    n = m.geom(i).name
    if "peg" in n.lower(): print(n, m.geom_size[i], d.geom_xpos[i], m.geom_type[i])
print("handle site", d.site_xpos[m.site_name2id(nut.important_sites["handle"])], "nut center", d.body_xpos[bid])
print("eef site rot\n", d.site_xmat[env.robots[0].eef_site_id["right"]].reshape(3,3))
print([ (k, v) for k,v in env.robots[0].eef_site_id.items()])
print("grip site name", env.robots[0].gripper["right"].important_sites)
print("nut quat obs (xyzw?)", o["SquareNut_quat"], "body_xquat (wxyz)", d.body_xquat[bid])
