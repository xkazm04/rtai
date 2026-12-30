extends Node
## n45 crowd-upright: every person of the far crowd beside the near rig of the same slot, eight
## headings, standing and in each stride: one sheet a pose (left near, right far), and the
## difference in numbers (feet, height, middle, mean colour, share of pixels that differ).
## Usage: node tools/dev/run.mjs crowd_near_far --windowed -- --crowd-upright-n45=on --out=<dir>

const KNOWN_FLAGS: PackedStringArray = ["--out"]
const NEEDS_WINDOW: bool = true
const UP_CELL: Vector2i = Vector2i(150, 150)
const UP_FEET: Vector2 = Vector2(75, 125)
const FLAT_CELL: Vector2i = Vector2i(340, 300)
const ZOOM: float = 2.0
const HEADINGS: int = 8
const POSES: PackedStringArray = ["stand", "walk", "down", "dead"]

var _out: String = ""
var _near: SubViewport = null
var _far: SubViewport = null
var _atlas: CrowdAtlas = CrowdAtlas.new()
var _cell: Vector2i = UP_CELL
var _feet: Vector2 = UP_FEET
var _rows: Array[Dictionary] = []


func _ready() -> void:
	for arg: String in LaunchArgs.unknown():
		if arg.begins_with("--out="):
			_out = arg.substr(6)
	ViewMode.select("tilt70")
	if _out.is_empty() or DirAccess.make_dir_recursive_absolute(_out) != OK:
		get_tree().quit(2)
		return
	var baker: CrowdBaker = CrowdBaker.new()
	add_child(baker)
	var t0: int = Time.get_ticks_msec()
	await baker.bake(_atlas)
	Log.info(
		"bench",
		(
			"crowd bake %d ms, upright %s, thrown %.1f px"
			% [Time.get_ticks_msec() - t0, _atlas.upright, _atlas.carried]
		)
	)
	var sheet: Image = _atlas.texture.get_image()
	var ok: bool = sheet.save_png(_out.path_join("atlas.png")) == OK
	PartMaterials.set_view(ZOOM)
	for pose: String in POSES:
		await _pose(pose)
	var file: FileAccess = FileAccess.open(_out.path_join("near_far.json"), FileAccess.WRITE)
	ok = file != null and file.store_string(JSON.stringify(_rows, " ")) and ok
	get_tree().quit(0 if ok else 1)


func _view() -> SubViewport:
	var vp: SubViewport = SubViewport.new()
	vp.size = Vector2i(HEADINGS, CrowdUpright.PEOPLE) * _cell
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	vp.canvas_transform = Transform2D.IDENTITY.scaled(ViewMode.shared().zoom_of(ZOOM))
	return vp


func _pose(pose: String) -> void:
	var flat: bool = pose == "down" or pose == "dead"
	_cell = FLAT_CELL if flat else UP_CELL
	_feet = Vector2(FLAT_CELL) * 0.5 if flat else UP_FEET
	_near = _view()
	_far = _view()
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_2D
	mm.use_custom_data = true
	mm.mesh = CrowdLayers._quad()
	mm.instance_count = HEADINGS * CrowdUpright.PEOPLE
	var node: MultiMeshInstance2D = MultiMeshInstance2D.new()
	node.multimesh = mm
	node.texture = _atlas.texture
	node.material = _atlas.crowd_material()
	_far.add_child(node)
	for person: int in CrowdUpright.PEOPLE:
		for h: int in HEADINGS:
			_pair(pose, person, h, mm)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	_measure(pose, _near.get_texture().get_image(), _far.get_texture().get_image())
	_near.queue_free()
	_far.queue_free()


