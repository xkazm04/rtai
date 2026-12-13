class_name VehicleContacts
extends RefCounted
## Contacts of one service car per tick: the hull against solid cells (push out, bounce, damage
## from the speed lost), against sim traffic and other service cars (three circles per car, the
## mass-based impulse of VehicleDamage). People in the footprint and in a burning wreck's fire are
## VehicleContactsPeople's. Results land in the public lists for the service to emit.

const HALF_L: float = 2.3
const HALF_W: float = 0.95
const CIRCLE_OFF: float = 1.25
const CIRCLE_R: float = 1.05
const WALL_E: float = 0.2
const WALL_SPIN: float = 0.35  ## n39: the share of a wall bounce that turns the car off it
## A wreck burns BURN_S seconds; its fire sits NOSE_M ahead of the centre and kills within FIRE_R.
const BURN_S: float = 24.0
const NOSE_M: float = 1.5
const FIRE_R: float = 1.2
## w07 VC-16 (--props-break): from KNOCK_MPS a car knocks a breakable prop flat, keeping
## KNOCK_KEEP of its speed and losing KNOCK_HP (the plan: 10-20 % speed, at most 8 hp).
const KNOCK_MPS: float = 6.0
const KNOCK_KEEP: float = 0.85
const KNOCK_HP: float = 4.0

## Sim slots this tick: people struck [slot, killed 0/1] pairs, and traffic speed changes.
var struck: PackedInt32Array = PackedInt32Array()
var traffic_hits: Dictionary[int, float] = {}
## The art id of each slot hit this tick (VehicleTraffic tells a reused slot by it).
var traffic_art: Dictionary[int, int] = {}
var _rules: VehicleDamage
## Where along each car's axis the last _overlap() touched (m ahead of centre): the lever arms.
var _lever_a: float = 0.0
var _lever_b: float = 0.0
var _profiles: Dictionary[StringName, VehicleProfile]


func _init(rules: VehicleDamage, profiles: Dictionary[StringName, VehicleProfile]) -> void:
	_rules = rules
	_profiles = profiles


func begin() -> void:
	struck.clear()
	traffic_hits.clear()
	traffic_art.clear()


## Six hull points against solid cells: push out along the shallowest axis, bounce the normal
## velocity; the body is hurt once per tick by the worst normal speed it hit with.
func hull(b: VehicleBody, world: VehicleWorld) -> void:
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	var worst: float = 0.0
	for p: int in 6:
		var f: float = HALF_L if p < 2 else (-HALF_L if p < 4 else 0.0)
		var s: float = HALF_W if (p % 2) == 0 else -HALF_W
		var q: Vector2 = b.pos + b.head * f + right * s
		if not world.solid(q.x, q.y):
			continue
		var n: Vector2 = _push_axis(q)
		b.pos += n * (_depth(q, n) + 0.01)
		b.mark_scrape(q)
		var vn: float = b.vel.dot(n)
		if vn < 0.0:
			b.vel -= n * vn * (1.0 + WALL_E)
			worst = maxf(worst, -vn)
			if CarsN39.on():  # n39: a corner that clips a wall is turned off it (head-on: no lever)
				b.kick(f, -n, -vn * (1.0 + WALL_E) * WALL_SPIN)
	if worst > 0.0:
		@warning_ignore("return_value_discarded")
		_rules.hurt(b, worst)


## w07 VC-16: breakable props the hull touches at KNOCK_MPS or more fall flat (their cells open
## before hull() runs); each costs KNOCK_KEEP of the speed and KNOCK_HP.
func props(b: VehicleBody, world: VehicleWorld) -> void:
	if b.speed() < KNOCK_MPS:
		return
	var recs: PackedFloat64Array = world.breakables_near(b.pos, HALF_L + 1.0)
	var right: Vector2 = Vector2(-b.head.y, b.head.x)
	for o: int in range(0, recs.size(), VehicleWorld.BREAK_STRIDE):
		var d: Vector2 = Vector2(recs[o + 3], recs[o + 4]) - b.pos
		var reach: float = recs[o + 5]
		if absf(d.dot(b.head)) > HALF_L + reach or absf(d.dot(right)) > HALF_W + reach:
			continue
		if world.knock_prop(recs, o):
			b.vel *= KNOCK_KEEP
			@warning_ignore("return_value_discarded")
			_rules.hurt_hp(b, KNOCK_HP)


