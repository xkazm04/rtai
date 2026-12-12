class_name BossBot
extends InputSource
## `--bot=boss --boss=<id>`: a scripted player for boss clips and numbers (deterministic: it reads
## only the sim). It holds a band of HOLD_M from the boss and fires at it once the boss is in
## FIRE_M. The dodging bot reads the tell like a player: REACT_TICKS after a windup begins it
## checks whether it stands in the attack's zone (BossZone, the same numbers that land the hit)
## and, if so, sprints out sideways of the aim, and rolls if it is still in the zone ROLL_LEFT
## ticks before the active window. `--bot-stand` is the standing bot: the same band, but it never
## strafes or dodges (the other end of each attack's hit rate). `--bot-human` is the middle
## (BossBotRead). With cover between it and the boss (BossMoves.solids, the arena's props) the
## dodging bot walks round it sideways for a line of sight, as a player would; a sidestep into
## cover turns to the open side, and walled on both sides in an active attack it rolls.

const HOLD_M: float = 8.0
const FIRE_M: float = 16.0
## A player's read of a tell: about 0.3 s from the windup's first frame.
const REACT_TICKS: int = 18
## Extra clearance the dodge aims for past the zone's edge.
const CLEAR_M: float = 1.2
## Still in the zone this close to the active window: roll (its i-frames cover the hit).
const ROLL_LEFT: int = 8
## A charge is rolled on its body, not its tell: pressed when the body is this many ticks away,
## so it meets the roll's i-frames (rivet_motion.json roll iframe_from 2 .. iframe_to 14).
const CHARGE_ROLL_TICKS: int = 7
## Closer than this to the fight floor's edge, the bot heads back toward its middle.
const EDGE_M: float = 3.0
## How far ahead a sidestep looks for cover.
const BLOCK_M: float = 1.5
## An add (or a boss script's body: a drone) this close is shot before the boss.
const ADD_M: float = 7.0
## The sideways share of the default bot's walk.
const STRAFE: float = 0.35

var stage: ArenaStage
var actions: PlayerActions
var hook: BossHook = null
var standing: bool = false
var _side: float = 1.0
## `--bot-human`: reads ~70 % of tells, late by a human's spread, aim sways (BossBotRead).
var _human: BossBotRead = null
## `--ghost=<id>`: the bot takes that ghost's soul and uses its melee on the fight (BossBotGhost).
var _ghost: BossBotGhost = null
var _bits: int = 0
## `--bot-parry`: the guard's button while a blow he parries arrives.
var _parry: bool = LaunchArgs.has(BossBotParry.FLAG)
var _guard: int = 0
## Null for the default bot.
var _style: BossBotStyle = null


func _init(p_stage: ArenaStage, p_actions: PlayerActions) -> void:
	stage = p_stage
	actions = p_actions
	standing = OS.get_cmdline_user_args().has("--bot-stand")


func sample(tick: int) -> TickInput:
	if hook == null:
		_find_hook()
	if hook == null or hook.fight == null:
		return TickInput.new(actions.draw_sidearm(tick))  # wk03 CB-12: draw on tick 0 (a01c1e530)
	var f: BossFight = hook.fight
	if _style != null and _style.id == BossBotStyle.PRESS:
		return BossBotPress.sample(stage.arena.rivet, f.body, actions, tick, stage.walls)
	var me: Vector2 = stage.arena.rivet.pos
	var to_boss: Vector2 = f.body.pos - me
	var foe: Vector2 = _target(me, f.body.pos) - me  # the nearest add inside ADD_M, else King
	var aim: Vector2 = _read(f, foe.normalized() if foe.length() > 0.01 else Vector2.RIGHT, tick)
	var fire: bool = foe.length() <= _fire_m(f) and f.state != BossFight.State.DEFEATED
	var car: Vector2 = _ghost.car_goal(stage.cars(), me, hook.bounds) if _ghost else Vector2.INF
	_bits = (_ghost.buttons(tick, hook, me, actions) if _ghost else 0) | actions.draw_sidearm(tick)
	var band: float = to_boss.length() - _hold_m(f)
	if car != Vector2.INF:  # Dent: walk to a car, take the soul, aim and fire to seize it
		aim = (car - me).normalized()
		band = me.distance_to(car) - BossBotGhost.SEIZE_M * 0.7
		fire = _ghost.settled(tick) and band <= BossBotGhost.SEIZE_M * 0.3
	var off_floor: bool = not hook.bounds.grow(-EDGE_M).has_point(me)
	if standing:  # holds the same band, never strafes, never dodges
		return _input(_hold(me, aim, band, off_floor), aim, fire, false, false)
	for threat: BossFight in [f] + hook.adds.fights:
		if threat.state == BossFight.State.DEFEATED:
			continue
		var dodge: Vector2 = _unblock(_dodge(threat, me), me)
		if dodge != Vector2.ZERO:
			var roll: bool = _rolls(threat, me, dodge)
			return _input(dodge, aim, fire and not roll, true, roll)
	var away: Vector2 = f.moves.threat_away(me, stage.arena.rivet.radius_m + CLEAR_M)
	if away != Vector2.ZERO:  # the boss script's own late hazards (Servo's drop rings)
		return _input(away, aim, fire, true, false)
	var move: Vector2 = _walk(f, me, aim, band)
	if stage.walls.blocks(me, f.body.pos):  # cover in the line (a wreck, crates): walk round it
		var across: Vector2 = to_boss.normalized().orthogonal()
		if off_floor:  # wk03 CB-12: round the inward side, or the edge pull-back deadlocks it
			_side = 1.0 if across.dot(hook.bounds.get_center() - me) >= 0.0 else -1.0
		move = _unblock(across * _side, me) + to_boss.normalized() * 0.25  # wk03: round the open side
	return _input(_home(me) if off_floor else move, aim, fire, false, false)


