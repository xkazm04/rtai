class_name VehicleBlast
extends RefCounted
## Burning cars and their blasts (w07 VC-04), pure over the service's cars: a car pushed to D2 by
## weapon fire catches fire and blows fuse_s later (the tell); a car wrecked outright by weapon fire
## blows at once. step() advances the fuses and returns this tick's blasts in car id order; each
## blown car is wrecked and never blows again, and cars within chain_m of a blast take chain_hp
## (so a row of cars ripples with fuse delays). A car wrecked any other way (a crash, Dent's
## overload, Tonnage's crush) never blasts: those paths own their own bang.

## car id -> ticks left on the fuse.
var fuses: Dictionary[int, int] = {}
## Car ids already blown (or wrecked by another path): never again.
var spent: Dictionary[int, bool] = {}
var fuse_ticks: int = 240
var chain_m: float = 3.5
var chain_hp: float = 60.0


static func from_rules(r: VehicleCombatRules) -> VehicleBlast:
	var b: VehicleBlast = VehicleBlast.new()
	b.fuse_ticks = roundi(r.num(r.blast, "fuse_s", 4.0) * SimClock.TICK_RATE)
	b.chain_m = r.num(r.blast, "chain_m", 3.5)
	b.chain_hp = r.num(r.blast, "chain_hp", 60.0)
	return b


## After weapon damage moved `b` from `was` to its state: light the fuse at D2, blow at the wreck.
## Returns true when b blows this tick (wrecked outright).
func hurt(b: VehicleBody, was: VehicleBody.State) -> bool:
	if spent.has(b.id):
		return false
	if b.state == VehicleBody.State.WRECK:
		return was != VehicleBody.State.WRECK
	if b.state == VehicleBody.State.D2 and not fuses.has(b.id):
		fuses[b.id] = fuse_ticks
	return false


## Ticks one fuse step; returns the ids whose fuse ran out (ascending).
func tick() -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for id: int in fuses.keys():
		fuses[id] -= 1
		if fuses[id] <= 0:
			@warning_ignore("return_value_discarded")
			out.append(id)
	out.sort()
	for id: int in out:
		@warning_ignore("return_value_discarded")
		fuses.erase(id)
	return out


## Marks `b` blown: wrecked (hp_lost to the full), off the fuse list, never again.
func blow(b: VehicleBody, rules: VehicleDamage) -> void:
	spent[b.id] = true
	@warning_ignore("return_value_discarded")
	fuses.erase(b.id)
	b.hp_lost = maxf(b.hp_lost, rules.hp)
	b.state = VehicleBody.State.WRECK


## The cars a blast at `at` chains to (not spent, within chain_m of the hull), in car order.
func chained(cars: Array[VehicleBody], at: Vector2, source_id: int) -> Array[VehicleBody]:
	var out: Array[VehicleBody] = []
	for c: VehicleBody in cars:
		if c.id == source_id or spent.has(c.id) or c.state == VehicleBody.State.WRECK:
			continue
		if maxf(c.pos.distance_to(at) - VehicleCover.HALF.y, 0.0) <= chain_m:
			out.append(c)
	return out


## Linear falloff of a blast of radius `r` at distance `d` (0 outside).
static func falloff(d: float, r: float) -> float:
	return clampf(1.0 - d / r, 0.0, 1.0) if r > 0.0 else 0.0


func write_state(out: StreamPeerBuffer) -> void:
	var ids: Array = fuses.keys()
	ids.sort()
	out.put_32(ids.size())
	for id: int in ids:
		out.put_32(id)
		out.put_32(fuses[id])
	out.put_32(spent.size())
