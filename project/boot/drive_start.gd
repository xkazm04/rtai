class_name DriveStart
extends RefCounted
## w07 VC-18: a place to drive. Under `--drive-start=<place id | x,y>` the free-roam World starts
## Rivet on foot beside a parked sedan: at a places.json place, on its door (the sidewalk of the
## block's south street) with the sedan in the street's west-bound lane 3 m east of him, nose
## west; at `x,y` metres, the sedan 3 m east. Key 1 / pad Y gets in (VehicleService). A menu mode
## sets `place_override` instead (menu flags never reach LaunchArgs). Absent = the before.

const FLAG: String = "--drive-start"
## From a place's door (OUT_M into the sidewalk) to the west-bound lane's middle: 1.5 m door,
## 6 m walk, 2 m kerb asphalt, 2 m into the 8 m lane tile.
const DOOR_TO_LANE_M: float = 8.5
const CAR_EAST_M: float = 3.0

## A menu mode's pick (the DamageResist.mode pattern); "" reads the flag.
static var place_override: String = ""


static func wanted() -> String:
	return place_override if place_override != "" else LaunchArgs.value(FLAG)


## Rivet's spot for `place` (a places.json id or `x,y` metres), or Vector2.INF when unknown.
static func resolve(gen: CityGen, place: String) -> Vector2:
	var xy: PackedStringArray = place.split(",")
	if xy.size() == 2 and xy[0].is_valid_float() and xy[1].is_valid_float():
		return Vector2(xy[0].to_float(), xy[1].to_float())
	var p: Dictionary = CityPlaces.shipped(gen).place(place)
	return p.get("door", Vector2.INF)


## The sedan's spot and heading for Rivet at `at` ([pos, head]).
static func car_spot(place: String, at: Vector2) -> Array[Vector2]:
	var by_place: bool = place.split(",").size() != 2
	var down: float = DOOR_TO_LANE_M if by_place else 0.0
	return [at + Vector2(CAR_EAST_M, down), Vector2.LEFT]


## The World's hook: Rivet and the sedan at the wanted place, if any.
static func apply(city: CitySystem, svc: VehicleService) -> void:
	@warning_ignore("return_value_discarded")
	place_at(city, svc, wanted())


## Puts Rivet and a parked sedan at `place`; the sedan, or null when `place` is "" or unknown
## (logged).
static func place_at(city: CitySystem, svc: VehicleService, place: String) -> VehicleBody:
	if place == "":
		return null
	var at: Vector2 = resolve(city.gen, place)
	if at == Vector2.INF:
		Log.warn("drive-start", "unknown place %s: the usual start" % place)
		return null
	city.focus = at
	city.target = at
	if city.body != null:
		city.body.pos = at
	var spot: Array[Vector2] = car_spot(place, at)
	if LaunchArgs.on("--free-spot-n45"):  # not on planters, kerb cars or the street's traffic
		city.residency.update(at)
		spot[0] = CitySpawnSpots.new(city.sim).free_near(spot[0], spot[1], at)
	Log.info("drive-start", "%s: Rivet at %s, sedan at %s" % [place, at, spot[0]])
	return svc.spawn_parked(&"sedan", spot[0], spot[1])
