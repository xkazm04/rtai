class_name TellStillPlate
extends RefCounted
## Contact sheets and the register pixel comparison.
const BOX_M: float = 6.0
const SHOTS: Array[String] = ["idle", "mid", "strike"]
const PPMS: Array[int] = [32, 64]

var rows: Dictionary[String, Dictionary] = {}
var shots: Dictionary[String, Dictionary] = {}


func write(out: String, pitch: int, sig: String, kinds: Array) -> bool:
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(out)
	for ppm: int in PPMS:
		if not _sheet(ppm, out, kinds):
			return false
	for label: String in shots:
		var by: Dictionary = shots[label]
		var row: Dictionary = rows[label]
		if not by.has_all(SHOTS):
			Log.error("tell_stills", "missing exposure for %s" % label)
			return false
		row["cells"] = {}
		for shot: String in by:
			row["cells"][shot] = by[shot]["cell"]
		row["diff"] = _diffs(by)
	var json: Dictionary = {
		"schema": "gtai.foe-tells/1", "pitch": pitch, "foe_sig": sig, "kinds": rows
	}
	var file: FileAccess = FileAccess.open(out.path_join("tells.json"), FileAccess.WRITE)
	return file != null and file.store_string(JSON.stringify(json, "  ", true) + "\n")


func _sheet(ppm: int, out: String, kinds: Array) -> bool:
	var side: int = int(BOX_M * ppm)
	var sheet: Image = Image.create(side * 3, side * kinds.size(), false, Image.FORMAT_RGBA8)
	sheet.fill(Color.MAGENTA)
	for r: int in kinds.size():
		for c: int in 3:
			var shot: Dictionary = shots[str(kinds[r][0])].get(SHOTS[c], {})
			var img: Image = shot.get(ppm)
			if img != null:
				img.convert(Image.FORMAT_RGBA8)
				sheet.blit_rect(img, Rect2i(0, 0, side, side), Vector2i(c * side, r * side))
	return sheet.save_png(out.path_join("tells_%d.png" % ppm)) == OK


func _diffs(by: Dictionary) -> Dictionary:
	var res: Dictionary = {}
	for ppm: int in PPMS:
		var idle: Image = _img(by, "idle", ppm)
		for other: String in ["mid", "strike"]:
			var img: Image = _img(by, other, ppm)
			res["%s_%d_%s" % ["idle", ppm, other]] = _measure(idle, img)
	return res


func _ink(img: Image) -> Rect2i:
	var box: Rect2i = Rect2i()
	var first: bool = true
	for y: int in img.get_height():
		for x: int in img.get_width():
			if _far(img.get_pixel(x, y), CastPlate.PAPER):
				box = Rect2i(x, y, 1, 1) if first else box.expand(Vector2i(x, y))
				first = false
	return box


func _far(a: Color, b: Color) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) > 0.12


func _measure(a: Image, b: Image) -> Dictionary:
	if a == null or b == null:
		return {"changed_px": 0, "bbox_growth_px": [0, 0], "note": "missing shot"}
	var ba: Rect2i = _ink(a)
	var bb: Rect2i = _ink(b)
	var union: Rect2i = ba.merge(bb)
	var changed: int = 0
	for y: int in range(union.position.y, union.end.y):
		for x: int in range(union.position.x, union.end.x):
			if _far(a.get_pixel(x, y), b.get_pixel(x, y)):
				changed += 1
	return {
		"changed_px": changed,
		"bbox_idle": [ba.size.x, ba.size.y],
		"bbox_other": [bb.size.x, bb.size.y],
		"bbox_growth_px": [bb.size.x - ba.size.x, bb.size.y - ba.size.y],
	}


func _img(by: Dictionary, shot: String, ppm: int) -> Image:
	var one: Dictionary = by.get(shot, {})
	return one.get(ppm)


## One photo per ppm of the foe at the viewport; Rivet and the floor shadow are off.
func snap(
	view: CollectCallView, foe: Fighter, scene: Node, shadow: RigCastShadows, rivet: int
) -> Dictionary:
	var by: Dictionary = {}
	for ppm: int in PPMS:
		view.print_stage.zoom = ppm / SimConst.PX_PER_M
		view.print_stage.place(foe.pos)
		view.print_stage.camera.force_update_scroll()
		shadow.hide()
		_hide_rivet(scene, rivet, true)
		await scene.get_tree().process_frame
		await RenderingServer.frame_post_draw
		var foot: Vector2 = (
			scene.get_viewport().get_canvas_transform() * (foe.pos * SimConst.PX_PER_M)
		)
		var side: int = int(BOX_M * ppm)
		var rect: Rect2i = Rect2i(
			Vector2i(foot) - Vector2i(side / 2, int(side * 0.7)), Vector2i(side, side)
		)
		by[ppm] = scene.get_viewport().get_texture().get_image().get_region(rect)
		by["cell"] = _cell_of(scene, foe)
		_hide_rivet(scene, rivet, false)
		shadow.show()
	return by


## n35: the view re-shows his rig in the frame, so his items leave every render layer.
func _hide_rivet(scene: Node, rivet: int, off: bool) -> void:
	for n: Node in scene.find_children("*", "Node2D", true, false):
		if n is CutRig and (n as CutRig).actor_id == rivet:
			for item: Node in [n] + n.find_children("*", "CanvasItem", true, false):
				(item as CanvasItem).visibility_layer = 0 if off else 1


## The visible card nearest this foe (n35: by name it took a parked dead war machine's card).
func _cell_of(scene: Node, foe: Fighter) -> String:
	var at: Vector2 = foe.pos * SimConst.PX_PER_M
	var near: float = 2.0 * SimConst.PX_PER_M
	var cell: String = "rig"
	for n: Node in scene.find_children("*", "Sprite2D", true, false):
		var s: Sprite2D = n as Sprite2D
		var path: String = s.texture.resource_path if s.texture != null else ""
		var d: float = s.global_position.distance_to(at)
		if s.is_visible_in_tree() and path.contains("/art/view/") and d < near:
			cell = "%s#%d,%d" % [path.get_file(), s.frame_coords.x, s.frame_coords.y]
			near = d
	return cell
