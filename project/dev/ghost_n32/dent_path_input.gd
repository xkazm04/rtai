class_name DentPathInput
extends InputSource
## n32 ghost 03 (dev only): selects Dent, holds a group of 4 patrol cops still (brain owned)
## until one drop press at PRESS_TICK aimed AHEAD_M along +x, then lets the squad brain have
## them. With walk on, Rivet walks the stick along the lane from walk_tick until he reaches the
## spot (no fire, no swing).

const PRESS_TICK: int = 90
const AHEAD_M: float = 7.0
## The group sits 3-5 m along the lane, within 1.2 m of its centre line.
const NEAR_M: float = 3.0
const DEPTH_M: float = 2.0
const JITTER_M: float = 1.2
const GROUP: int = 4
## Stick gain on the cross-lane error (axis units per metre), so the walk keeps to the line.
const HOLD_GAIN: float = 120.0

var stage: ArenaStage
var foe_kind: StringName = &"patrol_cop"
var start: Vector2
var spot: Vector2
var foes: Array[Fighter] = []
var press_tick: int = -1
var walk: bool = false
var walk_tick: int = -1


func bind(source: ArenaStage, seed_id: int) -> void:
	stage = source
	start = stage.arena.rivet.pos
	spot = start + Vector2(AHEAD_M, 0.0)
	for i: int in GROUP:
		var at: Vector2 = start + offset(seed_id, i)
		var foe: Fighter = stage.arena.squad_ai.spawn_member(stage.arena, at, foe_kind)
		foe.pos = at
		foe.facing = at.direction_to(start)
		foe.brain_owned = true
		foes.append(foe)


## The seeded jitter of member i (a hash, no rng stream: the case is reproducible by seed).
static func offset(seed_id: int, i: int) -> Vector2:
	var along: float = posmod(hash([seed_id, i, 0]), 10007) / 10006.0
	var across: float = posmod(hash([seed_id, i, 1]), 10007) / 10006.0
	return Vector2(NEAR_M + along * DEPTH_M, (across * 2.0 - 1.0) * JITTER_M)


func sample(tick: int) -> TickInput:
	var actions: PlayerActions = stage.pilot.actions
	var bits: int = 0
	if stage.pilot.ghosts.forms.selected != DentStage.GHOST and tick % 2 == 0:
		bits |= 1 << actions.bit(&"power_gearbox")
	if tick == PRESS_TICK:
		bits |= 1 << actions.bit(&"ghost_deploy")
		press_tick = tick
		for foe: Fighter in foes:
			foe.brain_owned = false
	var rivet: Vector2 = stage.arena.rivet.pos
	var aim: Vector2 = spot - rivet if rivet.distance_to(spot) > 0.5 else Vector2(AHEAD_M, 0.0)
	bits |= PlayerCommand.pack_aim(aim.normalized(), actions, aim.length())
	if walk and walk_tick >= 0 and tick >= walk_tick and rivet.x < spot.x:
		var hold: int = roundi(clampf((start.y - rivet.y) * HOLD_GAIN, -60.0, 60.0))
		return TickInput.new(bits, TickInput.AXIS_MAX, hold)
	return TickInput.new(bits, 0, 0)
