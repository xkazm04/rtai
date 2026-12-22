class_name WinchBrain
extends NewFoeBrain
## The winch asks: where are you standing? It winds the hook arm back (the tell; locked for the
## last lock_s), throws along the locked line and reels a caught Rivet in to a piston punch. He
## answers by rolling the throw, parrying the hook, hitting the robot to cut the cable, or
## parrying the punch on arrival. A raised guard stops neither the hook nor the punch after a
## reel; a missed hook leaves it reeling in. It stands behind a melee line (NewFoeGround).

const P_WINDUP: int = 10
const P_THROW: int = 11
const P_REEL: int = 12
const P_RETRACT: int = 13
const P_PUNCH: int = 14
const HAND_M: float = 0.7  # metres ahead of the body the hook leaves the arm
## Ticks at the end of the punch's wind-up with the aim locked.
const PUNCH_LOCK: int = 8
## The hook's head in metres while `hook_out` (the cable view draws from the arm to here).
var hook_at: Vector2 = Vector2.ZERO
var hook_out: bool = false
var latched: bool = false
var _flown_m: float = 0.0
var _hurt_at_latch: int = 0
## The punch being wound follows a reel: Rivet's guard arm was on the hook.
var _hauled: bool = false
## n44: how he hunts a runner (null = --turns-n44 off), and how long the cable may still be.
var _hunt: WinchHunt = WinchHunt.new() if WinchHunt.on() else null
var _cable_m: float = 0.0
var _slack_m: float = 0.0001 if _hunt != null else 0.0


func _init() -> void:
	lock_more = WinchHunt.LOCK_MORE if _hunt != null else 0


