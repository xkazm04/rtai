class_name FoeAttacks
extends RefCounted
## Explicit gauntlet spawns fire their enemies.json rounds in the arena's normal projectile loop.


## `may_fire` false (a FoeGait in TRAVEL or settling) is handled like no token: no round.
static func trigger(e: EnemyAgent, h: Fighter, arena: CombatArena, may_fire: bool = true) -> Shot:
	h.cooldown = maxi(0, h.cooldown - 1)
	if not may_fire or not e.token or not e.has_shot_at(arena.rivet.pos):
		h.burst_left = 0
		h.swing_left = 0
		return null
	var w: EnemyWeapon = e.arch.weapon
	if h.burst_left == 0:
		if h.cooldown > 0:
			return null
		h.burst_left = w.burst
		h.burst_gap = 0
	if h.burst_gap > 0:
		h.burst_gap -= 1
		return null
	h.burst_left -= 1
	h.burst_gap = w.burst_gap_ticks
	if h.burst_left == 0:
		h.cooldown = w.cooldown_ticks
	e.shot_tick = arena.tick
	e.state = EnemyAgent.State.FIRE
	return round_from(h, w)


static func round_from(h: Fighter, w: EnemyWeapon) -> Shot:
	var shot: Shot = Shot.new()
	equip_round(shot, h, w)
	return shot


static func equip_round(shot: Shot, h: Fighter, w: EnemyWeapon) -> void:
	shot.pos = h.pos + h.facing * (h.radius_m + 0.1)
	shot.origin = shot.pos
	shot.vel = h.facing * w.speed_mps
	shot.from_rivet = false
	shot.weapon = w.id
	shot.damage = w.damage
	shot.left_m = w.reach_m
	shot.shooter_id = h.id


static func melee_hit(e: EnemyAgent, arena: CombatArena, map: GuardRouteMap) -> void:
	strike_hit(e, arena, map, e.arch.weapon, e.arch.production_damage)


## One melee blow of `w` along e.aim: `amount` Rivet HP, then w's knockback where the map allows.
static func strike_hit(
	e: EnemyAgent, arena: CombatArena, map: GuardRouteMap, w: EnemyWeapon, amount: float
) -> void:
	arena.hit_dir = e.aim
	arena.hit_at = arena.rivet.pos
	amount *= DuelParry.blow_k(arena, w.id)  # 1 with --stance off
	arena.damage(arena.rivet, amount, e.id, w.id, &"melee")
	if w.knockback_m > 0.0 and not DuelParry.turned(arena, e.id):
		var end: Vector2 = arena.rivet.pos + e.aim * w.knockback_m
		if map.region().has_point(end) and map.clear_line(arena.rivet.pos, end):
			if arena.settle != null:  # n43 hunt: slid, as a boss's blow slides him
				arena.settle.throw(arena.rivet, e.aim * w.knockback_m)
			else:
				arena.rivet.pos = end


## n39 --squad-tactics: no new swing into the guard that just parried (SquadParry).
static func _wary(e: EnemyAgent, arena: CombatArena) -> bool:
	var pit: EnemyPit = arena.squad_ai.pit if arena.squad_ai != null else null
	return pit != null and pit.tactics != null and pit.tactics.parry.wary(e, pit)


## Plant for the row's tell, then resolve the locked arc (EnemyWeapon.strikes) against Rivet now.
static func swing(mind: SquadMind, h: Fighter, arena: CombatArena, map: GuardRouteMap) -> void:
	var e: EnemyAgent = mind.agent
	e.cooldown = maxi(0, e.cooldown - 1)
	if not e.token or mind.motion == EnemyAgent.State.PANIC:
		h.swing_left = 0
		return
	var to: Vector2 = arena.rivet.pos - h.pos
	if h.swing_left == 0:
		var reach: float = e.arch.weapon.reach_m + arena.rivet.radius_m
		if not e.sees or to.length() > reach or e.cooldown > 0 or _wary(e, arena):
			return
		if not SquadConductor.starts(arena, e, e.arch.telegraph_ticks):  # n43: not its beat
			return
		h.swing_tick = arena.tick
		h.swing_left = e.arch.telegraph_ticks
		e.aim = to.normalized()
		arena.announce_tell(e.arch.weapon.id)
	else:
		h.swing_left -= 1
	e.state = EnemyAgent.State.WINDUP
	h.facing = e.aim
	if h.swing_left > 0:
		return
	e.state = EnemyAgent.State.FIRE
	e.cooldown = e.arch.weapon.cooldown_ticks
	e.token = false
	if e.arch.weapon.strikes(e.aim, to, arena.rivet.radius_m):
		if map.sight_line(h.pos, arena.rivet.pos):
			FoeAttacks.melee_hit(e, arena, map)
