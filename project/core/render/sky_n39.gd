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

## A test or a dev scene pins the sky here; empty = read the launch flag.
static var forced: StringName = &""
## The launch flag's answer, read once (the wear layer asks every frame).
static var _read: StringName = &""


static func id() -> StringName:
	if forced != &"":
		return forced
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


## The grade row (lights.json `grades`) of sky `sky`.
static func grade_of(sky: StringName) -> StringName:
	return DAY if sky == DAY else DUSK


static func wet_of(sky: StringName) -> float:
	return RAIN_WET if sky == RAIN else 0.0


static func raining() -> bool:
	return id() == RAIN
