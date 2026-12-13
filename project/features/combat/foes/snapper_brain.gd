class_name SnapperBrain
extends NewFoeBrain
## The snapper asks: did you roll on reflex? It stands close with its trap jaw held open (armed)
## and does two things. It strikes along a locked line (the tell: the neck coils back, the jaw
## gapes; locked for the last lock_s): he answers by stepping off the line or parrying. And while
## armed it watches: a roll begun inside watch_m, for any reason, is followed by the jaw and
## bitten as it ends, and a roll under its tell or through its strike turns into that. A bite
## holds him where he stands for hold_s (a hit on the snapper or a roll lets go; a raised guard
## saves the hp, not the hold: the jaw shuts on the arm). After every snap, hit
## or miss, the jaw hangs shut while it re-cocks (recock_s): disarmed, planted, the time to roll
## and to kill it. It has no close answer: walk up to it, do not roll up to it.

const P_WIND: int = 10
const P_LUNGE: int = 11
const P_CATCH: int = 12
const P_HOLD: int = 13
const HEAD_M: float = 0.8  # metres ahead of the body the jaw starts from

## The grab's head in metres while `jaw_out`: a clamp on lazy tongs that the open jaw lets fly
## (SnapperNeck draws it from the mouth to here). "Jaw" in this file is that grab.
var jaw_at: Vector2 = Vector2.ZERO
var jaw_out: bool = false
var holding: bool = false
var _flown_m: float = 0.0
var _hold_at: Vector2 = Vector2.ZERO
var _hurt_at_bite: int = 0
var _was_exposed: bool = true


