class_name CrowdSwap
extends Node
## Who changes from one way of being drawn to another, and what that looks like (n45 crowd-upright;
## dev/bench/city_frames --swaps=<dir>). Each tick every person in the picture is a rig, a body a
## rig left lying (rest), an atlas figure, or one of the dead the view keeps (kept_*). At each
## change of the dead, the knocked down and the umbrella holders the picture of the tick before and
## of the tick itself are cut out round the same spot and laid side by side. Also how the open
## umbrellas sit over the feet, and which overlapping people are drawn the wrong way round.

const PAIRS_A_KIND: int = 14
const CUT: Vector2i = Vector2i(260, 220)

var dir: String = ""
## "tick:slot": cut this one out then too, changed or not (to lay beside another arm's change).
var asked: PackedStringArray = []
var world: World = null
var _view: CityView = null
var _rigs: CharacterRigs = null
var _umbrellas: StreetUmbrellas = null
var _tick: int = -1
var _shot: int = -1
var _how: Dictionary[int, String] = {}
var _mode: Dictionary[int, int] = {}
var _at: Dictionary[int, Vector2] = {}
var _was_at: Dictionary[int, Vector2] = {}
var _kept: Dictionary[CrowdRemains.Body, bool] = {}
var _due: Array[Dictionary] = []
var _before: Image = null
var _saved: Dictionary[String, int] = {}
var _count: Dictionary[String, int] = {}
var _held: Dictionary[String, PackedFloat32Array] = {}
var _pairs: CrowdPairs = CrowdPairs.new()
var _log: Array[Dictionary] = []


func _ready() -> void:
	process_priority = 1000
	@warning_ignore("return_value_discarded")
	DirAccess.make_dir_recursive_absolute(dir)
	for node: Node in world.find_children("*", "Node", true, false):
		_view = node as CityView if node is CityView else _view
		_rigs = node as CharacterRigs if node is CharacterRigs else _rigs
		_umbrellas = node as StreetUmbrellas if node is StreetUmbrellas else _umbrellas
	if DisplayServer.get_name() != "headless":
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_post_draw.connect(_shoot)


func _process(_delta: float) -> void:
	var now: int = world.context().clock.tick()
	if now == _tick or _view == null or _rigs == null:
		return
	_tick = now
	_was_at = _at
	_at = {}
	var canvas: Transform2D = _rigs.get_global_transform_with_canvas()
	var screen: Rect2 = (
		canvas.affine_inverse() * Rect2(Vector2.ZERO, _rigs.get_viewport_rect().size)
	)
	var far: Dictionary[int, int] = CrowdPairs.order_of(_view)
	var snap: PackedFloat64Array = _view.fx_feed.last_snap
	var alive: Dictionary[int, Vector2] = {}
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		var slot: int = int(snap[r])
		var kind: int = int(snap[r + 1])
		var spot: Vector2 = Vector2(snap[r + 4], snap[r + 5]) * SimConst.PX_PER_M
		if (kind == SimConst.K_PED or kind == SimConst.K_COP) and screen.has_point(spot):
			_at[slot] = canvas * spot
			_person(slot, int(snap[r + 2]), spot, far)
			if int(snap[r + 2]) != SimConst.M_DEAD and int(snap[r + 2]) != SimConst.M_DOWN:
				alive[slot] = spot
		r += SimConst.SNAP_STRIDE
	_remains(canvas, screen)
	_pairs.tick(alive, far, _rigs.rig_for)
	for i: int in range(asked.size() - 1, -1, -1):
		if now >= asked[i].get_slice(":", 0).to_int():
			if _at.has(asked[i].get_slice(":", 1).to_int()):
				_change("asked", asked[i].get_slice(":", 1).to_int())
			asked.remove_at(i)
	for slot: int in _how.keys():
		if not _at.has(slot):
			@warning_ignore("return_value_discarded")
			_how.erase(slot)


