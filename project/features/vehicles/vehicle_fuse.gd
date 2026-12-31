class_name VehicleFuse
extends RefCounted
## Night n39 (sim, only under CarsN39.on()): a service car that a crash would wreck catches fire
## instead and blows on a fuse (vehicle_combat.json blast: fuse_s, the car combat fuse). While
## it burns it still drives and knocks do not shorten the fuse: bail out and let it roll, or ram
## it home. When the fuse runs out it blows: the wreck and its explosion as before, plus the
## blast: service cars within chain_m of the hull take chain_hp and a shove (one pushed
## past its hp lights its own fuse, so a row ripples), sim traffic within reach takes the same
## as a ram, people within blast_m die. Wrecks made outside the service step (Dent's overload,
## Tonnage's crush, weapon fire) keep their own bang: only a wreck of this step's contacts is
## caught. The hp table is untouched: the car ends at the same hp, fuse_s later.

## The speed change (m/s) sim traffic books for a blast: chain_hp through the ram rule.
const SHOVE_MPS: float = 6.0

var blast: VehicleBlast = null
var blast_m: float = 4.5
## Blasts so far (evidence and tests).
var blown: int = 0
## n45 (--one-more-touch-n45): the hit his car survives after an arrest (null: off).
var one_more: VehicleOneMore = VehicleOneMore.fitted()
var _alive: Dictionary[int, bool] = {}


func _init() -> void:
	var r: VehicleCombatRules = VehicleCombatRules.shipped()
	blast = VehicleBlast.from_rules(r)
	blast_m = r.num(r.blast, "blast_m", 4.5)


## Before the cars step: which of them are not wrecks yet.
func begin(cars: Array[VehicleBody]) -> void:
	_alive.clear()
	for b: VehicleBody in cars:
		if b.state != VehicleBody.State.WRECK:
			_alive[b.id] = true


## After the cars stepped and collided: lights, burns down and blows the fuses.
func settle(svc: VehicleService, contacts: VehicleContacts) -> void:
	var due: PackedInt32Array = blast.tick()
	for b: VehicleBody in svc.cars.duplicate():
		var lit: bool = blast.fuses.has(b.id)
		var wrecked: bool = b.state == VehicleBody.State.WRECK and _alive.has(b.id)
		if due.has(b.id):
			_blow(b, svc, contacts)
		elif wrecked and not blast.spent.has(b.id):
			_light(b, svc.rules, lit)
		if blast.fuses.has(b.id):
			b.fire_t = (blast.fuse_ticks - blast.fuses[b.id]) * SimClock.TICK_DT
		elif b.fire_t >= 0.0 and b.state != VehicleBody.State.WRECK:
			b.fire_t = -1.0


## The wreck is put off: the car is held one knock from it, burning (a car already lit keeps
## its fuse: knocks do not shorten it).
func _light(b: VehicleBody, rules: VehicleDamage, lit: bool = false) -> void:
	b.hp_lost = rules.hp - 0.01
	b.state = rules.state_for(b.hp_lost, false)
	if not lit and (one_more == null or not one_more.takes(b)):
		blast.fuses[b.id] = blast.fuse_ticks


func _blow(b: VehicleBody, svc: VehicleService, contacts: VehicleContacts) -> void:
	blast.blow(b, svc.rules)
	b.fire_t = -1.0
	blown += 1
	for c: VehicleBody in blast.chained(svc.cars, b.pos, b.id):
		var away: Vector2 = (c.pos - b.pos).normalized()
		c.vel += away * SHOVE_MPS
		c.kick(0.0 if c.pos.is_equal_approx(b.pos) else 1.0, -away, SHOVE_MPS * 0.25)
		if svc.rules.hurt_hp(c, blast.chain_hp) and not blast.fuses.has(c.id):
			_light(c, svc.rules)
	var dv: float = blast.chain_hp / svc.rules.ram_per_dv + svc.rules.dv_min
	var cars: PackedFloat64Array = svc.world.cars_near(
		b.pos, blast.chain_m + VehicleContacts.HALF_L
	)
	for r: int in range(0, cars.size(), VehicleWorld.CAR_STRIDE):
		var slot: int = int(cars[r])
		var had: float = contacts.traffic_hits.get(slot, 0.0)
		contacts.traffic_hits[slot] = maxf(had, dv)
		contacts.traffic_art[slot] = int(cars[r + 7])
	var people: PackedFloat64Array = svc.world.people_near(b.pos, blast_m)
	for r: int in range(0, people.size(), VehicleWorld.PERSON_STRIDE):
		var at: Vector2 = Vector2(people[r + 1], people[r + 2])
		if people[r + 3] > 0.5 or at.distance_to(b.pos) >= blast_m:
			continue
		var slot: int = int(people[r])
		if svc.world.strike_person(slot, (at - b.pos).normalized() * SHOVE_MPS, true):
			@warning_ignore("return_value_discarded")
			contacts.struck.append_array([slot, 1])


func write_state(out: StreamPeerBuffer) -> void:
	blast.write_state(out)
	if one_more != null:
		one_more.write_state(out)
