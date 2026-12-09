class_name FoeReactRow
extends RefCounted
## One archetype's instant reactions to what Rivet does (enemies.json archetype `reacts`; absent
## key = that reaction is off for the archetype). Times in ticks, ranges in metres.

const STEP: StringName = &"step"
const BRACE: StringName = &"brace"

var punish_m: float = 0.0
var punish_chance: float = 0.0
var punish_cooldown: int = 0
var punish_window: int = 0
## STEP (a sidestep along the perpendicular), BRACE (turn to Rivet at once and plant: a shield
## carrier raises the slab), or &"" = no evade.
var evade_mode: StringName = &""
var evade_m: float = 0.0
var evade_chance: float = 0.0
var evade_cooldown: int = 0
var evade_step_m: float = 0.0
var push_m: float = 0.0
var push_press: float = 0.0


static func from_row(t: DataTable, reacts: Dictionary) -> FoeReactRow:
	var r: FoeReactRow = FoeReactRow.new()
	if reacts.has("punish"):
		var p: Dictionary = t.object(reacts, "punish")
		r.punish_m = t.num(p, "range_m")
		r.punish_chance = t.num(p, "chance")
		r.punish_cooldown = CombatTuning.ticks(t.num(p, "cooldown_s"))
		r.punish_window = CombatTuning.ticks(t.num(p, "window_s"))
	if reacts.has("evade"):
		var e: Dictionary = t.object(reacts, "evade")
		r.evade_mode = StringName(t.text(e, "mode"))
		r.evade_m = t.num(e, "range_m")
		r.evade_chance = t.num(e, "chance")
		r.evade_cooldown = CombatTuning.ticks(t.num(e, "cooldown_s"))
		r.evade_step_m = t.num(e, "step_m") if e.has("step_m") else 0.0
	if reacts.has("push"):
		var u: Dictionary = t.object(reacts, "push")
		r.push_m = t.num(u, "range_m")
		r.push_press = t.num(u, "press")
	return r