## Against every sim car near b: separate, exchange the impulse, record the traffic car's dv.
func traffic(b: VehicleBody, world: VehicleWorld) -> void:
	var recs: PackedFloat64Array = world.cars_near(b.pos, 7.0)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		var slot: int = int(recs[r])
		var at: Vector2 = Vector2(recs[r + 2], recs[r + 3])
		var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
		var n: Vector2 = _overlap(b.pos, b.head, at, head)
		if n == Vector2.ZERO:
			continue
		var kind: StringName = VehicleProfile.archetype_of_variant(
			int(recs[r + 7]), recs[r + 1] > 0.5
		)
		var mass: float = _mass_of(kind)
		var dv: Vector2 = _rules.collide(b, head * recs[r + 6], mass, n, null)
		b.kick(_lever_a, n, dv.x)
		@warning_ignore("return_value_discarded")
		_rules.hurt(b, dv.x, true)
		if dv.y > 0.0:
			var was: float = traffic_hits.get(slot, 0.0)
			traffic_hits[slot] = maxf(was, dv.y)
			traffic_art[slot] = int(recs[r + 7])


## Two service cars (a driven car into a parked one, or into a wreck).
func pair(a: VehicleBody, b: VehicleBody) -> void:
	var n: Vector2 = _overlap(a.pos, a.head, b.pos, b.head)
	if n == Vector2.ZERO:
		return
	b.pos += n * 0.05
	var dv: Vector2 = _rules.collide(a, b.vel, b.profile.mass, n, b)
	a.kick(_lever_a, n, dv.x)
	b.kick(_lever_b, -n, dv.y)
	VehicleTwist.pair(a, b, Vector2(_lever_a, _lever_b), n, dv)  # n39: the PIT (flag inside)
	@warning_ignore("return_value_discarded")
	_rules.hurt(a, dv.x, true)
	@warning_ignore("return_value_discarded")
	_rules.hurt(b, dv.y, true)


## People in the footprint (a kill above kill_at, else a knockdown): VehicleContactsPeople.
func people(b: VehicleBody, world: VehicleWorld) -> void:
	struck.append_array(VehicleContactsPeople.people(b, world, _rules.kill_at))


## People standing in a burning wreck's fire: VehicleContactsPeople.
func burn(b: VehicleBody, world: VehicleWorld) -> void:
	struck.append_array(VehicleContactsPeople.burn(b, world))


## The three hull circles (nose, waist, tail) of up to OBST_MAX / 3 cars as x, y pairs: what
## sim traffic brakes for (CitySimBackend.set_obstacles).
static func hull_points(cars: Array[VehicleBody]) -> PackedFloat64Array:
	var xy: PackedFloat64Array = PackedFloat64Array()
	for b: VehicleBody in cars.slice(0, floori(SimConst.OBST_MAX / 3.0)):
		for i: int in 3:
			var c: Vector2 = b.pos + b.head * CIRCLE_OFF * (1 - i)
			@warning_ignore("return_value_discarded")
			xy.append_array([c.x, c.y])
	return xy


## The contact normal (unit, from a to b) of the deepest overlap of the cars' circle chains
## (nose, waist, tail), else zero.
func _overlap(pa: Vector2, ha: Vector2, pb: Vector2, hb: Vector2) -> Vector2:
	var best: float = 0.0
	var n: Vector2 = Vector2.ZERO
	for i: int in 3:
		var ca: Vector2 = pa + ha * CIRCLE_OFF * (1 - i)
		for j: int in 3:
			var cb: Vector2 = pb + hb * CIRCLE_OFF * (1 - j)
			var d: Vector2 = cb - ca
			var l: float = d.length()
			var depth: float = 2.0 * CIRCLE_R - l
			if depth > best and l > 1e-6:
				best = depth
				n = d / l
				_lever_a = CIRCLE_OFF * (1 - i)
				_lever_b = CIRCLE_OFF * (1 - j)
	return n


func _mass_of(kind: StringName) -> float:
	var p: VehicleProfile = _profiles.get(kind, null)
	return p.mass if p != null else 1450.0


## The outward axis of the shallowest cell face at q.
static func _push_axis(q: Vector2) -> Vector2:
	var fx: float = q.x - floorf(q.x)
	var fy: float = q.y - floorf(q.y)
	var m: float = minf(minf(fx, 1.0 - fx), minf(fy, 1.0 - fy))
	if m == fx:
		return Vector2.LEFT
	if m == 1.0 - fx:
		return Vector2.RIGHT
	if m == fy:
		return Vector2.UP
	return Vector2.DOWN


static func _depth(q: Vector2, n: Vector2) -> float:
	var fx: float = q.x - floorf(q.x)
	var fy: float = q.y - floorf(q.y)
	if n == Vector2.LEFT:
		return fx
	if n == Vector2.RIGHT:
		return 1.0 - fx
	if n == Vector2.UP:
		return fy
	return 1.0 - fy