func step(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	match phase:
		P_STALK:
			_stalk(mind, h, arena, map)
		P_WIND:
			_wind(mind, h, arena)
		P_LUNGE:
			_lunge(mind, h, arena, map)
		P_CATCH:
			_catch(mind, h, arena, map)
		P_HOLD:
			_hold(mind, h, arena)
		_:
			wait_out(mind, arena.tick)
	if jaw_out:  # the body stays turned along its reach
		h.facing = aim
		mind.agent.facing = aim
	_was_exposed = arena.rivet.exposed


func interrupt(tick: int, h: Fighter, mind: SquadMind) -> void:
	super.interrupt(tick, h, mind)
	jaw_out = false
	holding = false


## True while the jaw is open and set: a roll inside watch_m will be answered.
func armed(tick: int) -> bool:
	return phase == P_STALK and tick >= cooldown_until


func _stalk(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	var rivet: Fighter = arena.rivet
	roam(mind, h, arena, map, row.num("ring_m"))
	if not e.sees or not rivet.alive() or not armed(arena.tick):
		return
	var dist: float = h.pos.distance_to(rivet.pos)
	if _rolled(h, arena):
		attack_no += 1
		aim = h.pos.direction_to(rivet.pos)
		_loose(P_CATCH, row.ticks("snap_s"), mind, h, arena)
		arena.announce_tell(e.arch.alt_weapon.id)
	elif e.token and dist >= row.num("lunge_min_m") and dist <= row.num("lunge_max_m"):
		var eta: int = row.ticks("windup_s") + ceili(dist / _step_m())
		if book(arena, h, eta):
			wind_up(P_WIND, row.ticks("windup_s"), mind, h, arena)
			pose = TELL_A
			arena.announce_tell(e.arch.weapon.id)


## True on the tick Rivet starts a roll inside its watch.
func _rolled(h: Fighter, arena: CombatArena) -> bool:
	var near: bool = h.pos.distance_to(arena.rivet.pos) <= row.num("watch_m")
	return near and _was_exposed and not arena.rivet.exposed and arena.rivet.alive()


func _step_m() -> float:
	return row.num("jaw_mps") * SimClock.TICK_DT


func _wind(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	if _rolled(h, arena):  # a roll under its coiled neck: it does not wait for the lock
		aim = h.pos.direction_to(arena.rivet.pos)
		_loose(P_CATCH, row.ticks("snap_s"), mind, h, arena)
		return
	if winding(TELL_A, row.ticks("lock_s"), mind, h, arena):
		return
	_loose(P_LUNGE, ceili(row.num("jaw_reach_m") / _step_m()), mind, h, arena)
	lands_at = arena.tick + ceili((h.pos.distance_to(arena.rivet.pos) - HEAD_M) / _step_m())


## The jaw leaves the body: into `next` (the locked strike, or the chase of a roll).
func _loose(next: int, ticks: int, mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	begin(next, arena.tick, ticks)
	jaw_at = h.pos + aim * HEAD_M
	jaw_out = true
	_flown_m = HEAD_M
	pose = TELL_A
	h.swing_left = 0
	h.facing = aim
	mind.agent.vel = Vector2.ZERO
	mind.agent.aim = aim
	mind.agent.enter(EnemyAgent.State.FIRE, ticks)
	mind.agent.shot_tick = arena.tick


## The jaw flies the locked line. A step off it and it shuts on air; a roll and it follows.
func _lunge(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var next: Vector2 = jaw_at + aim * _step_m()
	pose = TELL_A
	if not arena.rivet.exposed and arena.rivet.alive():
		begin(P_CATCH, arena.tick, row.ticks("snap_s"))
		return
	if blocked(arena, map, jaw_at, next) or _flown_m >= row.num("jaw_reach_m"):
		_recock(mind, h)
		return
	jaw_at = next
	_flown_m += _step_m()
	if _in_bite(arena):
		_bite(mind.agent.arch.weapon, mind, h, arena, map)


## The jaw follows a rolling Rivet and shuts on the first tick he can be hurt again.
func _catch(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var rivet: Fighter = arena.rivet
	var gap: float = jaw_at.distance_to(rivet.pos)
	var next: Vector2 = jaw_at.move_toward(rivet.pos, minf(_step_m(), gap))
	pose = TELL_A
	aim = h.pos.direction_to(next) if h.pos.distance_to(next) > 0.1 else aim
	h.facing = aim
	var far: bool = h.pos.distance_to(next) > row.num("jaw_reach_m")
	if arena.tick >= until or not rivet.alive() or far or blocked(arena, map, jaw_at, next):
		_recock(mind, h)
		return
	jaw_at = next
	if rivet.exposed and _in_bite(arena):
		_bite(mind.agent.arch.alt_weapon, mind, h, arena, map)


func _in_bite(arena: CombatArena) -> bool:
	return jaw_at.distance_to(arena.rivet.pos) <= row.num("bite_r_m") + arena.rivet.radius_m


func _bite(
	w: EnemyWeapon, mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap
) -> void:
	var e: EnemyAgent = mind.agent
	e.aim = jaw_at.direction_to(arena.rivet.pos) if jaw_at != arena.rivet.pos else aim
	match NewFoeStrike.land(e, arena, map, w, e.arch.production_damage):
		NewFoeStrike.Result.PARRIED:
			jaw_out = false
			rest(P_STAGGER, STAGGER, row.ticks("parry_stagger_s"), mind, h)
			cooldown_until = until
		NewFoeStrike.Result.BLOCKED, NewFoeStrike.Result.HIT:
			holding = true
			pose = STRIKE_B
			_hold_at = arena.rivet.pos
			_hurt_at_bite = h.hurt_tick
			begin(P_HOLD, arena.tick, row.ticks("hold_s"))
		_:
			pass  # roll frames: the chase goes on


## Shut on him: he stays where he was bitten. A hit on the snapper or a roll lets go.
func _hold(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	var rivet: Fighter = arena.rivet
	pose = STRIKE_B
	mind.agent.state = EnemyAgent.State.FIRE
	if h.hurt_tick != _hurt_at_bite:
		holding = false
		jaw_out = false
		rest(P_STAGGER, STAGGER, row.ticks("cut_stagger_s"), mind, h)
		cooldown_until = until + row.ticks("recock_s")
		return
	if arena.tick >= until or not rivet.alive() or not rivet.exposed:
		_recock(mind, h)
		return
	rivet.pos = _hold_at
	jaw_at = _hold_at
	aim = h.pos.direction_to(_hold_at)


## Hit or miss, the jaw hangs shut while the spring is wound again: disarmed and planted (its
## head snaps forward and shut for a moment first: the strike drawing).
func _recock(mind: SquadMind, h: Fighter) -> void:
	holding = false
	jaw_out = false
	struck_pose = STRIKE_A
	rest(P_RECOVER, RECOVER, row.ticks("recock_s"), mind, h)
	cooldown_until = until
