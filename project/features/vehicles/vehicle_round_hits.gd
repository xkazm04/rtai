class_name VehicleRoundHits
extends RefCounted
## Night n39 round 4 (sim, under CarsN39.on(), free-roam city only): a pinned car with a crew at
## the door is a target. A police round inside the hull of Rivet's car while it is under
## VehiclePursuitCrew.PIN_MPS, with a cruiser that let its crew out standing within CREW_M, hits it
## once, as the cop pistol (weapons.json `pistol` at the fight's hp scale) through the car rules
## (VehicleCombatRules: a sedan takes 8 to 16 of them); the hit marks the hull at the round (a
## spark). Run inside the service step, so a hit that would wreck
## the car lights the crash fuse instead (VehicleFuse): a pinned car with its crew out burns in
## a few seconds, and the player's answers are the street's, get out and fight or drive out, not
## a "busted" card. A moving car, or one stopped with no crew out by it (a jam, a junction), is
## missed as before: the rounds pass, the city keeps them. (Unscoped, the rule wrecked all ten of
## the escape driver's chases at 23 s: a car in a jam is still often, and the foot cops fire.)

const WEAPON: StringName = &"pistol"
## The fight's hp scale (FightAreas.hp_scale): weapons.json damage 100 is one fighter hp unit.
const HP_SCALE: float = 0.01
## Ticks a round's id is remembered once it hit (a round crosses a hull in about 7 ticks; its
## slot is reused only after it is spent).
const SEEN_TICKS: int = 10
## A parked cruiser this near his car means its crew is at his door.
const CREW_M: float = VehiclePursuitCrew.NEAR_M

## Rounds that hit so far (evidence and tests).
var hits: int = 0
var round_hp: float = 1.0
var _seen: Dictionary[int, int] = {}
var _tick: int = 0


func _init() -> void:
	var w: WeaponSpec = WeaponTable.shipped().weapons.get(WEAPON)
	round_hp = w.damage * HP_SCALE if w != null else 1.0


func settle(svc: VehicleService) -> void:
	_tick += 1
	for id: int in _seen.keys():
		if _tick - _seen[id] > SEEN_TICKS:
			@warning_ignore("return_value_discarded")
			_seen.erase(id)
	var b: VehicleBody = svc.driving
	if b == null or b.state == VehicleBody.State.WRECK or b.speed() >= VehiclePursuitCrew.PIN_MPS:
		return
	if not crew_at_door(svc, b):
		return
	if svc.night.pursuit.plan != null and svc.night.pursuit.plan.halt.holding:
		return  # n45: they have him in their sights and wait
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	var recs: PackedFloat64Array = svc.world.rounds_near(b.pos, VehicleContacts.HALF_L + 0.5)
	for r: int in range(0, recs.size(), VehicleWorld.ROUND_STRIDE):
		var id: int = int(recs[r])
		var at: Vector2 = Vector2(recs[r + 1], recs[r + 2])
		var rel: Vector2 = at - b.pos
		if _seen.has(id) or absf(rel.dot(b.head)) > VehicleContacts.HALF_L:
			continue
		if absf(rel.dot(right)) > VehicleContacts.HALF_W:
			continue
		_seen[id] = _tick
		hits += 1
		@warning_ignore("return_value_discarded")
		svc.rules.hurt_by(b, round_hp, WEAPON)
		b.mark_scrape(at)


## True when a cruiser that let its crew out stands within CREW_M of `b`.
static func crew_at_door(svc: VehicleService, b: VehicleBody) -> bool:
	for id: int in svc.night.pursuit.crew.parked.keys():
		var c: VehicleBody = VehiclePursuit.body(svc, id)
		if c != null and c.pos.distance_to(b.pos) <= CREW_M:
			return true
	return false


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(hits)
