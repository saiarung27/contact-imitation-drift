"""1D tapping test in Drake (MultibodyPlant, continuous time, point contact with Hunt-Crossley force
f = k x (1 + d xdot), x = penetration). Same body, PD actuator and 20 Hz expert as sim5/mj1d.py.
Drake has no exactly rigid contact mode: rigidity is approached by raising k. The integrator is RK5 in fixed-step
mode, with a small step inside a time window around the apex and a larger step elsewhere, so a run with walls
and a run without walls take identical steps up to first contact (differences are then due to contact alone)."""
import numpy as np, sys
sys.path.insert(0, "../sim5")
import mj1d as M
from pydrake.all import (DiagramBuilder, AddMultibodyPlantSceneGraph, PrismaticJoint, SpatialInertia,
    RigidTransform, HalfSpace, Sphere, ProximityProperties, AddContactMaterial, CoulombFriction, ContactModel,
    LeafSystem, BasicVector, Simulator, ResetIntegratorFromFlags)

class PD(LeafSystem):
    """Position actuator like MuJoCo's: force = KP (u - q) - KD v, with target u held between controller ticks."""
    def __init__(self):
        super().__init__()
        self.state_in = self.DeclareVectorInputPort("x", 2)
        self.u_in = self.DeclareVectorInputPort("u", 1)
        self.DeclareVectorOutputPort("f", 1, self.calc)
    def calc(self, ctx, out):
        q, v = self.state_in.Eval(ctx); u = self.u_in.Eval(ctx)[0]
        out.SetAtIndex(0, M.KP*(u - q) - M.KD*v)

class DrakeSim:
    def __init__(self, wall_r, k=None, d=0.0, walls_on=True):
        b = DiagramBuilder()
        plant, sg = AddMultibodyPlantSceneGraph(b, time_step=0.0)
        body = plant.AddRigidBody("b", SpatialInertia.SolidSphereWithMass(1.0, M.RAD))
        plant.AddJoint(PrismaticJoint("x", plant.world_frame(), body.body_frame(), [1, 0, 0]))
        if walls_on:
            props = ProximityProperties()
            AddContactMaterial(d, 2*k, CoulombFriction(0.0, 0.0), props)   # stiffnesses combine in series: k
            plant.RegisterCollisionGeometry(body, RigidTransform(), Sphere(M.RAD), "s", props)
            props_w = ProximityProperties()
            AddContactMaterial(d, 2*k, CoulombFriction(0.0, 0.0), props_w)
            plant.RegisterCollisionGeometry(plant.world_body(),
                HalfSpace.MakePose([-1, 0, 0], [wall_r, 0, 0]), HalfSpace(), "wall", props_w)
        plant.set_contact_model(ContactModel.kPoint)
        plant.Finalize()
        pd = b.AddSystem(PD())
        b.Connect(plant.get_state_output_port(), pd.state_in)
        b.Connect(pd.get_output_port(0), plant.get_applied_generalized_force_input_port())
        b.ExportInput(pd.u_in, "u")
        self.diagram = b.Build(); self.plant = plant
    def run(self, amps, tap_d, n_steps, window=None, h_small=1e-6, h_big=1e-4, fine=None):
        """window = (ta, tb): use step h_small there. fine = (ta, tb, dt): also record q every dt in that span."""
        sim = Simulator(self.diagram); ctx = sim.get_mutable_context()
        ResetIntegratorFromFlags(sim, "runge_kutta5", h_big)
        integ = sim.get_mutable_integrator(); integ.set_fixed_step_mode(True)
        pctx = self.plant.GetMyContextFromRoot(ctx); uport = self.diagram.get_input_port(0)
        uport.FixValue(ctx, [0.0]); sim.Initialize()
        X = np.zeros(n_steps); rec = []
        cuts = [] if window is None else list(window)
        if fine is not None: cuts += list(np.arange(fine[0], fine[1], fine[2]))
        for kk in range(n_steps):
            t0, t1 = kk*M.DT, (kk+1)*M.DT
            q, v = self.plant.GetPositions(pctx)[0], self.plant.GetVelocities(pctx)[0]
            r, dr = M.ref(t0, amps, tap_d)
            uport.FixValue(ctx, [r + M.FB_X*(r - q) + M.FB_V*(dr - v)])
            pts = sorted([c for c in cuts if t0 < c < t1 - 1e-12]) + [t1]
            for tp in pts:
                tc = ctx.get_time(); tm = 0.5*(tc + tp)
                inside = window is not None and window[0] <= tm <= window[1]
                integ.set_maximum_step_size(h_small if inside else h_big)
                sim.AdvanceTo(tp)
                if fine is not None and fine[0] <= tp <= fine[1]: rec.append((tp, self.plant.GetPositions(pctx)[0]))
            X[kk] = self.plant.GetPositions(pctx)[0]
        return X, rec
