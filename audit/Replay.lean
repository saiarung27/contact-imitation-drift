import Lean
import Lean.Replay

/-! Resubmit every non-partial, non-unsafe project declaration to the Lean kernel (partial and
unsafe declarations are skipped below), starting from the third-party
imports of the first module. No project theorem is in the initial environment. Adapted from
oeis-a403066 `audit/Replay.lean`. -/
open Lean

def main : IO Unit := do
  initSearchPath (← findSysroot)
  let modules := #[`ContactDrift.Basic, `ContactDrift.SqrtBound, `ContactDrift.Grazing,
    `ContactDrift.WorstCase, `ContactDrift.Average, `ContactDrift.Several, `ContactDrift.FlatWall, `ContactDrift.Corner, `ContactDrift.CurvedApex, `ContactDrift.CurvedGap,
    `ContactDrift.CurvedStep, `ContactDrift.CurvedB, `ContactDrift.Obstacle, `ContactDrift]
  let (first, _) ← readModuleData (← findOLean `ContactDrift.Basic)
  let mut env ← importModules first.imports {}
  if env.contains `ContactDrift.theorem1 then
    throw (IO.userError "target already imported")
  let mut total := 0
  for mod in modules do
    let (data, _) ← readModuleData (← findOLean mod)
    let mut defs : Std.HashMap Name ConstantInfo := {}
    for c in data.constants do
      if !c.isPartial && !c.isUnsafe then
        if c.isAxiom then throw (IO.userError s!"local axiom: {c.name}")
        defs := defs.insert c.name c
    env ← Environment.replay defs env
    total := total + defs.size
    IO.println s!"Kernel replay: {mod} / {defs.size} declarations"
  for name in #[`ContactDrift.lemma2, `ContactDrift.Grazing.jump_v, `ContactDrift.Grazing.jump_x,
      `ContactDrift.Grazing.grazing_not_lipschitz, `ContactDrift.Grazing.event_bound,
      `ContactDrift.theorem1, `ContactDrift.theorem1_sqrt, `ContactDrift.spacing_of_sqrt,
      `ContactDrift.prop1b, `ContactDrift.prop1b_not_vanishing, `ContactDrift.halving_lower,
      `ContactDrift.halving_upper, `ContactDrift.prop3b_nonpos, `ContactDrift.prop3b_pos,
      `ContactDrift.lintegral_G_le_kappa, `ContactDrift.theorem2, `ContactDrift.imitation_gap,
      `ContactDrift.mean_envelope, `ContactDrift.theorem1_multi, `ContactDrift.measure_abs_le_le,
      `ContactDrift.theorem2_multi, `ContactDrift.FlatWall.event_bound_v,
      `ContactDrift.FlatWall.event_bound_q, `ContactDrift.FlatWall.two_walls_add,
      `ContactDrift.FlatWall.wall2_not_sqrt, `ContactDrift.FlatWall.corner_jump_le,
      `ContactDrift.FlatWall.newton_comm, `ContactDrift.Corner.corner_O1,
      `ContactDrift.Curved.Gap.impact_compare, `ContactDrift.Curved.Setting.event_bound,
      `ContactDrift.Curved.Setting.event_bound_one, `ContactDrift.Curved.Obstacle.setting,
      `ContactDrift.Curved.Setting.apex_height_compare, `ContactDrift.Curved.Setting.event_bound_B,
      `ContactDrift.Curved.Setting.event_bound_one_B, `ContactDrift.Curved.Obstacle.setting_g_lip] do
    unless env.contains name do
      throw (IO.userError s!"missing after replay: {name}")
  unless total == 489 do
    throw (IO.userError s!"expected exactly 489 declarations replayed, got {total}")
  IO.println s!"Kernel replay complete: {total} declarations."
