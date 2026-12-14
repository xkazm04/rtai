class_name SkyN39
extends RefCounted
## Night n39 gfx: the sky a run is drawn under (`--sky-n39=day|dusk|rain`, default day). An
## explicit opt-in, NOT part of the `--n39` umbrella: it re-grades the whole page, and the
## owner judges the other lanes by day. Render only.
##  - dusk: the `dusk` grade (lights.json), so lamps, headlights and shots cut paper out of it
##  - rain: dusk, the street half under water (StreetWear.wet) and the rain layer (RainLayer)

const FLAG: String = "--sky-n39"
const DAY: StringName = &"day"
const DUSK: StringName = &"dusk"
const RAIN: StringName = &"rain"
## The share of the street under water in the rain (StreetWear.wet).
const RAIN_WET: float = 0.55

## The table of skies by place (round 4: dusk per place, day the default).
const PLACES: String = "res://data/tables/sky_places.json"
const PLACES_SCHEMA: String = "gtai.sky_places/1"
## The flag value that asks for the places' skies (also the umbrella `--n39=on` with no sky named).
const PLACE: String = "place"
## A place row's `needs` value: the row is n40 gfx work, behind `--look-n40`.
const NEEDS_N40: String = "look_n40"

## A test or a dev scene pins the sky here; empty = read the launch flag.
static var forced: StringName = &""
## A test pins whether places choose the sky: 1 yes, 0 no, -1 = read the launch flags.
static var forced_places: int = -1
## The sky the place entered last asked for (enter()); empty = none.
static var _place: StringName = &""
## The launch flag's answer, read once (the wear layer asks every frame).
static var _read: StringName = &""


static func id() -> StringName:
	if forced != &"":
		return forced
	if _place != &"":
		return _place
	if _read == &"":
		_read = of(LaunchArgs.value(FLAG) if LaunchArgs.has(FLAG) else "")
	return _read


## The sky a flag value names; anything else is day.
static func of(value: String) -> StringName:
	match value:
		"dusk":
			return DUSK
		"rain":
			return RAIN
	return DAY


## The grade row (lights.json `grades`) of sky `sky`. n40 gfx: under `--look-n40` the rain has a
## grade of its own (darker than dusk, so a lamp has a page to cut out of).
static func grade_of(sky: StringName) -> StringName:
	if sky == RAIN and LookN40.on():
		return RAIN
	return DAY if sky == DAY else DUSK


static func wet_of(sky: StringName) -> float:
	return RAIN_WET if sky == RAIN else 0.0


static func raining() -> bool:
	return id() == RAIN


## True when a place's sky may replace day: `--sky-n39=place`, or the umbrella `--n39=on` with
## no `--sky-n39` (an explicit day, dusk or rain wins everywhere).
static func places_on() -> bool:
	if forced_places >= 0:
		return forced_places == 1
	return places_rule(
		LaunchArgs.has(FLAG), LaunchArgs.value(FLAG), LaunchArgs.on(LookN39.UMBRELLA)
	)


static func places_rule(named: bool, value: String, umbrella: bool) -> bool:
	return value == PLACE if named else umbrella


## The row of place `place_id` (sky_places.json), or {} when places are off or it has none. A row
## that `needs` the n40 look (the rain) applies only under it (applies()).
static func place(place_id: StringName) -> Dictionary:
	if not places_on() and not LookN40.on():
		return {}
	var table: DataTable = DataTable.open(PLACES, PLACES_SCHEMA)
	for row: Dictionary in table.array(table.raw, "places"):
		if row.get("id", "") == String(place_id):
			return row if applies(row) else {}
	return {}


## n40 gfx: a row with `needs: look_n40` applies under `--look-n40` (or `--n40=on`) unless the run
## names a sky of its own; any other row under places_on().
static func applies(row: Dictionary) -> bool:
	if row.get("needs", "") != NEEDS_N40:
		return places_on()
	if not LookN40.on():
		return false
	if forced_places >= 0:
		return forced_places == 1
	return not LaunchArgs.has(FLAG) or LaunchArgs.value(FLAG) == PLACE


## Entering a place with a sky of its own from the start (a chase): the sky every layer mounted
## after this reads. Returns the sky. Call it before the world mounts its light layer.
static func enter(place_id: StringName) -> StringName:
	var row: Dictionary = place(place_id)
	var named: String = row.get("sky", "")
	var sky: StringName = of(named)
	_place = sky if sky != DAY else &""
	return id()


## Leaving the place: back to the launch flag's sky.
static func leave() -> void:
	_place = &""
