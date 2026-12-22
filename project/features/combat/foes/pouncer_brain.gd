class_name PouncerBrain
extends NewFoeBrain
## The pouncer asks one question: are you watching me? It circles at ring_m, folds down (the
## crouch is the tell; the aim follows Rivet until the last lock_s), then leaps along the locked
## line and skids past where he stood. A sidestep in the lock earns the long landing; a roll
## passes through it; a raised guard bounces it; a perfect parry drops it for parry_stagger_s.
## Shooting it while it circles provokes the leap, and a rush is answered with a rake.

const P_CROUCH: int = 10
const P_LEAP: int = 11
const P_RAKE: int = 12
## A provoked leap is forgotten when no clear line opens within this many ticks.
const PROVOKE_KEEP: int = 2 * SimClock.TICK_RATE
## Metres a parried or blocked leap is thrown back along its own line.
const BOUNCE_M: float = 0.9

var leap_left_m: float = 0.0
var landed: NewFoeStrike.Result = NewFoeStrike.Result.MISS
var provoked_at: int = -1
## The tick it began waiting for its mate to stand apart (-1 = not waiting; NewFoePace).
var pair_since: int = -1
var _touched: bool = false
var _juke_until: int = -1
var _juke_ready: int = 0
var _juke_dir: Vector2 = Vector2.ZERO
var _hurt_seen: int = -1000000


