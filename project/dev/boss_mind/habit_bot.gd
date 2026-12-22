class_name HabitBot
extends InputSource
## A player with one habit against a boss (n43). `plan`: habits joined by ">" with the second each
## later one starts at: "count>release@60". It reads only the sim, with a hand that is a few ticks
## off, from its own stream, so a run replays.
##   count    parries on the count of the tell (deaf to a held beat); what no parry takes, it rolls
##            straight back from
##   release  parries (or rolls) on the real release
##   react    parries on the count, but when he sees the tell stop he waits and presses a human
##            reaction (REACT, give or take REACT_OFF ticks) after it moves again
##   left / right   rolls every blow to one side (the boss's), on the count
##   mixed    parry, block, roll left, roll right, on the count or on the release, by the dice
##   block    the guard up through every tell

const COUNT: StringName = &"count"
const RELEASE: StringName = &"release"
const REACT: StringName = &"react"
const REACT_TICKS: int = 15
const REACT_OFF: int = 3
const LEFT: StringName = &"left"
const RIGHT: StringName = &"right"
const MIXED: StringName = &"mixed"
const BLOCK: StringName = &"block"
const BACK: StringName = &"back"
const PARRY_EARLY: int = 5
const ROLL_EARLY: int = 7
const HAND: int = 2
const GUARD_TICKS: int = 12
const SKIN_M: float = 0.7
const SWING_M: float = 2.2

var stage: ArenaStage
var actions: PlayerActions
var hook: BossHook = null
var swings: bool = true
var _habits: Array[StringName] = []
var _from: Array[int] = []
var _rng: RandomNumberGenerator
var _seen_t: int = 1 << 20
var _seen: BossAttack = null
var _told: int = 0
var _answer: StringName = &""
var _off: int = 0
var _guard: int = 0
var _spent: bool = false
## This blow is answered on its release, not on the count.
var _waits: bool = false
## The tick the stopped tell last stood still (REACT), -1 = it never stopped.
var _stood: int = -1
var _late: int = 0


func _init(p_stage: ArenaStage, p_actions: PlayerActions, plan: String, salt: int) -> void:
	stage = p_stage
	actions = p_actions
	# a registry of its own: the hand is not the world's, and a tape of its presses needs no hand
	_rng = RngRegistry.new(salt).stream(&"habit_bot")
	for part: String in plan.split(">"):
		_habits.append(StringName(part.get_slice("@", 0)))
		_from.append(roundi(part.get_slice("@", 1).to_float() * 60.0) if part.contains("@") else 0)


func habit(tick: int) -> StringName:
	var out: StringName = _habits[0]
	for i: int in _habits.size():
		out = _habits[i] if tick >= _from[i] else out
	return out


func sample(tick: int) -> TickInput:
	if hook == null or hook.fight == null:
		return TickInput.new(actions.draw_sidearm(tick))
	var f: BossFight = hook.fight
	var me: Fighter = stage.arena.rivet
	_read(f, tick)
	var to: Vector2 = f.body.pos - me.pos
	var aim: Vector2 = to.normalized() if to.length() > 0.01 else Vector2.RIGHT
	var gap: float = to.length() - f.body.radius_m
	var move: Vector2 = aim * clampf(gap - me.radius_m - SKIN_M, -1.0, 1.0)
	if stage.walls.blocks(me.pos, f.body.pos):
		move = BossBot.sidestep(stage.walls, me.pos, aim.orthogonal()) + aim * 0.3
	var bits: int = actions.draw_sidearm(tick)
	var due: bool = _answer != &"" and not _spent and _left(f, tick) <= _early() + _off
	if due:
		_spent = true
		if _answer in [COUNT, RELEASE]:
			_guard = GUARD_TICKS
		elif _answer != BLOCK:
			bits |= 1 << actions.bit(&"roll")
			move = _way(aim)
	if _guard > 0 or (_answer == BLOCK and f.t >= BossBot.REACT_TICKS):
		_guard -= 1
		bits |= 1 << actions.bit(&"guard")
		move = Vector2.ZERO
	elif swings and _answer == &"" and gap <= SWING_M and tick % 4 == 0:
		bits |= 1 << actions.bit(&"melee")
	var m: Vector2 = move.limit_length(1.0) * TickInput.AXIS_MAX
	return TickInput.new(PlayerCommand.pack_aim(aim, actions) | bits, roundi(m.x), roundi(m.y))


## A new tell: the answer, and how far off the hand is this time.
func _read(f: BossFight, tick: int) -> void:
	var live: bool = f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]
	if not live or f.attack.damage <= 0.0:
		_answer = &""
		_seen = null
		return
	if f.state != BossFight.State.WINDUP:
		_seen_t = 1 << 20
		return
	if f.attack != _seen or f.t < _seen_t - 1:
		_seen = f.attack
		_told = tick - f.t
		_spent = false
		_stood = -1
		_late = REACT_TICKS + _rng.randi_range(-REACT_OFF, REACT_OFF)
		_off = _rng.randi_range(-HAND, HAND)
		_answer = _pick(f, habit(tick))
		_waits = habit(tick) == RELEASE
		if habit(tick) == MIXED:  # his timing is mixed too, not only what he does
			_waits = _rng.randi_range(0, 1) == 1
	elif f.t == _seen_t:
		_stood = tick
	_seen_t = f.t


func _pick(f: BossFight, id: StringName) -> StringName:
	if id == MIXED:
		id = [COUNT, BLOCK, LEFT, RIGHT][_rng.randi_range(0, 3)]
	if id == REACT:
		id = COUNT
	if id in [COUNT, RELEASE] and not f.attack.parryable:
		return BACK
	if id == BLOCK and not f.attack.blockable:
		return BACK
	return id


func _early() -> int:
	return PARRY_EARLY if _answer in [COUNT, RELEASE] else ROLL_EARLY


## Ticks until the blow meets him: by the count he knows (its own length), or by what he sees.
func _left(f: BossFight, tick: int) -> int:
	var me: Fighter = stage.arena.rivet
	var seen: int = BossBotDuel.eta(f, me.pos, me.radius_m)
	if _waits:
		return seen
	if habit(tick) == REACT and _stood >= 0:
		return _early() + _off + _late - (tick - _stood)
	return seen - f.tell_left() + f.attack.windup - (tick - _told)


func _way(aim: Vector2) -> Vector2:  # aim points at the boss, his `rel` the other way
	match _answer:
		LEFT:
			return aim.orthogonal()
		RIGHT:
			return -aim.orthogonal()
	return -aim
