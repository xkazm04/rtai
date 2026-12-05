class_name MeleeStepSpec
extends RefCounted
## --duel-kit: a weapon's step-in numbers, from its row's `duel` block (MeleeStep slides on them):
## at most step_m toward an enemy inside cone_dot of the aim and reach_m of Rivet's edge, stopping
## keep_k of the hit's reach short of the body's edge. A leaf class: MeleeTable reads it as it
## loads.

var step_m: float = 0.0
var reach_m: float = 0.0
var cone_dot: float = 1.0
var keep_k: float = 1.0


static func read(t: DataTable, block: Dictionary) -> MeleeStepSpec:
	var s: MeleeStepSpec = MeleeStepSpec.new()
	s.step_m = t.num(block, "step_m")
	s.reach_m = t.num(block, "step_reach_m")
	s.cone_dot = t.num(block, "step_cone_dot")
	s.keep_k = t.num(block, "step_keep_k")
	return s
