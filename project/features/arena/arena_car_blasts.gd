class_name ArenaCarBlasts
extends RefCounted
## A blowing car in a fight (w07 VC-04), applied by ArenaCarCombat: the blast deals blast_damage
## fighter hp at its centre, linear to 0 at blast_m, to every exposed live fighter that no
## wall_high or cover_high box shields (as RivetBlast.falloff), as `car_blast` / `blown` through
## CombatArena.damage (so n36's damaged drives the numbers, bars and hit tone); hostiles inside
## knock_m are knocked down (the FightAreas rule); Rivet takes rivet_k of it (owner Call 2). Cars
## in chain_m take chain_hp; the wreck leaves a fire patch; FightAreas notes the blast for the view.

const WEAPON: StringName = &"car_blast"

var blasts: int = 0
var chains: int = 0
var knockdowns: int = 0
var deaths: int = 0
## w07 VC-16: breakable props this blast knocked flat (the city world under --props-break).
var props: int = 0
var _r: VehicleCombatRules = null


func _init(rules: VehicleCombatRules) -> void:
	_r = rules


## Blows car `b` (blast state in `fuse`), hurting fighters and chaining to cars; returns the cars
## this blast wrecked outright (they blow next, in order).
func blow(c: ArenaCarCombat, b: VehicleBody, by_id: int) -> Array[VehicleBody]:
	var fuse: VehicleBlast = c.fuse
	if c.service.driving == b:
		@warning_ignore("return_value_discarded")
		c.service.exit()  # w07 VC-07: thrown out at the door, into the blast
	fuse.blow(b, c.service.rules)
	blasts += 1
	var at: Vector2 = b.pos
	var areas: FightAreas = c.arena.areas
	var radius: float = _r.num(_r.blast, "blast_m", 4.5)
	if areas != null:
		areas.note_blast(at, radius, c.arena.tick)
		var fire_s: float = _r.num(_r.blast, "fire_s", 24.0)
		areas.add_patch(
			at,
			_r.num(_r.blast, "fire_r_m", 1.6),
			roundi(fire_s * SimClock.TICK_RATE),
			_r.num(_r.blast, "fire_dps", 0.5)
		)
	_fighters(c, at, radius, by_id)
	props += c.service.world.knock_near(at, radius)  # w07 VC-16: none unless --props-break
	var out: Array[VehicleBody] = []
	for o: VehicleBody in fuse.chained(c.service.cars, at, b.id):
		var was: VehicleBody.State = o.state
		o.hp_lost += _r.num(_r.blast, "chain_hp", 60.0)
		o.state = c.service.rules.state_for(o.hp_lost, o.soul_hijacked)
		chains += 1
		c.last_by[o.id] = by_id
		if fuse.hurt(o, was):
			out.append(o)
	c.wrecked(b, &"blast")
	return out


func _fighters(c: ArenaCarCombat, at: Vector2, radius: float, by_id: int) -> void:
	var arena: CombatArena = c.arena
	var full: float = _r.num(_r.blast, "blast_damage", 3.0)
	var knock_m: float = _r.num(_r.blast, "knock_m", 2.5)
	for f: Fighter in arena.hostiles.duplicate():
		if not f.alive() or not f.exposed:
			continue
		var d: float = maxf(f.pos.distance_to(at) - f.radius_m, 0.0)
		if d >= radius or c.walls.blocks_kinds(at, f.pos, RivetBlast.HIGH):
			continue
		var dir: Vector2 = at.direction_to(f.pos) if f.pos != at else Vector2.RIGHT
		if d < knock_m and arena.areas != null:
			knockdowns += 1
			arena.areas._fx(f).down_ticks = FightAreas.DOWN_TICKS
		arena.hit_dir = dir
		arena.hit_at = f.pos - dir * f.radius_m
		arena.damage(f, full * VehicleBlast.falloff(d, radius), by_id, WEAPON, &"blown")
		deaths += 0 if f.alive() else 1
		arena.struck.emit(f, dir, not f.alive(), WEAPON)
	var r: Fighter = arena.rivet
	if r.alive() and not c.seated_rivet():
		var dr: float = maxf(r.pos.distance_to(at) - r.radius_m, 0.0)
		if dr < radius and not c.walls.blocks_kinds(at, r.pos, RivetBlast.HIGH):
			var k: float = _r.num(_r.blast, "rivet_k", 0.5)
			@warning_ignore("return_value_discarded")
			RivetBlast.hit(arena, at, full * VehicleBlast.falloff(dr, radius) * k, WEAPON, by_id)
