class_name RainFall
extends RefCounted
## n40 gfx: rain setting in over a place whose sky turns to rain inside a run (sky_places.json
## `gauntlet_rain`): over `ticks` sim ticks the rain layer fades in, the street print's drop rings
## start, and the street soaks to SkyN39's rain wetness (the water lags the rain a little, so the
## puddles spread after the first strokes). LightLayer.start_rain makes one (begin); the rain
## layer's step feeds it the tick. Render only.

## The water follows the rain at this power of the ramp (> 1: the street soaks after it starts).
const SOAK_POW: float = 1.6

var rain: RainLayer = null
var ticks: int = 0
var start: int = -1


func _init(layer: RainLayer, length_ticks: int) -> void:
	rain = layer
	ticks = maxi(length_ticks, 0)


## Rain setting in on `rain` (mounted under `parent` when null) over `length_ticks`; the layer.
static func begin(parent: Node, rain_layer: RainLayer, length_ticks: int) -> RainLayer:
	var r: RainLayer = rain_layer if rain_layer != null else RainLayer.mount_now(parent)
	if r != null:
		r.fall = RainFall.new(r, length_ticks)
	return r


## The share of the ramp at sim tick `tick` (the first tick fed is 0).
func t_at(tick: int) -> float:
	if start < 0:
		start = tick
	if ticks <= 0:
		return 1.0
	return clampf(float(tick - start) / float(ticks), 0.0, 1.0)


## One step at sim tick `tick`; true once the rain is full (the values then stay where they are).
func advance(tick: int) -> bool:
	var t: float = t_at(tick)
	var e: float = smoothstep(0.0, 1.0, t)
	StreetWear.rain_amt = e
	StreetWear.wet = SkyN39.RAIN_WET * pow(e, SOAK_POW)
	if rain != null:
		rain.set_amount(e)
	return t >= 1.0
