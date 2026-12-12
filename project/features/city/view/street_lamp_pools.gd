class_name StreetLampPools
extends RefCounted
## n39 gfx (--sky-n39=dusk|rain): lamp pools along a street that has no lamp-post props (the
## gauntlet's rolling blocks). On a grade the table's prop_lights lists, a `street_lamp` light is
## held every SPACING_M along both kerbs, the two sides half a step apart, over the x range the
## host names; re-laid when that range changes. By day it holds nothing. Render only.

const SPACING_M: float = 14.0
## How far inside the kerb line the pool's centre sits (m): the lamp head leans over the road.
const INSET_M: float = 1.2
const KIND: StringName = &"street_lamp"

var lights: LightLayer
var held: PackedInt32Array = PackedInt32Array()


func _init(layer: LightLayer) -> void:
	lights = layer


## The gauntlet's hook: pools along `street`'s retained blocks, re-laid as the street rolls on.
## Null by day (nothing is connected, nothing is held).
static func follow(layer: LightLayer, street: GauntletStreet) -> StreetLampPools:
	if layer == null or SkyN39.id() == SkyN39.DAY:
		return null
	var pools: StreetLampPools = StreetLampPools.new(layer)
	var relay: Callable = func() -> void:
		var first: Rect2 = street.window[0].road_bounds(0.0)
		pools.lay(first.merge(street.window[-1].road_bounds(0.0)), 0)
	@warning_ignore("return_value_discarded")
	street.window_changed.connect(relay)
	relay.call()
	return pools


## The lamp positions (m) for a road `road` (the inside faces of its side walls).
static func spots(road: Rect2) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var first: int = ceili(road.position.x / SPACING_M)
	var last: int = floori(road.end.x / SPACING_M)
	for i: int in range(first, last + 1):
		var x: float = i * SPACING_M
		@warning_ignore("return_value_discarded")
		out.append(Vector2(x, road.position.y + INSET_M))
		if x + SPACING_M * 0.5 <= road.end.x:
			@warning_ignore("return_value_discarded")
			out.append(Vector2(x + SPACING_M * 0.5, road.end.y - INSET_M))
	return out


## Re-lays the pools over `road` at sim tick `tick`; nothing on a grade without lamps.
func lay(road: Rect2, tick: int) -> void:
	for h: int in held:
		lights.remove(h)
	held.clear()
	if not lit(lights.grade):
		return
	for at: Vector2 in spots(road):
		var h: int = lights.add(KIND, at * FxPool.PX_PER_M, 0.0, tick)
		if h >= 0:
			@warning_ignore("return_value_discarded")
			held.append(h)


## True on a grade whose lamps are on (lights.json prop_lights.grades).
static func lit(grade: StringName) -> bool:
	var row: Dictionary = CityGen.read_json(CityPropLights.TABLE).get("prop_lights", {})
	var grades: Array = row.get("grades", [])
	return grades.has(String(grade))
