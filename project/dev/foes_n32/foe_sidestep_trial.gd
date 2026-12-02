extends RefCounted
## n32 foes b6: one melee foe, one scripted Rivet, the real CombatArena + ArenaSquad on a bare map.
## Rivet stands straight on until the foe's tell starts, waits `delay` ticks, then walks sideways
## (mode `side`), at the foe (`straight_on`, speed 0 = stands). Records the strike tick's geometry
## (Rivet's centre against the locked aim) whether or not it hit. Measures only.

const LIMIT_TICKS: int = 900
const AFTER_TICKS: int = 24

## weapon id -> hit_half_width_m forced onto the arena's roster row (--widths); empty = the table's.
var widths: Dictionary = {}


func rivet_radius() -> float:
	return CombatTuning.shipped().rivet["radius_m"]


func geometry(id: StringName) -> Dictionary:
	var a: EnemyRoster.Archetype = EnemyRoster.shipped(EnemyRoster.TABLE, true).archetype(id)
	return {
		"foe": String(id),
		"weapon": String(a.weapon.id),
		"reach_m": a.weapon.reach_m,
		"telegraph_ticks": a.telegraph_ticks,
	}


func run(id: StringName, delay: int, speed: float, mode: String) -> Dictionary:
	var rng: RandomNumberGenerator = RngRegistry.new(1).stream(&"combat")
	var bus: EventBus = EventBus.new()
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), bus, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.rivet.weapon = &"gloria"
	var w: EnemyWeapon = arena.squad_ai.pit.roster.archetype(id).weapon
	if widths.has(String(w.id)):
		w.hit_half_width_m = str(widths[String(w.id)]).to_float()
	var h: Fighter = arena.squad_ai.spawn_member(arena, Vector2(5, 0), id)
	var out: Dictionary = _walk(arena, h, delay, speed, mode)
	out["hit_half_width_m"] = w.hit_half_width_m
	bus.free()
	return out


func _walk(arena: CombatArena, h: Fighter, delay: int, speed: float, mode: String) -> Dictionary:
	var out: Dictionary = {"hit": false, "struck": false, "tell_tick": -1}
	var dir: Vector2 = Vector2.ZERO
	var tell_tick: int = -1
	var hp: float = arena.rivet.hp
	for tick: int in range(1, LIMIT_TICKS + 1):
		var mind: SquadMind = arena.squad_ai.minds.get(h.id)
		if tell_tick < 0 and mind != null and h.swing_left > 0:
			tell_tick = tick
			var aim: Vector2 = mind.agent.aim
			dir = aim.orthogonal() if mode == "side" else -aim
			out["tell_tick"] = tick
			out["tell_dist_m"] = h.pos.distance_to(arena.rivet.pos)
		if tell_tick >= 0 and tick >= tell_tick + delay:
			arena.rivet.pos += dir * speed * SimClock.TICK_DT
		var pit: EnemyPit = arena.squad_ai.pit
		pit.rivet_pos = arena.rivet.pos
		pit.shots = arena.shots
		var striking: bool = tell_tick >= 0 and h.swing_left == 1
		var rel: Vector2 = arena.rivet.pos - h.pos
		var aim_now: Vector2 = mind.agent.aim if mind != null else Vector2.RIGHT
		arena.step(tick)
		if striking and not out["struck"]:
			_strike(out, tick, rel, aim_now)
			out["hit"] = arena.rivet.hp < hp
			if out["hit"] or h.archetype != &"shield_robot":
				return out
			# wk03 CB-14: the shield robot's slab lands after its lunge (FoeShield.LUNGE_TICKS),
			# not on the wind-up's last tick: keep stepping (and sidestepping) through it.
			out["hit"] = _lunge_lands(arena, dir, speed, hp)
			return out
		if tell_tick >= 0 and tick > tell_tick + mind.agent.arch.telegraph_ticks + AFTER_TICKS:
			break
	return out


func _strike(out: Dictionary, tick: int, rel: Vector2, aim: Vector2) -> void:
	out["struck"] = true
	out["strike_tick"] = tick
	out["since_tell"] = tick - int(str(out["tell_tick"]))
	out["dist_m"] = rel.length()
	out["forward_m"] = rel.dot(aim)
	out["lateral_m"] = absf(rel.cross(aim))
	out["angle_deg"] = rad_to_deg(absf(aim.angle_to(rel)))


## The shield robot's lunge after its wind-up: Rivet keeps moving along `dir`; true when the slab's
## end-of-lunge test (FoeShoveZone) takes his hp.
func _lunge_lands(arena: CombatArena, dir: Vector2, speed: float, hp: float) -> bool:
	for i: int in FoeShield.LUNGE_TICKS + 2:
		arena.rivet.pos += dir * speed * SimClock.TICK_DT
		arena.squad_ai.pit.rivet_pos = arena.rivet.pos
		arena.step(arena.tick + 1)
		if arena.rivet.hp < hp:
			return true
	return false
