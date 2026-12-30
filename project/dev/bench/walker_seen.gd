class_name WalkerSeen
extends Node
## Who of the crowd in the picture is drawn (n45 umbrellas; dev/bench/city_frames --seen=<json>).
## Each tick, every living pedestrian of the sim's snapshot with his feet on screen is looked up
## as a full rig, then in the people layer's own instance buffer; found in neither he is unseen.
## Behind a building is counted apart. Also the umbrellas: over nobody, off, under. Reads only.

## Spot to figure top: a rig stands upright, a crowd figure lies along his heading.
const RIG_TALL_PX: float = 50.0
const CROWD_TALL_PX: float = 32.0
const UMBRELLA_PX: float = 16.0

var out_path: String = ""
var world: World = null
var _view: CityView = null
var _rigs: CharacterRigs = null
var _occlusion: CityOcclusion = null
var _umbrellas: StreetUmbrellas = null
var _tick: int = -1
var _count: Dictionary[String, int] = {}
var _runs: Dictionary[int, int] = {}
var _lengths: Array[int] = []
var _screen: Rect2 = Rect2()


func _ready() -> void:
	process_priority = 1000  # after the view has written the crowd and the rigs have sorted
	_find(world)


func _find(node: Node) -> void:
	if node is CityView:
		_view = node
	elif node is CharacterRigs:
		_rigs = node
	elif node is CityOcclusion:
		_occlusion = node
	elif node is StreetUmbrellas:
		_umbrellas = node
	for child: Node in node.get_children():
		_find(child)


func _process(_delta: float) -> void:
	var now: int = world.context().clock.tick()
	if now == _tick or _view == null or _rigs == null:
		return
	_tick = now
	var snap: PackedFloat64Array = _view.fx_feed.last_snap
	var to_world: Transform2D = _rigs.get_global_transform_with_canvas().affine_inverse()
	_screen = to_world * Rect2(Vector2.ZERO, _rigs.get_viewport_rect().size)
	var crowd: Dictionary[int, bool] = _crowd_slots()
	var unseen: Dictionary[int, bool] = {}
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		var at: Vector2 = Vector2(snap[r + 4], snap[r + 5]) * SimConst.PX_PER_M
		var mode: int = int(snap[r + 2])
		if int(snap[r + 1]) == SimConst.K_PED and mode != SimConst.M_DEAD and _screen.has_point(at):
			var head: Vector2 = Vector2(snap[r + 6], snap[r + 7])
			_person(int(snap[r]), at, mode, crowd, unseen)
			_lie(int(snap[r]), at, head, crowd)
		r += SimConst.SNAP_STRIDE
	_close_runs(unseen)


## The slots the people layer draws, read from its buffer.
func _crowd_slots() -> Dictionary[int, bool]:
	var rid: RID = _view.crowd.multimeshes[SimConst.RL_PEDS].get_rid()
	var buf: PackedFloat32Array = RenderingServer.multimesh_get_buffer(rid)
	var out: Dictionary[int, bool] = {}
	var n: int = _view._city.sim.get_render_counts()[SimConst.RL_PEDS]  # headless keeps no count
	for i: int in n:
		var at: int = i * SimConst.RL_STRIDE + 13
		if at < buf.size():
			out[roundi(buf[at]) - 1] = true
	return out


func _person(slot: int, at: Vector2, mode: int, crowd: Dictionary, unseen: Dictionary) -> void:
	var rig: CutRig = _rigs.rig_for(slot)
	var shown: bool = rig != null and rig.is_visible_in_tree() and _draws(rig)
	var covered: bool = _covered(at, mode)
	_add("person_ticks")
	var how: String = "rig" if shown else ("crowd" if crowd.has(slot) else "unseen")
	if shown and crowd.has(slot):
		_add("drawn_twice")
	if covered:
		how = "behind_building"
	_add(how)
	if how == "unseen":
		unseen[slot] = true
		_add("unseen_" + _why(slot, at, rig))
	var open: bool = _umbrellas != null and _umbrellas.open.has(slot)
	if open:
		_add("umbrella_ticks")
		if how == "unseen" or how == "behind_building":
			_add("umbrella_over_" + how)
		elif how == "rig" and _top_z(rig) >= _umbrella_z(slot):
			_add("umbrella_under_its_rig")


