class_name GauntletPrintworks
extends Node2D
## One backlit platen press on the north face of the loading bay. A retained quad
## under the prop layer, driven by the stage tick. No screen read or floor redraw.

const LAMP: StringName = &"delivery_lamp"
const FLAG: String = "--printworks-n41"
const PRESS: Shader = preload("res://features/gauntlet/gauntlet_printworks.gdshader")
const CYCLE: int = 120
const WIDTH_M: float = 19.0
const HEIGHT_M: float = 4.5
const SPILL_M: float = 3.5

var _bay: int = 0
var _stage: ArenaStage
var _lights: LightLayer
var _paint: ShaderMaterial = ShaderMaterial.new()


static func attach(
	host: Node2D, block: GauntletSegment, stage: ArenaStage, lights: LightLayer = null
) -> void:
	if stage == null or block.id != &"loading_bay" or not LaunchArgs.on(FLAG):
		return
	var shop: GauntletPrintworks = GauntletPrintworks.new()
	shop._stage = stage
	shop._lights = lights
	shop.position = GauntletFrontage.px(Rect2(origin(block), Vector2.ZERO)).position
	shop._paint.shader = PRESS
	shop._bay = address(block)
	shop._paint.set_shader_parameter(&"reverse", posmod(shop._bay, 2) != 0)
	shop.material = shop._paint
	host.add_child(shop)


static func address(block: GauntletSegment) -> int:
	return floori(block.start_x / block.length_m)


## A hooded work lamp aimed into the delivery rollers. Keep the beam in
## the window so press motion never lights a fighter. Leave the gutter to
## the glass reflection on the same quad.
static func work_lamp(block: GauntletSegment, feed: bool) -> Array:
	var reverse: bool = posmod(address(block), 2) != 0
	var x: float = 15.60 if feed else 4.65
	var angle: float = (0.08 if feed else -0.16) * (1.0 if reverse else -1.0)
	var at: Vector2 = origin(block) + Vector2(WIDTH_M - x if reverse else x, 0.64)
	return [LAMP, at, PI * 0.5 + angle]


static func install(lights: LightLayer) -> void:
	if lights.kinds.has(LAMP) or not lights.kinds.has(&"shop_spill"):
		return
	var row: Dictionary = lights.kinds[&"shop_spill"].duplicate()
	row["cone_deg"] = 48.0
	row["intensity"] = 0.41
	row["radius_m"] = 4.65
	lights.kinds[LAMP] = row


static func origin(block: GauntletSegment) -> Vector2:
	var walk: float = block.dressing["sidewalk_m"]
	return Vector2(
		block.start_x + (block.length_m - WIDTH_M) * 0.5,
		block.road_bounds(0.0).position.y - walk - HEIGHT_M
	)


## Neighbours take turns on the misfeed. A small phase difference from one
## pair to the next still leaves >= 170 ticks between sheets (166 to slip away).
static func sheet_age(tick: int, bay: int) -> float:
	var offset: int = (CYCLE + (CYCLE >> 1)) * posmod(bay, 2) + 2 * posmod(bay, 6)
	var age: int = tick + offset - roundi(CYCLE * 0.53)
	return posmod(age, CYCLE * 3) / float(CYCLE)


## Each shaft speeds and slows through a run of three impressions. Rejoin
## at the loaded stroke so the sheet always leaves the last roller on time.
static func phase(tick: int, reduced: bool, bay: int = 0) -> float:
	if reduced:
		return 0.0
	var age: float = sheet_age(tick, bay)
	var stroke: float = age + roundi(CYCLE * 0.53) / float(CYCLE)
	stroke += 0.035 * posmod(bay, 3) * sin(age * TAU / 3.0)
	return fposmod(stroke, 1.0)


func _ready() -> void:
	_sync()


func _process(_delta: float) -> void:
	_sync()


func _sync() -> void:
	var now: int = _stage.tick
	var calm: bool = MotionPolicy.reduced()
	_paint.set_shader_parameter(&"cycle", phase(now, calm, _bay))
	_paint.set_shader_parameter(&"snag", 3.0 if calm else sheet_age(now, _bay))
	# --sky-n39=place keeps the startup sky id as the street grows dark.
	# Follow the grade which actually controls the work lamps.
	var dark: bool = _lights.grade != &"day" if _lights != null else SkyN39.id() != SkyN39.DAY
	_paint.set_shader_parameter(&"night", 1.0 if dark else 0.0)
	_paint.set_shader_parameter(&"wet", StreetWear.rain_now())


func _draw() -> void:
	draw_rect(GauntletFrontage.px(Rect2(0, 0, WIDTH_M, HEIGHT_M + SPILL_M)), Color.WHITE)
