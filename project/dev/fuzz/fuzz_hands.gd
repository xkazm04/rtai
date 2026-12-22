class_name FuzzHands
extends RefCounted
## Two clumsy hands on the real controls: every action has its own chance to be pressed and its own
## range of hold times, the stick keeps a heading for a while, and the aim follows the nearest foe
## with an error. One seeded stream drives it all.

## action: [chance per tick, shortest hold, longest hold]
const KEYS: Dictionary[StringName, Array] = {
	&"fire": [0.02, 1, 90],
	&"melee": [0.025, 1, 40],
	&"roll": [0.008, 1, 6],
	&"dash": [0.008, 1, 6],
	&"guard": [0.01, 2, 80],
	&"sprint": [0.005, 10, 120],
	&"reload": [0.004, 1, 4],
	&"interact": [0.004, 1, 30],
	&"cover": [0.004, 1, 4],
	&"weapon_next": [0.006, 1, 2],
	&"weapon_prev": [0.003, 1, 2],
	&"weapon_slot_1": [0.002, 1, 2],
	&"weapon_slot_2": [0.002, 1, 2],
	&"weapon_slot_3": [0.002, 1, 2],
	&"weapon_slot_4": [0.002, 1, 2],
	&"power_hauler": [0.004, 1, 20],
	&"power_gearbox": [0.004, 1, 4],
	&"ghost_deploy": [0.004, 1, 60],
	&"ghost_deploy_1": [0.002, 1, 60],
	&"ghost_deploy_2": [0.002, 1, 60],
	&"ghost_deploy_3": [0.002, 1, 60],
	&"ghost_deploy_4": [0.002, 1, 60],
	&"car": [0.002, 1, 4],
}
const TURN_CHANCE: float = 0.03
const AIM_ERROR_RAD: float = 0.5

var _rng: RandomNumberGenerator
var _session: ArenaSession
var _held: Dictionary[StringName, int] = {}
var _stick: Vector2 = Vector2.RIGHT
var _wobble: float = 0.0


func _init(session: ArenaSession, rng: RandomNumberGenerator) -> void:
	_session = session
	_rng = rng


## One tick; `k` scales every press chance (a burst of panic is k = 4).
func sample(k: float = 1.0) -> TickInput:
	var actions: PlayerActions = _session.actions
	var buttons: int = 0
	for action: StringName in KEYS:
		var left: int = _held.get(action, 0)
		var chance: float = KEYS[action][0]
		if left <= 0 and _rng.randf() < chance * k:
			var shortest: int = KEYS[action][1]
			var longest: int = KEYS[action][2]
			left = _rng.randi_range(shortest, longest)
		if left > 0 and actions.bit(action) >= 0:
			buttons |= 1 << actions.bit(action)
		_held[action] = left - 1
	buttons &= actions.live_mask
	var rivet: Fighter = _session.stage.arena.rivet
	var foe: Fighter = _nearest(rivet.pos)
	if _rng.randf() < TURN_CHANCE:
		_turn(rivet, foe)
	if _rng.randf() < 0.05:
		_wobble = _rng.randf_range(-AIM_ERROR_RAD, AIM_ERROR_RAD)
	var aim: Vector2 = _stick
	var reach: float = 0.0
	if foe != null:
		aim = (foe.pos - rivet.pos).normalized().rotated(_wobble)
		reach = foe.pos.distance_to(rivet.pos)
	buttons |= PlayerCommand.pack_aim(aim, actions, reach)
	var move: Vector2 = _stick * TickInput.AXIS_MAX
	return TickInput.new(buttons, roundi(move.x), roundi(move.y))


## A new heading: at the foe, away from it, across the street, along it, or standing still.
func _turn(rivet: Fighter, foe: Fighter) -> void:
	var roll: float = _rng.randf()
	if foe != null and roll < 0.35:
		_stick = (foe.pos - rivet.pos).normalized()
	elif foe != null and roll < 0.5:
		_stick = (rivet.pos - foe.pos).normalized()
	elif roll < 0.6:
		_stick = Vector2.ZERO
	elif roll < 0.8 and foe == null:
		_stick = Vector2.RIGHT
	else:
		_stick = Vector2.RIGHT.rotated(_rng.randf() * TAU)


func _nearest(at: Vector2) -> Fighter:
	var best: Fighter = null
	for foe: Fighter in _session.stage.arena.hostiles:
		if foe.alive() and (best == null or _closer(foe, best, at)):
			best = foe
	return best


static func _closer(a: Fighter, b: Fighter, at: Vector2) -> bool:
	return a.pos.distance_squared_to(at) < b.pos.distance_squared_to(at)
