class_name VehicleWorld
extends RefCounted
## What the vehicles feature needs from the world around it (LAY-05: vehicles never names the
## city). The composition root hands VehicleService a subclass over the bubble sim
## (boot/city_vehicle_world.gd); tests hand it this base, an empty world with no solids.
## Records are flat floats so a sim snapshot maps onto them without objects.

## cars_near() record: slot, police (0/1), x, y, heading x, heading y, speed, art id.
const CAR_STRIDE: int = 8
## people_near() record: slot, x, y, dead (0/1).
const PERSON_STRIDE: int = 4
## w07 VC-16 breakables_near() record: an id triple (chunk x, chunk y, command), x, y, reach (m).
const BREAK_STRIDE: int = 6
## Night n39 rounds_near() record: the round's id (a slot: reused once it is spent), x, y.
const ROUND_STRIDE: int = 3

## n45 (--free-spot-n45): who sits in a stopped cruiser and how he gets out. Base: nobody.
var crew: VehicleCrewExit = VehicleCrewExit.new()
## n45: the ground points (m) of the people a fight has taken out of the crowd, so no car is
## drawn over one who stands in front of it. () -> PackedVector2Array; unset = there is no fight.
var fighters: Callable = Callable()
## n45: the service's cars somebody left standing on the street (VehicleStanding), every tick.
var standing: Array[VehicleBody] = []


## Called once per tick before any query (a subclass drops its cached snapshot here).
func refresh() -> void:
	pass


func cars_near(_at: Vector2, _radius: float) -> PackedFloat64Array:
	return PackedFloat64Array()


func people_near(_at: Vector2, _radius: float) -> PackedFloat64Array:
	return PackedFloat64Array()


## A solid 1 m cell (building, prop, unloaded) at (x, y).
func solid(_x: float, _y: float) -> bool:
	return false


## w07 VC-16 (--props-break): standing breakable props near `at` (BREAK_STRIDE records). Base:
## none, the before.
func breakables_near(_at: Vector2, _radius: float) -> PackedFloat64Array:
	return PackedFloat64Array()


## Knocks the prop of breakables_near() record `rec` (at offset `o`) flat: true when it stood.
func knock_prop(_rec: PackedFloat64Array, _o: int) -> bool:
	return false


## A blast at `at` knocks every breakable within `radius`; the count knocked.
func knock_near(at: Vector2, radius: float) -> int:
	var recs: PackedFloat64Array = breakables_near(at, radius)
	var n: int = 0
	for o: int in range(0, recs.size(), BREAK_STRIDE):
		n += 1 if knock_prop(recs, o) else 0
	return n


## The 1 m cell code under (x, y) (SimConst C_*): what a kerb bump reads. Base: open lane.
func surface(_x: float, _y: float) -> int:
	return SimConst.C_LANE


## Removes a sim car (hijacked, or wrecked and handed over as a body).
func take_car(_slot: int) -> void:
	pass


## The thrown-out driver: a person appears at `at`, facing `away`.
func eject_driver(_at: Vector2, _away: Vector2, _art: int) -> void:
	pass


## n40: Rivet, just out of a car that blew, is knocked down at `at` and slides along `away` (unit)
## as a car hit at `mps` would throw him.
func fling_driver(_at: Vector2, _away: Vector2, _mps: float) -> void:
	pass


## A car hit a person at `vel`: true when it killed them (else a knockdown shove).
func strike_person(_slot: int, _vel: Vector2, _kill: bool) -> bool:
	return _kill


## Sim input: the service cars' hull circles (x, y pairs) traffic brakes for, set every tick.
func set_obstacles(_xy: PackedFloat64Array) -> void:
	pass


## Render-only state of a sim car (VehicleBody.State) for the view's atlas pick (custom.y).
func set_car_state(_slot: int, _state: int) -> void:
	pass


## The bubble centre and pursuit target follow `at` while in_car; on foot the world steers.
func set_focus(_at: Vector2, _in_car: bool) -> void:
	pass


## Night n39: true for the free-roam city (the crash fuse and the police cruisers act only
## there; a quest stage, an arena and a bare test world keep the before).
func open_city() -> bool:
	return false


## Night n39: the crew of a stopped police cruiser (heading `head`) gets out round `door`, facing
## `toward` (`squad`: wanted level 3). Returns the officers let out. Base: nobody.
func crew_out(_door: Vector2, _head: Vector2, _toward: Vector2, _squad: bool) -> int:
	return 0


## Night n39: the police rounds in the air within `radius` of `at` (ROUND_STRIDE records). Base:
## none.
func rounds_near(_at: Vector2, _radius: float) -> PackedFloat64Array:
	return PackedFloat64Array()


## Night n39 round 4: keep `share` (0..1) of the street's traffic round `at` (1.0: the world's own
## number again). Base: no traffic, nothing to thin.
func thin_traffic(_share: float, _at: Vector2) -> void:
	pass


## Where the player stands on foot.
func player_pos() -> Vector2:
	return Vector2.ZERO