func step(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	if _hunt != null:
		_hunt.watch(arena.squad_ai.pit)
	match phase:
		P_STALK:
			_stalk(mind, h, arena, map)
		P_WINDUP:
			_windup(mind, h, arena)
		P_THROW:
			_throw(mind, h, arena, map)
		P_REEL:
			_reel(mind, h, arena, map)
		P_RETRACT:
			_retract(mind, h, arena.tick)
		P_PUNCH:
			_punch(mind, h, arena, map)
		_:
			wait_out(mind, arena.tick)


func interrupt(tick: int, h: Fighter, mind: SquadMind) -> void:
	super.interrupt(tick, h, mind)
	hook_out = false
	latched = false


func _stalk(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	var pit: EnemyPit = arena.squad_ai.pit
	var spot: Vector2 = NewFoeGround.behind_line(e, pit, row)  # the reel drags him into the line
	var punch_m: float = row.num("punch_m")
	if _hunt != null:
		punch_m = minf(punch_m, WinchHunt.fist_m(e, arena.rivet))
	if NewFoePace.faces(self, mind, h, arena, punch_m):
		pass
	elif spot.is_finite():
		walk(mind, h, arena, map, NewFoeGround.to_spot(e, pit, spot))
	elif _hunt != null and _hunt.chases(e, pit.rivet_pos, row):
		walk(mind, h, arena, map, _hunt.cut_off(e, pit.rivet_pos))
	else:
		roam(mind, h, arena, map, row.num("ring_m"))
	if not e.sees or not arena.rivet.alive():
		return
	var dist: float = h.pos.distance_to(arena.rivet.pos)
	if NewFoePace.close_ready(self, e, arena.tick, dist <= punch_m, arena):
		_rear_back(row.ticks("punch_tell_s"), mind, h, arena)
		_hauled = false
	elif arena.tick >= cooldown_until and e.token:
		var eta: int = (
			row.ticks("windup_s") + ceili(dist / (row.num("hook_mps") * SimClock.TICK_DT))
		)
		var in_range: bool = dist >= row.num("throw_min_m") and dist <= row.num("throw_max_m")
		in_range = in_range and (_hunt == null or _hunt.worth(h.pos, arena.rivet.pos, row))
		if in_range and book(arena, h, eta):
			wind_up(P_WINDUP, row.ticks("windup_s"), mind, h, arena)
			pose = TELL_A
			arena.announce_tell(e.arch.weapon.id)


func _rear_back(ticks: int, mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	wind_up(P_PUNCH, ticks, mind, h, arena)
	pose = TELL_B
	arena.announce_tell(mind.agent.arch.alt_weapon.id)


func _windup(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	var e: EnemyAgent = mind.agent
	var kept: Vector2 = aim
	var lock: int = row.ticks("lock_s") + lock_more
	if winding(TELL_A, lock, mind, h, arena):
		if _hunt != null:  # n44: the arm points where he will run into the hook, until the lock
			var left: int = until - arena.tick
			if left > lock:
				kept = _hunt.leads(h.pos, SquadMemory.target(arena), left, row)
			aim = kept
			h.facing = aim
			e.facing = aim
		return
	var step_m: float = row.num("hook_mps") * SimClock.TICK_DT
	begin(P_THROW, arena.tick, ceili(row.num("hook_reach_m") / step_m))
	lands_at = arena.tick + ceili((h.pos.distance_to(arena.rivet.pos) - HAND_M) / step_m)
	hook_at = h.pos + aim * HAND_M
	hook_out = true
	latched = false
	_flown_m = HAND_M
	e.enter(EnemyAgent.State.FIRE, until - began)
	e.shot_tick = arena.tick


## The hook flies the locked line. A prop stops it; Rivet in its way is caught, or turns it.
func _throw(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	var step_m: float = row.num("hook_mps") * SimClock.TICK_DT
	var next: Vector2 = hook_at + aim * step_m
	pose = STRIKE_A
	e.aim = aim
	if blocked(arena, map, hook_at, next) or _flown_m >= row.num("hook_reach_m"):
		_miss(mind, h)
		return
	hook_at = next
	_flown_m += step_m
	if hook_at.distance_to(arena.rivet.pos) > row.num("hook_r_m") + arena.rivet.radius_m:
		return
	match NewFoeStrike.hook(e, h, arena):
		NewFoeStrike.Result.PARRIED:
			hook_out = false
			rest(P_STAGGER, STAGGER, row.ticks("parry_stagger_s"), mind, h)
			cooldown_until = until + e.arch.weapon.cooldown_ticks
		NewFoeStrike.Result.HIT:
			latched = true
			_hurt_at_latch = h.hurt_tick
			_cable_m = h.pos.distance_to(arena.rivet.pos)
			begin(P_REEL, arena.tick, row.ticks("reel_max_s"))


## Hauling. A hit on the winch cuts the cable; roll frames slip it; a prop between them snags it.
func _reel(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var rivet: Fighter = arena.rivet
	pose = TELL_B
	mind.agent.state = EnemyAgent.State.FIRE
	aim = h.pos.direction_to(rivet.pos)
	h.facing = aim
	mind.agent.facing = aim
	if _cable_off(mind, h, arena, map):
		return
	_pull(mind, h, arena, map)
	hook_at = rivet.pos
	if h.pos.distance_to(rivet.pos) <= row.num("reel_stop_m") + _slack_m:
		latched = _hunt != null  # n44: the cable holds him until the fist lands
		hook_out = latched
		_rear_back(row.ticks("haul_tell_s"), mind, h, arena)
		_hauled = true


## What ends the cable early: a hit on the winch cuts it, a roll slips it, a prop snags it.
func _cable_off(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> bool:
	var rivet: Fighter = arena.rivet
	if h.hurt_tick != _hurt_at_latch:
		latched = false
		hook_out = false
		rest(P_STAGGER, STAGGER, row.ticks("cut_stagger_s"), mind, h)
		cooldown_until = until + mind.agent.arch.weapon.cooldown_ticks
		return true
	var slipped: bool = not rivet.exposed or not rivet.alive()
	if slipped or arena.tick >= until or blocked(arena, map, h.pos, rivet.pos):
		_miss(mind, h)
		return true
	return false


## One tick of the reel.
func _pull(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var rivet: Fighter = arena.rivet
	var step_m: float = row.num("reel_mps") * SimClock.TICK_DT
	if _hunt != null:
		_cable_m = maxf(_cable_m - step_m, row.num("reel_stop_m"))
		WinchHunt.tow(mind.agent, h, arena, map, _cable_m)
		return
	var pull: Vector2 = rivet.pos + rivet.pos.direction_to(h.pos) * step_m
	if not blocked(arena, map, rivet.pos, pull):
		rivet.pos = pull


## The hook caught nothing: the winch stands reeling its cable in, open.
func _miss(mind: SquadMind, h: Fighter) -> void:
	latched = false
	begin(P_RETRACT, now, row.ticks("retract_s"))
	mind.agent.token = false
	mind.agent.enter(EnemyAgent.State.RECOVER, until - began)
	h.swing_left = 0


func _retract(mind: SquadMind, h: Fighter, tick: int) -> void:
	pose = RECOVER
	mind.agent.vel = Vector2.ZERO
	var home: Vector2 = h.pos + aim * HAND_M
	hook_at = hook_at.lerp(home, 1.0 / maxf(float(until - tick), 1.0))
	if tick >= until:
		hook_out = false
		cooldown_until = tick + mind.agent.arch.weapon.cooldown_ticks
		phase = P_STALK
		mind.agent.enter(EnemyAgent.State.ENGAGE)


## Reared back (the haul's lean is the same drawing), then the piston fist along the aim.
func _punch(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	if latched and arena.tick < until:  # n44
		if _cable_off(mind, h, arena, map):
			return
		_pull(mind, h, arena, map)
		hook_at = arena.rivet.pos
	if winding(TELL_B, PUNCH_LOCK, mind, h, arena):
		return
	latched = false
	hook_out = false
	e.aim = aim
	e.shot_tick = arena.tick
	struck_pose = STRIKE_B
	var w: EnemyWeapon = e.arch.alt_weapon
	var to: Vector2 = arena.rivet.pos - h.pos
	var parried: bool = false
	if w.strikes(aim, to, arena.rivet.radius_m) and map.sight_line(h.pos, arena.rivet.pos):
		var amount: float = e.arch.production_damage if _hauled else row.num("punch_damage")
		var got: NewFoeStrike.Result = (
			NewFoeStrike.land_past_guard(e, arena, map, w, amount)
			if _hauled
			else NewFoeStrike.land(e, arena, map, w, amount)
		)
		parried = got == NewFoeStrike.Result.PARRIED
	if parried:
		struck_pose = &""
		rest(P_STAGGER, STAGGER, row.ticks("parry_stagger_s"), mind, h)
	else:
		rest(P_RECOVER, RECOVER, row.ticks("punch_recover_s"), mind, h)
	cooldown_until = maxi(cooldown_until, until + w.cooldown_ticks)
