class_name StreetSky
extends RefCounted
## n39 gfx round 4 (owner verdict: dusk per place, day the default): the gauntlet street's sky by
## place. sky_places.json `gauntlet_late` names the block index from which dusk falls; when the
## street rolls into it the light layer's grade falls over `fade_s` (GradeFade); half-way down the
## lamp posts and shop windows come on (StreetLampPools re-lays), warehouse blocks stay dark. Behind
## SkyN39.places_on() (`--sky-n39=place`, or `--n39=on` with no sky named); an explicit
## `--sky-n39=day|dusk|rain` keeps its sky the whole run. Render only: it reads the street's block
## index, never writes the sim.

const PLACE: StringName = &"gauntlet_late"

var lights: LightLayer
var pools: StreetLampPools
var fallen: bool = false
var from_block: int = 0
var sky: StringName = SkyN39.DAY
var fade_ticks: int = 0


## The place's row, or {} when places do not choose the sky in this run.
static func row() -> Dictionary:
	if SkyN39.id() != SkyN39.DAY:
		return {}
	return SkyN39.place(PLACE)


## The gauntlet's hook: watches `street` and lets the place's sky fall on `layer`. Null when no
## place sky applies (nothing is connected).
static func follow(
	layer: LightLayer, street: GauntletStreet, lamp_pools: StreetLampPools
) -> StreetSky:
	var r: Dictionary = row()
	if layer == null or street == null or r.is_empty():
		return null
	var s: StreetSky = StreetSky.new()
	s.lights = layer
	s.pools = lamp_pools
	var block: float = r.get("from_block", 0.0)
	var named: String = r.get("sky", "")
	s.from_block = roundi(block)
	s.sky = SkyN39.of(named)
	var fade_s: float = r.get("fade_s", 0.0)
	s.fade_ticks = roundi(fade_s * SimClock.TICK_RATE)
	@warning_ignore("return_value_discarded")
	street.window_changed.connect(func() -> void: s.reach(street.index))
	s.reach(street.index)
	return s


## The street's leading block is now `index`: past the place's first block the sky falls, once.
func reach(index: int) -> void:
	if fallen or index < from_block or sky == SkyN39.DAY:
		return
	fallen = true
	Log.info("sky", "block %d: %s falls over %d ticks" % [index, sky, fade_ticks])
	@warning_ignore("return_value_discarded")
	lights.grade_changed.connect(_lamps_on, CONNECT_ONE_SHOT)
	lights.fade_grade(SkyN39.grade_of(sky), fade_ticks)


## Half-way down the fall: the street's lamps and shop windows come on.
func _lamps_on(_grade: StringName) -> void:
	if pools != null and pools.refresh.is_valid():
		pools.refresh.call()
