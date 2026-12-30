extends Node2D
## n45 cruiser-loose (dev, windowed): the tail lamps on every drawing that has them, close up. A
## page is one car in eight headings, braking or reversing; it stands PAGE_FRAMES drawn frames with
## the lamps where they were, then as long where they are now, in the order of PAGES.
## Usage: node tools/film/take.mjs project/dev/chase_clean/tail_lamps_sheet.tscn --out=<mp4>
##   --frames=120 --keep-frames

const PAGE_FRAMES: int = 10
## The car's art id, and 1 when it reverses.
const PAGES: Array[Vector2i] = [
	Vector2i(8, 0), Vector2i(8, 1), Vector2i(0, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0)
]
const TILE_M: float = 6.8  ## a tile's width on the road
const ROAD: Color = Color(0.21, 0.2, 0.22)
## The place before: the hull's tail in the ground's measures, braking and reversing (m).
const OLD_AT: Array[Vector2] = [Vector2(-2.22, 0.62), Vector2(-2.22, 0.5)]
const OLD_SIZE: Array[Vector2] = [Vector2(0.16, 0.42), Vector2(0.2, 0.36)]

var _cards: VehicleCards = VehicleCards.new()
var _over: Node2D = Node2D.new()
var _frame: int = 0
var _tile: Vector2 = Vector2.ONE


func _ready() -> void:
	RenderingServer.set_default_clear_color(ROAD)
	_tile = get_viewport_rect().size / Vector2(4, 2)
	var zoom: float = _tile.x / (TILE_M * SimConst.PX_PER_M)
	scale = Vector2(zoom, zoom * ViewMode.shared().ground_k())
	add_child(_cards)
	add_child(_over)
	@warning_ignore("return_value_discarded")
	_over.draw.connect(_lamps)


func _process(_delta: float) -> void:
	_frame += 1
	_cards.begin(VehicleCards.atlas())
	for i: int in 8:
		_cards.put(_page().x, _at(i), _head(i), Color.WHITE)
	_cards.finish()
	_over.queue_redraw()


func _page() -> Vector2i:
	return PAGES[floori(_frame / float(PAGE_FRAMES * 2)) % PAGES.size()]


func _head(i: int) -> Vector2:
	return Vector2.from_angle(TAU * i / 8.0)


func _at(i: int) -> Vector2:
	var px: Vector2 = Vector2(i % 4 + 0.5, floori(i / 4.0) + 0.5) * _tile
	return px / scale / SimConst.PX_PER_M


func _lamps() -> void:
	var back: int = _page().y
	var ink: PackedColorArray = [VehicleMotion.LAMP, VehicleMotion.LAMP_GLOW]
	var glow_m: Vector2 = VehicleMotion.GLOW_R_M
	if back == 1:
		ink = [VehicleMotion.BACK_LAMP, VehicleMotion.BACK_GLOW]
		glow_m = VehicleMotion.BACK_GLOW_R_M
	for i: int in 8:
		if floori(_frame / float(PAGE_FRAMES)) % 2 == 0:
			_old([_at(i), _head(i)], back, ink, glow_m)
		else:
			VehicleTails.draw(_over, _page().x, [_at(i), _head(i)], ink, glow_m)


func _old(at: PackedVector2Array, back: int, ink: PackedColorArray, glow_m: Vector2) -> void:
	var head: Vector2 = at[1]
	var ppm: float = SimConst.PX_PER_M
	_over.draw_set_transform_matrix(Transform2D(head, Vector2(-head.y, head.x), at[0] * ppm))
	for side: float in [-1.0, 1.0]:
		var c: Vector2 = Vector2(OLD_AT[back].x, OLD_AT[back].y * side) * ppm
		var half: Vector2 = OLD_SIZE[back] * ppm * 0.5
		_over.draw_circle(c - Vector2(0.26, 0.0) * ppm, glow_m.y * ppm, ink[1])
		_over.draw_circle(c - Vector2(0.13, 0.0) * ppm, glow_m.x * ppm, ink[1])
		_over.draw_rect(Rect2(c - half, half * 2.0), ink[0])
	_over.draw_set_transform_matrix(Transform2D.IDENTITY)
