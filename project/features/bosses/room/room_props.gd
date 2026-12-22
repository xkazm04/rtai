class_name RoomProps
extends Node2D
## n43 light: what a boss room's lights come from (boss_rooms.json `prop`): a street lamp, an oil
## drum with a fire in it, or a fire on something already standing there. Existing prop cards and
## the wreck fire's own sheet: the cards on the floor's print beside BossDressing, the flames on the
## actors' layer (the print would snap their amber to ink). Flames are redrawn ten times a second,
## the cards only when the view or the phase changes. Render only.

const LAMP: String = "res://features/city/art/view/<art>/prop_lamp_post.png"
const DRUM: String = "res://features/city/art/view/<art>/prop_dock_oil_drums.png"
const FALLBACK: Dictionary = {"p55": "p70", "p70": "p55"}
## A strip's five facings; the lamp leans over the floor (facing 0), the drum shows its front.
const FACINGS: int = 5
## Card widths (m), one facing.
const LAMP_W_M: float = 1.45
const DRUM_W_M: float = 1.7
const FIRE_CELL_PX: float = 256.0
const FIRE_M: float = 2.6
## The flame's base in its cell, and how high it stands on a drum (m of screen height).
const FIRE_FOOT: float = 0.88
const DRUM_H_M: float = 0.85
const FPS: int = 10

var origin_m: Vector2 = Vector2.ZERO
var lamps: Array[RoomLamp] = []
var _frame: int = -1
var _rev: int = -1
var _fires: Node2D = Node2D.new()


static func beside(floor: Node2D, actors: CanvasLayer, origin: Vector2) -> RoomProps:
	var p: RoomProps = RoomProps.new()
	p.origin_m = origin
	p.z_index = RenderLayers.z(&"props")
	floor.get_parent().add_child(p)
	p._fires.z_index = RenderLayers.z(&"actors") - 2 + RigDepthSort.ground_dz()
	actors.add_child(p._fires)
	@warning_ignore("return_value_discarded")
	p._fires.draw.connect(p._draw_fires)
	return p


func _exit_tree() -> void:
	if is_instance_valid(_fires):
		_fires.queue_free()


## The phase's lights as they stand at `tick`; only those switched on draw a fire.
func show_at(now: Array[RoomLamp], tick: int) -> void:
	if _rev != ViewMode.revision or lamps != now:
		_rev = ViewMode.revision
		lamps = now
		queue_redraw()
		_fires.queue_redraw()
	var frame: int = 0 if MotionPolicy.reduced() else tick * FPS / SimClock.TICK_RATE
	if frame != _frame:
		_frame = frame
		if lamps.any(func(l: RoomLamp) -> bool: return l.burns()):
			_fires.queue_redraw()


func _draw() -> void:
	for l: RoomLamp in lamps:
		if l.prop == &"lamp":
			_card(LAMP, _foot(l), LAMP_W_M)
		elif l.prop == &"drum":
			_card(DRUM, _foot(l), DRUM_W_M)


func _draw_fires() -> void:
	for i: int in lamps.size():
		var l: RoomLamp = lamps[i]
		if l.burns() and l.handle >= 0:
			var up: float = DRUM_H_M if l.prop == &"drum" else 0.0
			_fire(_foot(l) - Vector2(0.0, up * SimConst.PX_PER_M / _ground_k()), i)


func _foot(l: RoomLamp) -> Vector2:
	return (origin_m + l.at + l.prop_at) * SimConst.PX_PER_M


static func _ground_k() -> float:
	return maxf(ViewMode.shared().ground_k(), 0.05)


## Facing 0 of the strip at `path` standing on `foot`, its height unsquashed by the ground's scale.
func _card(path: String, foot: Vector2, w_m: float) -> void:
	var tex: Texture2D = PropCards.art_texture(path, ViewMode.shared().art, FALLBACK)
	if tex == null:
		return
	var cell: Vector2 = Vector2(float(tex.get_width()) / FACINGS, tex.get_height())
	var w: float = w_m * SimConst.PX_PER_M
	var h: float = w * cell.y / cell.x / _ground_k()
	draw_texture_rect_region(
		tex, Rect2(foot.x - w * 0.5, foot.y - h, w, h), Rect2(Vector2.ZERO, cell)
	)


func _fire(foot: Vector2, i: int) -> void:
	var sheet: Texture2D = VehicleFire.pitch_sheet()
	if sheet == null:
		return
	var size: Vector2 = Vector2(1.0, 1.0 / _ground_k()) * FIRE_M * SimConst.PX_PER_M
	var src: Vector2 = Vector2((_frame + i * 3) % 4, 0) * FIRE_CELL_PX
	_fires.draw_texture_rect_region(
		sheet,
		Rect2(foot - Vector2(size.x * 0.5, size.y * FIRE_FOOT), size),
		Rect2(src, Vector2.ONE * FIRE_CELL_PX)
	)
