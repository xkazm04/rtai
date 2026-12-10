class_name BossBotDuel
extends RefCounted
## The duel bot's read of a fight (BossBotStyle `duel`, bound to the stage by BossBot): what a
## player who fights with the blade does. He stays in the boss's face and swings between blows
## (the claw key, or the held attack with a blade drawn); an add in reach is fought first. Each
## tell he answers once, when it begins: PARRY a parryable blow (--stance=on; he trusts PARRY_P
## of them, from the bot's own RNG stream, and only when the window will be armed as it lands),
## BLOCK a blockable one while the guard meter can pay for it (--boss-brain), else DODGE (BossBot's
## sidestep and roll). The guard goes up only for a blow that will reach him, just before it
## lands, so he is not a turtle. Reads only the sim, so a run replays.

enum Answer { NONE, DODGE, BLOCK, PARRY }

## He holds this far off the boss's skin (Rivet's own radius is on top).
const SKIN_M: float = 0.5
## The sideways share of his walk (he circles a little, never orbits).
const STRAFE: float = 0.15
## A swing is pressed with the target's skin this close, every SWING_EVERY ticks (it buffers).
const SWING_M: float = 2.2
const SWING_EVERY: int = 4
## The guard goes up this many ticks before a parried / a blocked blow lands.
const PARRY_EARLY: int = 5
const BLOCK_EARLY: int = 10
## The share of parryable blows he trusts his parry on (the rest he blocks or dodges).
const PARRY_P: float = 0.8
## The guard meter (0..1) he keeps past a block's cost, or he dodges instead.
const METER_SPARE: float = 0.15
## Beyond this gap he shoots while he closes (a gun in hand).
const SHOOT_GAP_M: float = 6.0
## An add this close is fought before the boss.
const ADD_M: float = 4.0
## Extra clearance round a zone that still counts as "it will reach me".
const ZONE_PAD_M: float = 0.4
const STREAM: StringName = &"boss_bot_duel"

var answers: Dictionary[Answer, int] = {}
## `--bot-human` + duel: answers read like a person's (BossBotRead); null = a perfect read.
var human: BossBotRead = null
var arena: CombatArena
var main: BossFight
## The boss's adds and stance (null: none), and whether a blade is drawn (the pilot's answer).
var adds: BossAdds = null
var stance: BossStance = null
var wields: Callable = func() -> bool: return false
var _rng: RandomNumberGenerator
var _answer: Answer = Answer.NONE
var _seen: BossAttack = null
## The tell's tick when it was last read (a lower one is the same row told again).
var _seen_t: int = 0
## Ticks the guard has been down (the parry rearms after stance.json rearm_ticks, or at once
## after a parry that landed: ParryTiming).
var _down: int = 1000
var _parries: int = 0
var _waived: bool = false
var _rearm: int = StanceTable.shipped().rearm_ticks
var _target: Fighter = null


func _init(p_arena: CombatArena, fight: BossFight, rng: RandomNumberGenerator) -> void:
	arena = p_arena
	main = fight
	_rng = rng


## The duellist of the fight `hook` runs on `stage`.
static func of(stage: ArenaStage, hook: BossHook) -> BossBotDuel:
	var d: BossBotDuel = BossBotDuel.new(stage.arena, hook.fight, hook.stream(STREAM))
	d.adds = hook.adds
	d.stance = hook.stance
	if stage.pilot != null:
		d.wields = stage.pilot.wielding
	return d


func hold_m(f: BossFight) -> float:
	return f.body.radius_m + arena.rivet.radius_m + SKIN_M


## The melee press. BossBot asks this first each tick: the tell is read here.
func swings(f: BossFight, tick: int) -> bool:
	_read(f)
	if wields.call():
		return false  # a drawn blade chains on the held attack (fires)
	return tick % SWING_EVERY == 0 and _may_swing(f)


func fires(f: BossFight) -> bool:
	if wields.call():
		return _may_swing(f)
	var gap: float = arena.rivet.pos.distance_to(f.body.pos) - f.body.radius_m
	return gap >= SHOOT_GAP_M


## He stands up to the boss's blow he parries or blocks; an add's blow is dodged.
func stands(f: BossFight) -> bool:
	return f == main and _live(f) in [Answer.BLOCK, Answer.PARRY]


func guards(f: BossFight) -> bool:
	if not stands(f) or f.attack == null or f.landed:
		return false
	var me: Fighter = arena.rivet
	if not _reaches(f, me.pos, me.radius_m + ZONE_PAD_M):
		return false
	if f.state == BossFight.State.ACTIVE:
		return true
	var early: int = PARRY_EARLY if _live(f) == Answer.PARRY else BLOCK_EARLY
	return f.state == BossFight.State.WINDUP and eta(f, me.pos, me.radius_m) <= early