func _pair(pose: String, person: int, h: int, mm: MultiMesh) -> void:
	var slot: int = _slot(person, h)
	var way: Vector2 = Vector2.from_angle(h * PI * 0.25)
	var px: Vector2 = Vector2(h * _cell.x, person * _cell.y) + _feet
	var at: Vector2 = px / ViewMode.shared().zoom_of(ZOOM)
	var look: RigVariant = RigVariant.crowd(CrowdUpright.LOOK[person])
	var rig: CutRig = CutRig.new()
	_near.add_child(rig)
	rig.setup(RigPool.plan_of(look.kind), look)
	rig.actor_id = slot
	rig.global_position = at
	rig.reset_state(way.angle())
	var row: int = _drive(pose, rig, at, way)
	var x: Vector2 = way * CrowdAtlas.cell_world_px()
	mm.set_instance_transform_2d(person * HEADINGS + h, Transform2D(x, x.orthogonal() * -1.0, at))
	var column: int = {"stand": 0, "walk": 1 + row * 2, "down": 18, "dead": 22}[pose]
	var cell: int = CrowdUpright.LOOK[person] * CrowdAtlas.cols() + column
	mm.set_instance_custom_data(person * HEADINGS + h, Color(cell, slot + 1, 0, 0))


## The quarter of the stride the rig ends in.
func _drive(pose: String, rig: CutRig, at: Vector2, way: Vector2) -> int:
	var steps: int = {"stand": 3, "walk": 40, "down": 90, "dead": 60}[pose]
	if pose == "walk":
		rig.vel_in = way * CutRig.WALK_SPEED
	for k: int in steps:
		rig.global_position = at + rig.vel_in * (k + 1 - steps) / 60.0
		rig.clips.down = pose == "down"
		if k == 2 and pose == "dead":
			rig.clips.die(false)
			HumanReact.on(rig).play(rig, &"death_bullet", way, ReactTable.shipped())
		rig.drive(1.0 / 60.0)
	var card: Sprite2D = rig.head_card
	return floori(card.frame_coords.y * 4.0 / maxi(card.vframes, 1)) if card != null else 0


func _slot(person: int, h: int) -> int:
	var found: int = -1
	for slot: int in range(h * 40, SimConst.CAP):
		if (
			CrowdUpright.alt_of(slot) == CrowdUpright.ALT[person]
			or person >= CrowdUpright.FIRST_COP
		):
			found = slot
			break
	return found


func _measure(pose: String, near: Image, far: Image) -> void:
	near.convert(Image.FORMAT_RGBA8)
	far.convert(Image.FORMAT_RGBA8)
	var sheet: Image = Image.create_empty(
		near.get_width() * 2, near.get_height(), false, near.get_format()
	)
	sheet.fill(Color(0.55, 0.52, 0.48))
	for person: int in CrowdUpright.PEOPLE:
		for h: int in HEADINGS:
			var box: Rect2i = Rect2i(Vector2i(h, person) * _cell, _cell)
			sheet.blend_rect(near, box, Vector2i(h * 2 * _cell.x, person * _cell.y))
			sheet.blend_rect(far, box, Vector2i((h * 2 + 1) * _cell.x, person * _cell.y))
			_rows.append(_differ(pose, person, h, near.get_region(box), far.get_region(box)))
	if sheet.save_png(_out.path_join(pose + ".png")) != OK:
		Log.error("bench", "cannot write %s" % pose)


func _differ(pose: String, person: int, h: int, a: Image, b: Image) -> Dictionary:
	var ra: Rect2i = a.get_used_rect()
	var rb: Rect2i = b.get_used_rect()
	var both: int = 0
	var either: int = 0
	var tone: float = 0.0
	for y: int in _cell.y:
		for x: int in _cell.x:
			var p: Color = a.get_pixel(x, y)
			var q: Color = b.get_pixel(x, y)
			if p.a > 0.5 or q.a > 0.5:
				either += 1
			if p.a > 0.5 and q.a > 0.5:
				both += 1
				tone += (q.get_luminance() - p.get_luminance())
	return {
		"pose": pose,
		"person": person,
		"heading": h * 45,
		"near": [ra.position.x, ra.position.y, ra.size.x, ra.size.y],
		"far": [rb.position.x, rb.position.y, rb.size.x, rb.size.y],
		"overlap": both / maxf(either, 1.0),
		"tone": tone / maxf(both, 1.0)
	}
