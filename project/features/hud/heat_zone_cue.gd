class_name HeatZoneCue
extends Node2D
## 02 CL-16's search zone on screen (06's HUD cue): CityHeat.zone() ({centre, radius_m, level};
## {} when the zone is off) drawn in the world as a dashed ink ring with a vermilion edge that
## thickens with the heat level, so the player sees where the cops are looking. View only; the
## mode that owns a CityHeat mounts it on its world canvas with `zone_of` returning zone().

const DASHES: int = 48
const BASE_W: float = 3.0
const PER_LEVEL_W: float = 1.5

## The city's CityHeat as World registers it (track), for mount_city.
static var _heat: CityHeat = null

var zone_of: Callable = func() -> Dictionary: return {}
var zone: Dictionary = {}


## Remembers `heat` for the city view's mount; returns it (World: add_system(track(...))).
static func track(heat: CityHeat) -> CityHeat:
	_heat = heat
	return heat


## The city sandbox's cue (02 CL-16 under --heat-zone=on), on the city view's actor layer.
static func mount_city(layer: Node) -> void:
	if _heat != null and HeatZone.on():
		@warning_ignore("return_value_discarded")
		mount(layer, _heat.zone)


static func mount(world_canvas: Node, p_zone_of: Callable) -> HeatZoneCue:
	var cue: HeatZoneCue = HeatZoneCue.new()
	cue.name = &"HeatZoneCue"
	cue.zone_of = p_zone_of
	world_canvas.add_child(cue)
	return cue


func _process(_delta: float) -> void:
	var z: Dictionary = zone_of.call()
	if z != zone:
		zone = z
		queue_redraw()


## The ring in world px: centre, radius and line width ({} = nothing to draw).
static func ring(z: Dictionary) -> Dictionary:
	if z.is_empty() or not z.has("centre"):
		return {}
	var c: Variant = z["centre"]
	var centre: Vector2 = c if c is Vector2 else Vector2.ZERO
	if c is Array:
		var a: Array = c
		centre = Vector2(float(str(a[0])), float(str(a[1])))
	var r: float = z.get("radius_m", 0.0)
	var level: float = z.get("level", 0.0)
	return {
		"at": centre * SimConst.PX_PER_M,
		"r": r * SimConst.PX_PER_M,
		"w": BASE_W + PER_LEVEL_W * level,
	}


func _draw() -> void:
	var d: Dictionary = ring(zone)
	if d.is_empty():
		return
	var at: Vector2 = d["at"]
	var r: float = d["r"]
	var w: float = d["w"]
	for i: int in DASHES:
		if i % 2 == 1:
			continue
		var a0: float = TAU * i / DASHES
		var a1: float = TAU * (i + 1) / DASHES
		draw_arc(at, r, a0, a1, 4, Color(UiTheme.DANGER, 0.8), w)
		draw_arc(at, r + w, a0, a1, 4, Color(UiTheme.INK, 0.6), 1.5)