func step(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	match phase:
		P_STALK:
			_stalk(mind, h, arena, map)
		P_CROUCH:
			_crouch(mind, h, arena)
		P_LEAP:
			_leap(mind, h, arena, map)
		P_RAKE:
			_rake(mind, h, arena, map)
		_:
			wait_out(mind, arena.tick)


func interrupt(tick: int, h: Fighter, mind: SquadMind) -> void:
	super.interrupt(tick, h, mind)
	provoked_at = -1


func _stalk(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	var tick: int = arena.tick
	if not _juke(h, arena, map) and not NewFoePace.faces(self, mind, h, arena, row.num("rake_m")):
		roam(mind, h, arena, map, row.num("ring_m"))
	e.pos = h.pos
	if h.hurt_tick > _hurt_seen:
		_hurt_seen = h.hurt_tick
		if provoked_at < 0:
			provoked_at = tick + row.ticks("provoke_s")
	if provoked_at >= 0 and tick > provoked_at + PROVOKE_KEEP:
		provoked_at = -1
	if tick < cooldown_until or not e.sees or not arena.rivet.alive():
		return
	var dist: float = h.pos.distance_to(arena.rivet.pos)
	if NewFoePace.close_ready(self, e, tick, dist <= row.num("rake_m"), arena):
		wind_up(P_RAKE, row.ticks("rake_tell_s"), mind, h, arena)
		pose = TELL_B
		arena.announce_tell(e.arch.alt_weapon.id)
	elif dist >= row.num("leap_min_m") and dist <= row.num("leap_max_m"):
		var step_m: float = row.num("leap_mps") * SimClock.TICK_DT
		var eta: int = row.ticks("crouch_s") + ceili(_gap(arena, dist) / step_m)
		var provoked: bool = provoked_at >= 0 and tick >= provoked_at
		provoked = provoked and NewFoePace.answers(arena, e, tick + eta)  # n43
		var holds: bool = NewFoePace.pair_holds(self, e, h, arena)
		if provoked or (e.token and not holds and book(arena, h, eta)):
			provoked_at = -1
			pair_since = -1
			lands_at = tick + eta
			wind_up(P_CROUCH, row.ticks("crouch_s"), mind, h, arena)
			pose = TELL_A
			arena.announce_tell(e.arch.weapon.id)


## The metres of a leap of `reach` before the body touches him.
func _gap(arena: CombatArena, reach: float) -> float:
	return maxf(reach - row.num("contact_m") - arena.rivet.radius_m, 0.0)


## The hop aside from a round of Rivet's coming down its line: true while it is hopping.
func _juke(h: Fighter, arena: CombatArena, map: GuardRouteMap) -> bool:
	if arena.tick >= _juke_until and arena.tick >= _juke_ready:
		var line: Vector2 = _incoming(h, arena)
		if line != Vector2.ZERO:
			var side: Vector2 = line.orthogonal()
			_juke_dir = side if side.dot(h.pos - arena.rivet.pos) >= 0.0 else -side
			_juke_until = arena.tick + row.ticks("juke_s")
			_juke_ready = _juke_until + row.ticks("juke_cooldown_s")
	if arena.tick >= _juke_until:
		return false
	var hop: float = row.num("juke_m") / maxf(float(row.ticks("juke_s")), 1.0)
	h.pos = keep_out(arena, slide(arena, map, h.pos, h.pos + _juke_dir * hop), h.radius_m)
	return true


## The direction of a round of Rivet's that will pass through this body (ZERO when none will).
func _incoming(h: Fighter, arena: CombatArena) -> Vector2:
	for s: Shot in arena.shots:
		if not s.from_rivet or s.vel == Vector2.ZERO:
			continue
		var dir: Vector2 = s.vel.normalized()
		var rel: Vector2 = h.pos - s.pos
		var along: float = rel.dot(dir)
		if (
			along > 0.0
			and along <= row.num("juke_see_m")
			and absf(rel.cross(dir)) <= h.radius_m + 0.3
		):
			return dir
	return Vector2.ZERO


## Folded down. The aim and the length of the leap follow Rivet until the lock.
func _crouch(mind: SquadMind, h: Fighter, arena: CombatArena) -> void:
	var e: EnemyAgent = mind.agent
	var lock: int = row.ticks("lock_s")
	var step_m: float = row.num("leap_mps") * SimClock.TICK_DT
	if until - arena.tick > lock:
		var reach: float = minf(h.pos.distance_to(arena.rivet.pos), row.num("leap_max_m"))
		leap_left_m = reach + row.num("overshoot_m")
		lands_at = until + ceili(_gap(arena, reach) / step_m)  # he may have closed in since
	if winding(TELL_A, lock, mind, h, arena):
		return
	begin(P_LEAP, arena.tick, ceili(leap_left_m / step_m))
	_touched = false
	landed = NewFoeStrike.Result.MISS
	e.enter(EnemyAgent.State.FIRE, until - began)
	e.shot_tick = arena.tick


## In the air along the locked line: one contact at most, a wall or the arena's edge ends it.
func _leap(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	var step_m: float = row.num("leap_mps") * SimClock.TICK_DT
	var next: Vector2 = h.pos + aim * step_m
	var walled: bool = blocked(arena, map, h.pos, next)
	pose = STRIKE_A
	if not walled:
		h.pos = next
		leap_left_m -= step_m
	e.pos = h.pos
	e.aim = aim
	h.facing = aim
	e.facing = aim
	var reach: float = row.num("contact_m") + arena.rivet.radius_m
	if not _touched and h.pos.distance_to(arena.rivet.pos) <= reach:
		_touched = true
		landed = NewFoeStrike.land(e, arena, map, e.arch.weapon, e.arch.production_damage)
		if landed == NewFoeStrike.Result.PARRIED or landed == NewFoeStrike.Result.BLOCKED:
			var parried: bool = landed == NewFoeStrike.Result.PARRIED
			h.pos = slide(arena, map, h.pos, h.pos - aim * BOUNCE_M)  # thrown back off his arm
			e.pos = h.pos
			if not parried:
				arena.guard.strain(row.num("block_strain"), false)  # the whole body on the guard
			var rest_as: int = P_STAGGER if parried else P_RECOVER
			var key: String = "parry_stagger_s" if parried else "land_block_s"
			_end(rest_as, STAGGER if parried else RECOVER, key, mind, h)
			return
	if walled or leap_left_m <= 0.0:
		h.pos = keep_out(arena, h.pos, h.radius_m)
		e.pos = h.pos
		var hit: bool = landed == NewFoeStrike.Result.HIT
		struck_pose = STRIKE_A if hit else &""
		_end(P_RECOVER, RECOVER, "land_hit_s" if hit else "land_miss_s", mind, h)


## The close answer to a rush: the blade goes up (locked from the start), one step in, the slash.
func _rake(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	if winding(TELL_B, until - began, mind, h, arena):
		return
	var next: Vector2 = h.pos + aim * row.num("rake_step_m")
	if not blocked(arena, map, h.pos, next):
		h.pos = next
		e.pos = next
	e.aim = aim
	e.shot_tick = arena.tick
	struck_pose = STRIKE_B
	var to: Vector2 = arena.rivet.pos - h.pos
	var w: EnemyWeapon = e.arch.alt_weapon
	if w.strikes(aim, to, arena.rivet.radius_m) and map.sight_line(h.pos, arena.rivet.pos):
		var got: NewFoeStrike.Result = NewFoeStrike.land(e, arena, map, w, row.num("rake_damage"))
		if got == NewFoeStrike.Result.PARRIED:
			struck_pose = &""
			_end(P_STAGGER, STAGGER, "parry_stagger_s", mind, h)
			return
	_end(P_RECOVER, RECOVER, "rake_recover_s", mind, h)


func _end(next: int, pose_name: StringName, key: String, mind: SquadMind, h: Fighter) -> void:
	rest(next, pose_name, row.ticks(key), mind, h)
	cooldown_until = until + mind.agent.arch.weapon.cooldown_ticks