## Does the open umbrella touch the figure it belongs to?
func _lie(slot: int, at: Vector2, heading: Vector2, crowd: Dictionary) -> void:
	if _umbrellas == null or not _umbrellas._art.has(slot):
		return
	var rig: CutRig = _rigs.rig_for(slot)
	if rig == null and not crowd.has(slot):
		return
	var top: Vector2 = at - Vector2(0.0, RIG_TALL_PX)
	if rig == null and not CrowdUpright.on():
		top = at + Vector2(heading.y, -heading.x) * CROWD_TALL_PX
	var art: Node2D = _umbrellas._art[slot]
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(art.position, at, top)
	var off: bool = near.distance_to(art.position) > UMBRELLA_PX
	var kind: String = "rig" if rig != null else "crowd"
	_add("shown_umbrella_" + kind)
	if off:
		_add("umbrella_off_its_" + kind + "_walker")


func _why(slot: int, at: Vector2, rig: CutRig) -> String:
	if rig != null:
		return "rig_not_shown"
	if _rigs.rest.ids().has(slot):
		return "slot_of_a_kept_corpse"
	var row: int = _rigs.feed.ids.find(slot)
	if row >= 0 and row < _rigs.feed.count and _rigs.full_row(row):
		return "full_row_without_rig"
	var half: Vector2 = _view.get_viewport_rect().size * 0.5 / (_view.zoom * SimConst.PX_PER_M)
	var off: Vector2 = (at / SimConst.PX_PER_M - _view._city.focus).abs()
	if off.x > half.x + 4.0 or off.y > half.y / ViewMode.shared().ground_k() + 4.0:
		return "outside_the_crowd_window"
	return "not_in_the_crowd_layer"


func _covered(at: Vector2, mode: int) -> bool:
	if _occlusion == null:
		return false
	var box: Rect2 = CityCrowdOcclusion.body_box(at, mode)
	var blds: Array[CityOccluders.Bld] = _occlusion._near.in_rect(_screen)
	CityOccluders.merge_extra(blds, _occlusion.extra, _screen)
	for b: CityOccluders.Bld in blds:
		if CityCrowdOcclusion.zone_of(b).has_point(at):
			if box.intersection(b.area).get_area() > box.get_area() * 0.6:
				return true
	return false


func _draws(node: Node) -> bool:
	var item: CanvasItem = node as CanvasItem
	if item != null and (not item.visible or item.modulate.a <= 0.01):
		return false
	if item is Sprite2D or item is Polygon2D or item is MeshInstance2D:
		return true
	for child: Node in node.get_children():
		if _draws(child):
			return true
	return false


func _top_z(node: CanvasItem) -> int:
	var top: int = RigDepthSort.eff_z(node)
	for child: Node in node.get_children():
		var item: CanvasItem = child as CanvasItem
		if item != null and item.visible:
			top = maxi(top, _top_z(item))
	return top


func _umbrella_z(slot: int) -> int:
	var art: CanvasItem = _umbrellas._art.get(slot)
	return RigDepthSort.eff_z(art if art != null else _umbrellas)


func _add(key: String) -> void:
	_count[key] = _count.get(key, 0) + 1


func _close_runs(unseen: Dictionary[int, bool]) -> void:
	for slot: int in _runs.keys():
		if not unseen.has(slot):
			_lengths.append(_runs[slot])
			@warning_ignore("return_value_discarded")
			_runs.erase(slot)
	for slot: int in unseen:
		_runs[slot] = _runs.get(slot, 0) + 1


func _exit_tree() -> void:
	_close_runs({})
	_lengths.sort()
	var n: int = _lengths.size()
	var runs: Dictionary = {"count": n}
	if n > 0:
		runs.merge({"median_ticks": _lengths[n >> 1], "max_ticks": _lengths[n - 1]})
		runs["over_1s"] = _lengths.filter(func(v: int) -> bool: return v >= 60).size()
	var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	var body: Dictionary = {"counts": _count, "unseen_runs": runs}
	if f == null or not f.store_string(JSON.stringify(body)):
		Log.error("bench", "cannot write %s" % out_path)
