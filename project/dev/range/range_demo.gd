class_name RangeDemo
extends InputSource
## n36 shooting range (dev only, `--demo`): a scripted walk down the range for the proof take.
## Each leg names a weapon, a dummy kind and its length in ticks: Rivet cycles the wheel to the
## weapon (weapon_next presses, as a player's scroll), walks to a spot in front of the dummy
## (a gun's distance or a blade's reach), aims at it and fires (a gun taps; a blade swings again
## every SWING_TICKS, held for half of them so the chainsaw grinds).

const PLAN: Array[Array] = [
	[&"pistol", &"patrol_cop", 200],
	[&"pistol", &"robot_thug", 260],
	[&"pistol", &"riot_cop", 170],
	[&"chainsaw", &"robot_gunner", 300],
	[&"chainsaw", &"swat", 220],
	[&"plasma_sword", &"shield_robot", 300],
	[&"plasma_sword", &"contractor", 220],
	[&"plasma_sword", &"sentry_turret", 260],
]
const GUN_M: float = 4.5
const BLADE_M: float = 1.1
const TAP_TICKS: int = 10
const SWING_TICKS: int = 18
const SWITCH_TICKS: int = 8
const ARRIVED_M: float = 0.35

var session: GauntletSession
var dummies: RangeDummies
var leg: int = 0
var _leg_start: int = 0


func _init(p_session: GauntletSession, p_dummies: RangeDummies) -> void:
	session = p_session
	dummies = p_dummies


## The ticks the whole plan takes.
static func length() -> int:
	var total: int = 0
	for row: Array in PLAN:
		var ticks: int = row[2]
		total += ticks
	return total


func sample(tick: int) -> TickInput:
	var actions: PlayerActions = session.actions
	if leg < PLAN.size() and tick - _leg_start >= _ticks(leg):
		leg += 1
		_leg_start = tick
	if leg >= PLAN.size():
		return TickInput.new(0)
	var row: Array = PLAN[leg]
	var weapon: StringName = row[0]
	var kind: StringName = row[1]
	var post: RangePost = _post(kind)
	var rivet: Fighter = session.stage.arena.rivet
	var melee: bool = MeleeTable.weapon_ids().has(weapon)
	var inward: Vector2 = Vector2.DOWN if post.at.y < 0.0 else Vector2.UP
	var spot: Vector2 = post.fighter.pos + inward * (BLADE_M if melee else GUN_M)
	var to_spot: Vector2 = spot - rivet.pos
	var move: Vector2 = to_spot.normalized() if to_spot.length() > ARRIVED_M else Vector2.ZERO
	var aim: Vector2 = post.fighter.pos - rivet.pos
	var bits: int = PlayerCommand.pack_aim(aim.normalized(), actions, aim.length())
	if session.pilot.wheel != null and session.pilot.wheel.selected() != weapon:
		if tick % SWITCH_TICKS == 0:
			bits |= 1 << actions.bit(&"weapon_next")
	elif move == Vector2.ZERO and post.fighter.alive():
		if (
			(melee and tick % SWING_TICKS < SWING_TICKS / 2)
			or (not melee and tick % TAP_TICKS == 0)
		):
			bits |= 1 << actions.bit(&"fire")
	return TickInput.new(
		bits, roundi(move.x * TickInput.AXIS_MAX), roundi(move.y * TickInput.AXIS_MAX)
	)


func _ticks(i: int) -> int:
	var row: Array = PLAN[i]
	var ticks: int = row[2]
	return ticks


func _post(kind: StringName) -> RangePost:
	for post: RangePost in dummies.posts:
		if post.kind == kind:
			return post
	return dummies.posts[0]
