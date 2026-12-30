class_name VehicleParked
extends RefCounted
## n8 vehicles: the city's kerb-parked cars (city_textures class "vehicle" props) as rotation-set
## cards under a tilt. The city view hands each loaded chunk's parked cars in with park() and drops
## them with unpark(); VehicleView draws every registered car near the camera as a VehicleCards
## card, and the city view skips the flat prop for any texture id row() maps (row() < 0 = keep the
## flat prop: the bus, which has no card yet). Nothing registers in `top` (no card atlas): unused.

## city_textures id -> VehicleCards art row (the sim car art ids): 44-46 sedans, 47 taxi, 48 van,
## 49 pickup, 50 the wreck (a sedan worn as a burnt wreck), 52 ambulance, 53 police cruiser.
const ROWS: Dictionary[int, int] = {44: 0, 45: 1, 46: 2, 47: 3, 48: 4, 49: 5, 50: 0, 52: 6, 53: 8}
const WRECK_ID: int = 50
## Room (m) round a chunk's cars, so that rounding never shuts one out.
const EDGE_M: float = 0.1

## chunk key -> its cars, each Vector4(x m, y m, rotation rad, texture id).
static var _chunks: Dictionary[Vector2i, PackedVector4Array] = {}
## True while a VehicleView exists that draws this registry (set in its setup, false on its exit;
## n8 city's REQUEST): the arena city has none, so its kerb cars must stay flat props there.
static var live: bool = false
## n45: chunk key -> its cars worked out once (Kerb): some 600 were asked anew each frame.
static var _kerbs: Dictionary[Vector2i, Kerb] = {}


## One chunk's drawable cars: ground points (m), headings, card rows and wear, and their box.
class Kerb:
	extends RefCounted
	var at: PackedVector2Array = PackedVector2Array()
	var heads: PackedVector2Array = PackedVector2Array()
	var arts: PackedInt32Array = PackedInt32Array()
	var worn: PackedInt32Array = PackedInt32Array()
	var box: Rect2 = Rect2()


## The card row for a city texture id, or -1 (keep the flat prop).
static func row(tex: int) -> int:
	return ROWS.get(tex, -1)


## True when parked cars draw as cards in the shared view (a tilt with a card atlas).
static func carded() -> bool:
	return VehicleCards.atlas() != null


## True when a handed-in car is drawn: a live VehicleView under a view with card art. Ask it when a
## chunk is ordered (not once at city setup: the VehicleView is made after the city view).
static func drawn() -> bool:
	return live and carded()


static func park(chunk: Vector2i, cars: PackedVector4Array) -> void:
	_chunks[chunk] = cars
	_kerbs[chunk] = _kerb_of(cars)


static func _kerb_of(cars: PackedVector4Array) -> Kerb:
	var k: Kerb = Kerb.new()
	for c: Vector4 in cars:
		var art: int = row(int(c.w))
		if art < 0:
			continue
		var p: Vector2 = Vector2(c.x, c.y)
		var wreck: bool = int(c.w) == WRECK_ID
		var seed_of: int = int(c.x * 7.0 + c.y * 13.0)
		k.box = Rect2(p, Vector2.ZERO) if k.at.is_empty() else k.box.expand(p)
		@warning_ignore_start("return_value_discarded")
		k.at.append(p)
		k.heads.append(Vector2.from_angle(c.z))
		k.arts.append(art)
		k.worn.append(VehicleCards.wear(VehicleBody.State.WRECK, seed_of) if wreck else 0)
		@warning_ignore_restore("return_value_discarded")
	k.box = k.box.grow(EDGE_M)
	return k


static func unpark(chunk: Vector2i) -> void:
	@warning_ignore("return_value_discarded")
	_chunks.erase(chunk)
	@warning_ignore("return_value_discarded")
	_kerbs.erase(chunk)


static func clear() -> void:
	_chunks.clear()
	_kerbs.clear()


## Every registered car within `radius` m of `at`, put on `cards` (between begin and finish).
static func put_near(cards: VehicleCards, at: Vector2, radius: float) -> void:
	var r2: float = radius * radius
	var reach: Rect2 = Rect2(at, Vector2.ZERO).grow(radius + EDGE_M)
	if cards.seen.has_area():
		reach = reach.intersection(cards.seen)
	for k: Kerb in _kerbs.values():
		if not k.box.intersects(reach):
			continue
		for i: int in k.at.size():
			var p: Vector2 = k.at[i]
			if reach.has_point(p) and p.distance_squared_to(at) <= r2:
				cards.put(k.arts[i], p, k.heads[i], Color.WHITE, k.worn[i])
