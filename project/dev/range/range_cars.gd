class_name RangeCars
extends RefCounted
## 07's ask (dev only, `--range-cars`): a row of parked cars east of Rivet's start in the range,
## the gauntlet street's kinds (vehicle_combat.json `street_cars`), with car combat forced on
## (ArenaCarCombat.forced, the bench pattern): rounds stop at a hull, cars take typed damage, burn
## and blow, and the overlays show car-hit numbers. No seat (the street's rule); no RNG.

const FLAG: String = "--range-cars"
## Metres from Rivet's start: a column east of him, clear of both dummy rows.
const SPOTS: Array[Vector2] = [Vector2(7.5, -3.2), Vector2(7.5, 0.0), Vector2(7.5, 3.2)]


## Parks the cars in `yard` (call before the first tick).
static func attach(yard: GauntletSession) -> void:
	ArenaCarCombat.forced = true
	var cars: ArenaCars = ArenaCars.new()
	var svc: VehicleService = VehicleService.new()
	svc.world = cars
	cars.service = svc
	yard.world.add_system(svc)
	yard.stage.vehicles = svc
	@warning_ignore("return_value_discarded")
	ArenaCarCombat.attach(yard.world, yard.stage.arena, svc)
	var start: Vector2 = yard.stage.arena.rivet.pos
	var kinds: Array[StringName] = kinds_of(VehicleCombatRules.shipped().street_cars)
	for i: int in SPOTS.size():
		var kind: StringName = kinds[i % kinds.size()]
		@warning_ignore("return_value_discarded")
		svc.spawn_parked(kind, start + SPOTS[i], Vector2.RIGHT, i)
	Log.info("range", "range cars: %d parked (%s)" % [SPOTS.size(), kinds])


## The distinct kinds of the street's rows, in table order (sedan when there are none).
static func kinds_of(street_cars: Dictionary) -> Array[StringName]:
	var out: Array[StringName] = []
	var ids: Array = street_cars.keys()
	ids.sort()
	for seg: Variant in ids:
		var rows: Variant = street_cars[seg]
		if not rows is Array:
			continue
		for row: Variant in rows:
			if row is Dictionary:
				var d: Dictionary = row
				var kind: StringName = StringName(str(d.get("kind", "sedan")))
				if not out.has(kind):
					out.append(kind)
	if out.is_empty():
		out.append(&"sedan")
	return out
