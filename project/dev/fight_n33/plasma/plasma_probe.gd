extends "res://dev/melee_n31/blade_pixels.gd"
## One real primary press per octant. Mirror the live fan's draw state into a transparent
## viewport at its actual screen transform, centred on the moving ground pivot each tick.
## The colour frames retain the blade, actor and arena from the main viewport.

const END_TICK: int = 48
const SIDE: int = 512

var _isolated: SubViewport = SubViewport.new()
var _mirror: MeleeSmearView = MeleeSmearView.new()
var _ticks: Array[Dictionary] = []
var _pivot: Vector2
var _row: Dictionary


func _ready() -> void:
	super()
	weapon = RivetSwipe.PLASMA
	_facings.assign([0.0, 45.0, 90.0, 135.0, 180.0, 225.0, 270.0, 315.0])
	_isolated.size = Vector2i(SIDE, SIDE)
	_isolated.world_2d = World2D.new()
	_isolated.transparent_bg = true
	_isolated.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(_isolated)
	_isolated.add_child(_mirror)


func _process(_delta: float) -> void:
	if session.tick() < WARM:
		if session.tick() == 2:
			_arm()
		if session.tick() == 3:
			OpeningFilmPad.scroll(session.live)
		session.step()
		return
	if _held == null:
		_first()
	if _k == -WAIT - 1:
		_setup()
	_k += 1
	OpeningFilmPad.sticks(Vector2.ZERO, Vector2.from_angle(deg_to_rad(_facings[_fi])))
	OpeningFilmPad.button(&"fire", 1.0 if _k == 0 else 0.0)
	session.step()


func _late() -> void:
	if _k < 0:
		return
	var rig: CutRig = _held.rigs.rig_for(_held.rivet_id)
	_pivot = rig.get_global_transform_with_canvas().origin
	var s: MeleeSmearView = _held._smear
	_mirror.visible = s != null and s.is_visible_in_tree()
	_row = {"tick": _k, "octant": _fi, "blade_px": 0.0}
	if s == null:
		return
	var xform: Transform2D = s.get_global_transform_with_canvas()
	xform.origin += Vector2.ONE * SIDE * 0.5 - _pivot
	_mirror.transform = xform
	_mirror.tint = s.tint
	_mirror._grip = s._grip
	_mirror._len = s._len
	_mirror._after = s._after
	_mirror._angles = s._angles.duplicate()
	_mirror.queue_redraw()
	var blade: Sprite2D = _held._sprite
	if blade != null:
		var tx: Transform2D = blade.get_global_transform_with_canvas()
		_row["blade_px"] = tx.x.length() * blade.get_rect().end.x
	var grip: Vector2 = _mirror.transform * s._grip
	_row["grip_px"] = [grip.x, grip.y]
	_row["face_deg"] = rad_to_deg(rig.face_to)
	_row["basis"] = [xform.x.x, xform.x.y, xform.y.x, xform.y.y]


func _capture() -> void:
	if _held == null or _k < 0 or _fi >= _facings.size():
		return
	var stem: String = out_dir.path_join("f%d_t%02d" % [_fi, _k])
	if _isolated.get_texture().get_image().save_png(stem + "_fan.png") != OK:
		_fail("cannot write " + stem)
		return
	if _fi in [0, 2, 5] and _k <= 30:
		var im: Image = get_viewport().get_texture().get_image()
		var crop: Rect2i = Rect2i(Vector2i(_pivot) - Vector2i(226, 242), Vector2i(452, 452))
		if im.get_region(crop).save_png(stem + ".png") != OK:
			_fail("cannot write colour frame " + stem)
			return
	_ticks.append(_row)
	if _k < END_TICK:
		return
	_fi += 1
	_k = -WAIT - 1
	if _fi == _facings.size():
		set_process(false)
		_write("ticks.json", JSON.stringify(_ticks).to_utf8_buffer())
		get_tree().quit()
