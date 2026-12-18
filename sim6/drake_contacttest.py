"""Static check: hold the PD target 0.01 past the contact point; penetration should settle at KP*0.01/(KP + k)."""
import numpy as np, drake1d as Dk, mj1d as M
from pydrake.all import Simulator, ResetIntegratorFromFlags
for k in [1e4, 1e6, 1e8]:
    wall = 0.5; s = Dk.DrakeSim(wall, k=k, d=0.5)
    sim = Simulator(s.diagram); ctx = sim.get_mutable_context()
    ResetIntegratorFromFlags(sim, "runge_kutta5", 1e-6); sim.get_mutable_integrator().set_fixed_step_mode(True)
    pctx = s.plant.GetMyContextFromRoot(ctx); s.plant.SetPositions(pctx, [wall - M.RAD])
    s.diagram.get_input_port(0).FixValue(ctx, [wall - M.RAD + 0.01]); sim.AdvanceTo(3.0)
    pen = s.plant.GetPositions(pctx)[0] - (wall - M.RAD)
    print(f"k={k:g}: penetration {pen:.6e}, expected {M.KP*0.01/(M.KP + k):.6e}")
