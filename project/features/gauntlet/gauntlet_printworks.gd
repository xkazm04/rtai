class_name GauntletPrintworks
extends Node2D
## One backlit platen press on the north face of the loading bay. A retained quad
## under the prop layer, driven by the stage tick. No screen read or floor redraw.

const FLAG: String = "--printworks-n41"
const PRESS: Shader = preload("res://features/gauntlet/gauntlet_printworks.gdshader")
const CYCLE: int = 120
const WIDTH_M: float = 19.0
const HEIGHT_M: float = 4.5
const SPILL_M: float = 3.5

var _period: int = CYCLE
var _offset: int = 0
var _stage: ArenaStage
var _paint: ShaderMaterial = ShaderMaterial.new()


static func attach(host: Node2D, block: GauntletSegment, stage: ArenaStage) -> void:
	if stage == null or block.id != &"loading_bay" or not LaunchArgs.on(FLAG):
		return
	var shop: GauntletPrintworks = GauntletPrintworks.new()
	shop._stage = stage
	shop.position = GauntletFrontage.px(Rect2(origin(block), Vector2.ZERO)).position
	shop._paint.shader = PRESS
	# A rebuild at the same address keeps its shaft phase and handedness.
	# Neighbours differ in cadence even after their first strokes meet.
	var bay: int = floori(block.start_x / block.length_m)
	shop._period = CYCLE + 10 * posmod(bay, 3)
	shop._offset = roundi(block.start_x) * 11
	shop._paint.set_shader_parameter(&"reverse", posmod(bay, 2) != 0)
	shop.material = shop._paint
	host.add_child(shop)


static func origin(block: GauntletSegment) -> Vector2:
	var walk: float = block.dressing["sidewalk_m"]
	return Vector2(
		block.start_x + (block.length_m - WIDTH_M) * 0.5,
		block.road_bounds(0.0).position.y - walk - HEIGHT_M
	)


static func phase(tick: int, reduced: bool, period: int = CYCLE) -> float:
	return 0.0 if reduced else posmod(tick, period) / float(period)


func _ready() -> void:
	_sync()


func _process(_delta: float) -> void:
	_sync()


func _sync() -> void:
	var now: int = _stage.tick + _offset
	var calm: bool = MotionPolicy.reduced()
	_paint.set_shader_parameter(&"cycle", phase(now, calm, _period))
	# A snag every third impression. Sample from the clock, even on a skipped frame.
	var age: int = now - roundi(_period * 0.53)
	var feed: float = posmod(age, _period * 3) / float(_period)
	_paint.set_shader_parameter(&"snag", 3.0 if calm else feed)
	_paint.set_shader_parameter(&"night", 0.0 if SkyN39.id() == SkyN39.DAY else 1.0)
	_paint.set_shader_parameter(&"wet", StreetWear.rain_now())


func _draw() -> void:
	draw_rect(GauntletFrontage.px(Rect2(0, 0, WIDTH_M, HEIGHT_M + SPILL_M)), Color.WHITE)
