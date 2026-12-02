class_name ArenaCarHits
extends RefCounted
## What hurts a car in a fight (w07 VC-03), applied once a tick by ArenaCarCombat after the stage
## and the cars stepped: every round a car stopped (walls.struck: its own damage and weapon), every
## blast noted this tick (FightAreas.blasts: the weapon whose splash radius it is, its splash
## damage with linear falloff to the car's hull) and the fire patches a car stands in (burn). All
## through VehicleDamage.hurt_by (the car armour row). A seized car is DentStage's: skipped.

## Blasts already applied ([x, y, radius, tick]); a blast is noted with the tick before the arena
## steps (a wall cull), so the tick alone cannot tell a new one.
var _done: Dictionary[Vector4, bool] = {}
## Splash radius -> [weapon id, splash damage in table units] (weapons.json rows with a splash).
var _by_radius: Dictionary[float, Array] = {}
var _now: Array[VehicleBody] = []


## Applies this tick's hits; returns the cars they wrecked outright (to blow now).
func apply(c: ArenaCarCombat) -> Array[VehicleBody]:
	_now.clear()
	for rec: Array in c.walls.struck:
		var shot: Shot = rec[1]
		var at: Vector2 = rec[2]
		var id: int = rec[0]
		var b: VehicleBody = car(c, id)
		if b != null:
			c.last_by[b.id] = shot.shooter_id
		_hurt(c, b, shot.damage, shot.weapon, at)
	var areas: FightAreas = c.arena.areas
	if areas == null:
		return _now
	_blasts(c, areas)
	for p: Vector4 in areas.patches:
		for b: VehicleBody in c.service.cars:
			if b.pos.distance_to(Vector2(p.x, p.y)) <= p.z + VehicleCover.HALF.y:
				_hurt(c, b, p.w * SimClock.TICK_DT, &"burn", b.pos)
	return _now


func _blasts(c: ArenaCarCombat, areas: FightAreas) -> void:
	var live: Dictionary[Vector4, bool] = {}
	for i: int in areas.blasts.size():
		var bl: Vector3 = areas.blasts[i]
		var key: Vector4 = Vector4(bl.x, bl.y, bl.z, areas.blast_ticks[i])
		live[key] = true
		if _done.has(key):
			continue
		var row: Array = _weapon_of(bl.z)
		if row.is_empty():
			continue
		var at: Vector2 = Vector2(bl.x, bl.y)
		for b: VehicleBody in c.service.cars:
			var d: float = maxf(b.pos.distance_to(at) - VehicleCover.HALF.y, 0.0)
			if d < bl.z:
				var splash: float = row[1]
				var weapon: StringName = row[0]
				_hurt(c, b, splash * areas.hp_scale * (1.0 - d / bl.z), weapon, at)
	_done = live


func _hurt(
	c: ArenaCarCombat, b: VehicleBody, amount: float, weapon: StringName, at: Vector2
) -> void:
	if b == null or amount <= 0.0 or not VehicleCover.covers(b):
		return
	if b.state == VehicleBody.State.WRECK:
		return
	var before: float = b.hp_lost
	var was: VehicleBody.State = b.state
	@warning_ignore("return_value_discarded")
	c.service.rules.hurt_by(b, amount, weapon)
	c.car_damaged.emit(b.id, b.hp_lost - before, weapon, at)
	if b == c.service.driving and b.state >= VehicleBody.State.D2:
		_share(c, amount, weapon)
	if c.fuse.hurt(b, was):
		_now.append(b)


## w07 VC-07: from D2 on the driver takes seat_share of each hit on his car (owner Call 3 b).
static func _share(c: ArenaCarCombat, amount: float, weapon: StringName) -> void:
	var r: Fighter = c.arena.rivet
	var k: float = c.rules.num(c.rules.seat, "seat_share", 0.25)
	r.exposed = true
	c.arena.damage(r, amount * k, 0, weapon, &"shot")
	r.exposed = false


static func car(c: ArenaCarCombat, id: int) -> VehicleBody:
	for b: VehicleBody in c.service.cars:
		if b.id == id:
			return b
	return null


func _weapon_of(radius: float) -> Array:
	if _by_radius.is_empty():
		for w: WeaponSpec in WeaponTable.shipped().weapons.values():
			if w.splash_radius_m > 0.0 and not _by_radius.has(w.splash_radius_m):
				_by_radius[w.splash_radius_m] = [w.id, w.splash_damage]
	return _by_radius.get(radius, [])
