# check the chamfer geometry: signed distance of sample points to the slot surface via mj_ray from above
import numpy as np, mujoco
from mjslot import xml, A
m = mujoco.MjModel.from_xml_string(xml(0.005, 0.5)); d = mujoco.MjData(m); mujoco.mj_forward(m, d)
peg = mujoco.mj_name2id(m, mujoco.mjtObj.mjOBJ_BODY, 'peg')
gid = np.array([-1], np.int32)
for x in [0.0, 0.15, 0.154, 0.156, 0.17, 0.185, 0.2, 0.3, -0.17, -0.2]:
    dist = mujoco.mj_ray(m, d, np.array([x, 0.0, 1.0]), np.array([0, 0, -1.0]), None, 1, peg, gid)
    print(f"x={x:+.3f}: surface at z={1-dist:+.4f}" if dist >= 0 else f"x={x:+.3f}: no hit")