func _person(slot: int, mode: int, spot: Vector2, far: Dictionary[int, int]) -> void:
	var how: String = "none"
	if _rigs.rig_for(slot) != null:
		how = "rig"
	elif _rigs.rest.ids().has(slot):
		how = "rest"
	elif far.has(slot):
		how = "atlas"
	var state: String = "alive"
	if mode == SimConst.M_DEAD:
		state = "dead"
	elif mode == SimConst.M_DOWN:
		state = "down"
	var open: bool = _umbrellas != null and _umbrellas._art.has(slot)
	if open:
		_umbrella(slot, how, spot)
	_add("ticks_%s_%s" % [state, how])
	var same: bool = _mode.get(slot, mode) == mode
	if not same and state == "dead":
		_add("died_as_%s_then_%s" % [_how.get(slot, "none"), how])
	if _how.has(slot) and _how[slot] != how and same and (state != "alive" or open):
		_change("%s_%s_to_%s" % ["umbrella" if state == "alive" else state, _how[slot], how], slot)
	_how[slot] = how
	_mode[slot] = mode


## The umbrella's middle against the feet of the figure under it, as drawn (world px).
func _umbrella(slot: int, how: String, spot: Vector2) -> void:
	var rig: CutRig = _rigs.rig_for(slot)
	var feet: Vector2 = rig.global_position if rig != null else spot
	var off: Vector2 = _umbrellas._art[slot].global_position - feet
	for row: Array in [[how + "_aside", absf(off.x)], [how + "_above", -off.y]]:
		var key: String = row[0]
		var value: float = row[1]
		var list: PackedFloat32Array = _held.get(key, PackedFloat32Array())
		@warning_ignore("return_value_discarded")
		list.append(value)
		_held[key] = list


## The sim has dropped a body and the view keeps it.
func _remains(canvas: Transform2D, screen: Rect2) -> void:
	for child: Node in _rigs.get_children():
		var kept: CrowdRemains = child as CrowdRemains
		if kept == null:
			continue
		for body: CrowdRemains.Body in kept.left:
			var spot: Vector2 = body.at * SimConst.PX_PER_M
			if _kept.has(body) or not screen.has_point(spot):
				_kept[body] = true
				continue
			_kept[body] = true
			_at[body.slot] = canvas * spot
			var how: String = "kept_atlas" if body.parts.is_empty() else "kept_sprites"
			_change("dead_%s_to_%s" % [_how.get(body.slot, "none"), how], body.slot)


func _change(kind: String, slot: int) -> void:
	_add(kind)
	var row: Dictionary = {"kind": kind, "slot": slot, "tick": _tick}
	_due.append(row)
	_log.append(row)


func _shoot() -> void:
	if _tick == _shot:
		return
	_shot = _tick
	var image: Image = _view.get_viewport().get_texture().get_image()
	for row: Dictionary in _due:
		_cut(row, image)
	_due.clear()
	_before = image


func _cut(row: Dictionary, image: Image) -> void:
	var kind: String = row["kind"]
	var slot: int = row["slot"]
	if _before == null or not _was_at.has(slot) or _saved.get(kind, 0) >= PAIRS_A_KIND:
		return
	var out: Image = Image.create_empty(CUT.x * 2 + 4, CUT.y, false, image.get_format())
	var up: Vector2 = Vector2(CUT.x * 0.5, CUT.y * 0.6)
	out.blit_rect(_before, Rect2i(Vector2i((_was_at[slot] - up).round()), CUT), Vector2i.ZERO)
	out.blit_rect(image, Rect2i(Vector2i((_at[slot] - up).round()), CUT), Vector2i(CUT.x + 4, 0))
	var file: String = "%s_t%05d_%d.png" % [kind, row["tick"], slot]
	_saved[kind] = _saved.get(kind, 0) + 1
	if out.save_png(dir.path_join(file)) != OK:
		Log.error("bench", "cannot write %s" % file)


func _add(key: String) -> void:
	_count[key] = _count.get(key, 0) + 1


func _exit_tree() -> void:
	_count.merge(_pairs.count)
	var held: Dictionary = {}
	for key: String in _held:
		var list: PackedFloat32Array = _held[key]
		list.sort()
		var n: int = list.size()
		held[key] = [n, list[0], list[n >> 1], list[floori(n * 0.99)], list[n - 1]]
	var body: Dictionary = {
		"counts": _count,
		"umbrella_n_min_median_p99_max": held,
		"pairs": _pairs.pairs,
		"changes": _log
	}
	var f: FileAccess = FileAccess.open(dir.path_join("swaps.json"), FileAccess.WRITE)
	if f == null or not f.store_string(JSON.stringify(body, " ")):
		Log.error("bench", "cannot write swaps.json in %s" % dir)
