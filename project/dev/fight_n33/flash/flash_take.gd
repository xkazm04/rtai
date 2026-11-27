class_name FlashTake
extends MatrixTake
## n33 03i: one hit, cropped on the tick before contact and on +0, +1, +2, +4 after it. `hidden`
## plays the same take with the victim's drawing hidden: the plate its body pixels are told from.

const OFFSETS: Array[int] = [-1, 0, 1, 2, 4]

var hidden: bool = false
var crops: Array[Image] = []
var _prev: Image = null


func start() -> void:
	super.start()
	frames = OFFSETS.slice(1)
	process_priority = 1000  # after the rig hosts set their own visibility this frame


func _process(_delta: float) -> void:
	if not hidden or victim == null:
		return
	var rig: CutRig = _cast.rigs.rig_for(victim.id) if _cast.rigs != null else null
	if rig == null and _cast.robots != null:
		rig = _cast.robots.rig_for(victim.id)
	if rig == null:
		return
	rig.visible = false
	for key: StringName in rig.get_meta_list():
		var v: Variant = rig.get_meta(key)
		if v is CanvasItem:
			var item: CanvasItem = v
			item.visible = false  # a card view standing in for the rig


func capture() -> void:
	if not error.is_empty() or ended:
		return
	var im: Image = _crop_now()
	if im == null:
		return
	if snap < 0:
		if facts.contact < 0:
			_prev = im
		return
	if crops.is_empty():
		crops.append(_prev if _prev != null else im)
	crops.append(im)
	if snap == frames.size() - 1:
		ended = true
	snap = -1


func finish() -> Dictionary:
	return {"contact_tick": facts.contact, "kind": String(kind)}


func _crop_now() -> Image:
	var side: int = ppm * 3
	var screen: Transform2D = _cast.rigs.get_canvas_transform()
	var at: Vector2 = screen * (facts.crop_focus(_anchor) * SimConst.PX_PER_M)
	var foot: Vector2 = MatrixCrop.HIT_FRAMING.get(kind, Vector2(0.5, 0.70))
	var im: Image = get_viewport().get_texture().get_image()
	var rect: Rect2i = Rect2i(Vector2i(at - side * foot), Vector2i(side, side))
	if not Rect2i(Vector2i.ZERO, im.get_size()).encloses(rect):
		error = "crop outside viewport: %s in %s" % [rect, im.get_size()]
		return null
	im.convert(Image.FORMAT_RGB8)
	return im.get_region(rect)