## Toward an add in reach (it is fought first); otherwise the bot's own walk.
func steer(move: Vector2, me: Vector2) -> Vector2:
	if _target == null or _target == main.body:
		return move
	var to: Vector2 = _target.pos - me
	var gap: float = to.length() - _target.radius_m - arena.rivet.radius_m - SKIN_M
	return to.normalized() * clampf(gap, -1.0, 1.0)


## Ticks until `f`'s blow can land on a body at `at`: the tell, plus a charge's run to him.
static func eta(f: BossFight, at: Vector2, r: float) -> int:
	var a: BossAttack = f.attack
	var left: int = f.tell_left()
	if a.shape != BossAttack.Shape.CHARGE or a.move_mps <= 0.0:
		return left
	var gap: float = (at - f.body.pos).dot(f.aim) - f.body.radius_m - a.width_m * 0.5 - r
	return left + ceili(maxf(gap, 0.0) / (a.move_mps * SimClock.TICK_DT))


## The answer he acts on (a human reader may not have seen the tell yet).
func _live(f: BossFight) -> Answer:
	return _answer if human == null or human.reacts(f) else Answer.NONE


## Once per tick: the guard's rearm clock, the target, and the answer to a tell that just began.
func _read(f: BossFight) -> void:
	var g: PlayerGuard = arena.guard
	var up: bool = g != null and g.up()
	if stance != null and stance.parries != _parries:  # a parry landed: the next raise is armed
		_parries = stance.parries
		_waived = true
	elif up and _down > 0:  # a fresh raise spends it
		_waived = false
	_down = 0 if up else _down + 1
	_target = _nearest(f)
	if human != null:
		human.see(f)
	var telling: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	if not telling:
		_answer = Answer.NONE
		_seen = null
		_seen_t = 0
		return
	var again: bool = f.state == BossFight.State.WINDUP and f.t < _seen_t
	_seen_t = f.t if f.state == BossFight.State.WINDUP else 1 << 20
	if f.attack == _seen and not again:
		return  # the same tell, or its active window: the answer stands
	_seen = f.attack
	_answer = _pick(f, g)
	answers[_answer] = answers.get(_answer, 0) + 1


func _pick(f: BossFight, g: PlayerGuard) -> Answer:
	var a: BossAttack = f.attack
	if g == null or g.broken():
		return Answer.DODGE
	if a.parryable and stance != null:
		var me: Fighter = arena.rivet
		var wait: int = maxi(eta(f, me.pos, me.radius_m) - PARRY_EARLY, 0)
		if (_waived or _down + wait >= _rearm) and _rng.randf() < PARRY_P:
			return Answer.PARRY
	if a.blockable and f.brain != null:
		var cost: float = BossGuard.drain(a, f.brain.table) / maxf(g.tuning.meter_max, 1.0)
		if g.meter() - cost >= METER_SPARE:
			return Answer.BLOCK
	return Answer.DODGE


## The boss, or a standing add nearer than ADD_M.
func _nearest(f: BossFight) -> Fighter:
	var me: Vector2 = arena.rivet.pos
	var best: Fighter = f.moves.strike_first(me, ADD_M, f.body)  # Kronk's stuck magnet
	var best_d: float = minf(ADD_M, me.distance_to(f.body.pos) - f.body.radius_m)
	for a: BossFight in adds.fights if adds != null else []:
		var d: float = me.distance_to(a.body.pos) - a.body.radius_m
		if a.state != BossFight.State.DEFEATED and d < best_d:
			best = a.body
			best_d = d
	return best


## A swing is worth pressing: the target in reach, and no blow coming that he must dodge.
func _may_swing(f: BossFight) -> bool:
	if f.state in [BossFight.State.DEFEATED, BossFight.State.TRANSITION] or _target == null:
		return false
	var me: Fighter = arena.rivet
	if me.pos.distance_to(_target.pos) - _target.radius_m > SWING_M:
		return false
	var dodging: bool = _live(f) == Answer.DODGE and f.t >= BossBot.REACT_TICKS
	return not (dodging and _reaches(f, me.pos, me.radius_m + BossBot.CLEAR_M))


## The blow `f` tells will reach a body at `at` (its zone, or a charge's lane).
func _reaches(f: BossFight, at: Vector2, r: float) -> bool:
	var a: BossAttack = f.attack
	if a == null or a.shape == BossAttack.Shape.NONE:
		return a != null and a.damage > 0.0
	return BossZone.hits(a, f.origin, f.aim, at, r)