## How far the bot shoots from: the style's, and none at all while a style holds its fire.
func _fire_m(f: BossFight) -> float:
	if _style == null:
		return FIRE_M
	return _style.fire_m() if _style.fires(f) else -1.0


## The band the bot holds from the boss: the ghost's, the style's, or HOLD_M.
func _hold_m(f: BossFight) -> float:
	var hold: float = _style.hold_m(f) if _style != null else HOLD_M
	return _ghost.hold_m(f, hold) if _ghost != null else hold


## The walk with nothing to dodge: hold the band, strafe; a style may steer it (hug).
func _walk(f: BossFight, me: Vector2, aim: Vector2, band: float) -> Vector2:
	var strafe: float = _style.strafe() if _style != null else STRAFE
	var move: Vector2 = aim * clampf(band, -1.0, 1.0) + aim.orthogonal() * _side * strafe
	return _style.steer(move, f, me) if _style != null else move


## The standing bot's move: hold the band along the aim, or head back in off the floor.
func _hold(me: Vector2, aim: Vector2, band: float, off_floor: bool) -> Vector2:
	return _home(me) if off_floor else aim * clampf(band, -1.0, 1.0)


## Back towards the floor's centre (drifting off the floor).
func _home(me: Vector2) -> Vector2:
	return (hook.bounds.get_center() - me).normalized()


## `--bot-human`: the aim sways and the reader sees the boss's and the adds' tells.
func _read(f: BossFight, aim: Vector2, tick: int) -> Vector2:
	var r: Fighter = stage.arena.rivet
	_guard = 0
	if _parry and BossBotParry.raise_now(f, r.pos, r.radius_m):
		_guard = 1 << actions.bit(&"guard")
		return r.pos.direction_to(f.body.pos)
	if _style != null:
		_guard = (1 << actions.bit(&"melee")) if _style.swings(f, r.pos, tick) else 0
		if _style.guards(f, DuelParry.on(stage.arena)):
			_guard |= 1 << actions.bit(&"guard")
			return r.pos.direction_to(f.body.pos)
	if _human == null:
		return aim
	var swayed: Vector2 = BossBotRead.sway(aim, tick)
	for threat: BossFight in [f] + hook.adds.fights:
		_human.see(threat)
	return swayed


func _find_hook() -> void:
	for h: ArenaHook in stage.hooks:  # the stage's hooks exist once it is set up
		if h is BossHook:
			hook = h
			if OS.get_cmdline_user_args().has("--bot-human"):
				_human = BossBotRead.new(hook.stream(&"boss_bot"))
			var g: String = BossHook._arg(OS.get_cmdline_user_args(), "--ghost")
			_ghost = BossBotGhost.new(StringName(g)) if g != "" else null
			_style = BossBotStyle.named(LaunchArgs.value("--bot-style"), stage, hook)
			if _style != null and _style.duel != null:
				_style.duel.human = _human  # `--bot-human --bot-style=duel`: a person's reads


