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
## n40 gfx: the rain place, further east (needs `--look-n40`, on under `--n40=on`).
const RAIN_PLACE: StringName = &"gauntlet_rain"

var lights: LightLayer
var pools: StreetLampPools
var fallen: bool = false
var from_block: int = 0
var sky: StringName = SkyN39.DAY
var fade_ticks: int = 0


## The place's row, or {} when places do not choose the sky in this run.
static func row(place_id: StringName = PLACE) -> Dictionary:
	if SkyN39.id() != SkyN39.DAY:
		return {}
	return SkyN39.place(place_id)


## True when some gauntlet place can change the sky in this run (the lamp pools must listen).
static func any() -> bool:
	return not row().is_empty() or not row(RAIN_PLACE).is_empty()


## The gauntlet's hook: watches `street` and lets each place's sky fall on `layer` (the dusk
## place, then the rain place). The dusk follower, or the rain one, or null when none applies.
static func follow(
	layer: LightLayer, street: GauntletStreet, lamp_pools: StreetLampPools
) -> StreetSky:
	var rain: StreetSky = follow_place(RAIN_PLACE, layer, street, lamp_pools)  # n40 gfx
	var dusk: StreetSky = follow_place(PLACE, layer, street, lamp_pools)
	return dusk if dusk != null else rain


static func follow_place(
	place_id: StringName, layer: LightLayer, street: GauntletStreet, lamp_pools: StreetLampPools
) -> StreetSky:
	var r: Dictionary = row(place_id)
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
	if sky == SkyN39.RAIN:  # n40 gfx: the rain place sets in with its own street
		lights.start_rain(fade_ticks)


## Half-way down the fall: the street's lamps and shop windows come on.
func _lamps_on(_grade: StringName) -> void:
	if pools != null and pools.refresh.is_valid():
		pools.refresh.call()
