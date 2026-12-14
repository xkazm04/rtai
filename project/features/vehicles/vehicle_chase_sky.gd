class_name VehicleChaseSky
extends Node
## Night n40 (render only, under CarsN40.on() with the places' skies on: `--n40=on`, or
## `--sky-n39=place`): a police chase brings its own sky. The gfx lane's place `city_chase`
## (sky_places.json: dusk) was entered only by the car reel; here the free-roam city enters it the
## moment a chase starts (wanted VehiclePursuit.FROM_LEVEL or more while Rivet drives). The grade
## falls over FALL_S, the cruisers' and his headlights, the lamps and the shop windows come on
## half-way down (every light reads the layer's grade), and once the heat has been gone CLEAR_S
## the sky rises back over RISE_S. The row's own fade (0: dusk from the first frame of a take)
## is for a chase that starts with the world; one that starts in play gets FALL_S.

const PLACE: StringName = &"city_chase"
const FALL_S: float = 2.5
const RISE_S: float = 6.0
const CLEAR_S: float = 3.0

var service: VehicleService = null
var lights: LightLayer = null
## True while the place's sky holds (entered here, not yet left).
var entered: bool = false
## The pursuit's tick the heat was last seen (the calm is counted in sim ticks).
var _heat_tick: int = 0


## Made under `parent` for `svc`, grading `layer` (nothing when the cars' n40 or the places are
## off).
static func attach(parent: Node, svc: VehicleService, layer: LightLayer) -> void:
	var s: VehicleChaseSky = make(svc, layer)
	if s != null:
		parent.add_child(s)


## The node for `svc` over `layer`, or null when the cars' n40 or the places are off.
static func make(svc: VehicleService, layer: LightLayer) -> VehicleChaseSky:
	if not CarsN40.on() or svc == null or layer == null or SkyN39.place(PLACE).is_empty():
		return null
	var s: VehicleChaseSky = VehicleChaseSky.new()
	s.service = svc
	s.lights = layer
	return s


func _process(_delta: float) -> void:
	step(chasing(service))


## The world goes (a restart, the menu): the next one starts under the launch flag's sky, never
## under a chase's dusk left in SkyN39's static place.
func _exit_tree() -> void:
	if entered:
		entered = false
		SkyN39.leave()


## True while a chase is on: wanted at the pursuit's level and Rivet at a wheel.
static func chasing(svc: VehicleService) -> bool:
	if svc == null or svc.night == null:
		return false
	return svc.night.pursuit.level >= VehiclePursuit.FROM_LEVEL and svc.driving != null


## One drawn frame. `chase`: a chase is on now. The heat must be gone (level 0) CLEAR_S before
## the sky rises; getting out of the car with the level still up keeps the dusk.
func step(chase: bool) -> void:
	if chase and not entered:
		_fall()
		return
	if not entered:
		return
	var pu: VehiclePursuit = service.night.pursuit if service.night != null else null
	if pu == null:
		_rise()
		return
	if pu.level > 0:
		_heat_tick = pu.tick
	elif pu.tick - _heat_tick >= roundi(CLEAR_S * SimClock.TICK_RATE):
		_rise()


func _fall() -> void:
	entered = true
	_heat_tick = service.night.pursuit.tick
	var was: StringName = SkyN39.id()
	var sky: StringName = SkyN39.enter(PLACE)
	if sky == was:
		return  # already under that sky (a take that entered it before the world)
	Log.info("sky", "chase: %s falls over %.1f s" % [sky, FALL_S])
	lights.fade_grade(SkyN39.grade_of(sky), roundi(FALL_S * SimClock.TICK_RATE))


func _rise() -> void:
	entered = false
	SkyN39.leave()
	var sky: StringName = SkyN39.id()
	if lights.grade == SkyN39.grade_of(sky):
		return
	Log.info("sky", "chase over: %s rises over %.1f s" % [sky, RISE_S])
	lights.fade_grade(SkyN39.grade_of(sky), roundi(RISE_S * SimClock.TICK_RATE))