## The nearest standing add within ADD_M of Rivet (the gang closes in: shoot it first), else King.
func _target(me: Vector2, boss_at: Vector2) -> Vector2:
	var best: Vector2 = boss_at
	var best_d: float = ADD_M
	for a: BossFight in hook.adds.fights:
		var d: float = me.distance_to(a.body.pos)
		if a.state != BossFight.State.DEFEATED and d < best_d:
			best = a.body.pos
			best_d = d
	for b: Fighter in hook.fight.moves.bodies():  # the boss script's own bodies (drones)
		var d: float = me.distance_to(b.pos)
		if b.alive() and d < best_d:
			best = b.pos
			best_d = d
	return best


## The way out of the coming attack's zone, or zero when it is safe (or not yet read).
func _dodge(f: BossFight, me: Vector2) -> Vector2:
	var stands: bool = _style != null and _style.stands(f, DuelParry.on(stage.arena))
	if stands or (_parry and BossBotParry.answers(f)):
		return Vector2.ZERO
	var reading: bool = f.state == BossFight.State.WINDUP and f.t >= REACT_TICKS
	if not reading and f.state != BossFight.State.ACTIVE:
		return Vector2.ZERO
	if _human != null and not _human.reacts(f):
		return Vector2.ZERO
	var a: BossAttack = f.attack
	var r: float = stage.arena.rivet.radius_m + CLEAR_M
	var in_zone: bool = BossZone.hits(a, f.origin, f.aim, me, r)
	if a.shape == BossAttack.Shape.CHARGE and f.state == BossFight.State.ACTIVE:
		in_zone = in_zone or BossZone.body_hits(f.body.pos, f.body.radius_m, a, me, r)
	if not in_zone:
		return Vector2.ZERO
	if a.shape == BossAttack.Shape.CIRCLE:
		return (me - f.origin).normalized()  # out of the ring
	var across: float = (me - f.origin).dot(f.aim.orthogonal())
	_side = 1.0 if across >= 0.0 else -1.0
	return f.aim.orthogonal() * _side


## A sidestep into cover (a wall, a crate, the wreck) turns to the other side when that is open
## (servo's ask: the crate-slowed dodging bot).
func _unblock(dodge: Vector2, me: Vector2) -> Vector2:
	var out: Vector2 = sidestep(stage.walls, me, dodge)
	_side = -_side if out != dodge else _side
	return out


## Roll: still in the zone just before the active window, or walled in on an active attack.
## A charge is rolled on its body, CHARGE_ROLL_TICKS away along the lane (a dash crosses 14 m:
## the tell's end is too early).
func _rolls(f: BossFight, me: Vector2, dodge: Vector2) -> bool:
	var charge: bool = f.attack.shape == BossAttack.Shape.CHARGE
	if f.state == BossFight.State.WINDUP:
		return not charge and f.tell_left() <= ROLL_LEFT
	if f.state != BossFight.State.ACTIVE:
		return false
	if charge:
		var gap: float = (me - f.body.pos).dot(f.aim) - f.body.radius_m
		if gap >= -0.5 and gap <= f.attack.move_mps / 60.0 * float(CHARGE_ROLL_TICKS):
			return true
	return walled(stage.walls, me, dodge)


## `dodge`, or its opposite when cover stands within BLOCK_M along it and the other side is open.
static func sidestep(walls: ArenaWalls, me: Vector2, dodge: Vector2) -> Vector2:
	if dodge == Vector2.ZERO or not walled(walls, me, dodge) or walled(walls, me, -dodge):
		return dodge
	return -dodge


## Cover within BLOCK_M along `dir` (walled on both sides in an active attack, the bot rolls).
static func walled(walls: ArenaWalls, me: Vector2, dir: Vector2) -> bool:
	return walls != null and walls.blocks(me, me + dir.normalized() * BLOCK_M)


func _input(move: Vector2, aim: Vector2, fire: bool, hurry: bool, roll: bool) -> TickInput:
	var m: Vector2 = move.limit_length(1.0) * TickInput.AXIS_MAX
	var buttons: int = PlayerCommand.pack_aim(aim, actions) | _bits | _guard
	if fire:
		buttons |= 1 << actions.bit(&"fire")
	if hurry:
		buttons |= 1 << actions.bit(&"sprint")
	if roll:
		buttons |= 1 << actions.bit(&"roll")
	return TickInput.new(buttons, roundi(m.x), roundi(m.y))
