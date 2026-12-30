class_name CrowdLie
extends Node
## How the far crowd is drawn (n45 crowd-upright; dev/bench/city_frames --lie=<json>). Each tick,
## every instance of the people layer with its feet in the picture: the living ones, how far their
## figure is turned off upright, how often the facing drawn changes, and who goes from the crowd
## layer to a rig or back, where and when. Reads only.

const LYING_DEG: float = 30.0

var out_path: String = ""
var world: World = null
var _view: CityView = null
var _rigs: CharacterRigs = null
var _tick: int = -1
var _count: Dictionary[String, int] = {}
var _far: Dictionary[int, bool] = {}
var _changes: Array[Array] = []
var _octant: Dictionary[int, int] = {}


func _ready() -> void:
	process_priority = 1000
	for node: Node in world.find_children("*", "Node", true, false):
		_view = node as CityView if node is CityView else _view
		_rigs = node as CharacterRigs if node is CharacterRigs else _rigs


func _process(_delta: float) -> void:
	var now: int = world.context().clock.tick()
	if now == _tick or _view == null or _rigs == null:
		return
	_tick = now
	var to_world: Transform2D = _rigs.get_global_transform_with_canvas().affine_inverse()
	var screen: Rect2 = to_world * Rect2(Vector2.ZERO, _rigs.get_viewport_rect().size)
	var was: Dictionary[int, bool] = _far
	_far = {}
	var rid: RID = _view.crowd.multimeshes[SimConst.RL_PEDS].get_rid()
	var buf: PackedFloat32Array = RenderingServer.multimesh_get_buffer(rid)
	var n: int = _view._city.sim.get_render_counts()[SimConst.RL_PEDS]
	for i: int in n:
		var at: int = i * SimConst.RL_STRIDE
		if at + 13 < buf.size() and screen.has_point(Vector2(buf[at + 3], buf[at + 7])):
			_figure(buf, at)
	for i: int in _rigs.feed.count:
		var pos: Vector2 = _rigs.feed.pos[i]
		if _rigs.full_row(i) and screen.has_point(pos):
			_add("near_rigs")
			if was.has(_rigs.feed.ids[i]):
				var on_screen: Vector2 = to_world.affine_inverse() * pos
				_changes.append([now, _rigs.feed.ids[i], roundi(on_screen.x), roundi(on_screen.y)])


func _figure(buf: PackedFloat32Array, at: int) -> void:
	var column: int = roundi(buf[at + 12]) % CrowdAtlas.cols()
	if column >= CrowdAtlas.CLIP_FIRST[CrowdAtlas.Clip.DEATH] - 2 and column < 23:
		_add("far_dead_or_down")
		return
	var slot: int = roundi(buf[at + 13]) - 1
	var turn: float = Vector2(buf[at], buf[at + 4]).angle()
	_far[slot] = true
	_add("far_living")
	var octant: int = posmod(roundi(turn / (PI * 0.25)), 8)
	_add("heading_%d" % (octant * 45))
	if _octant.get(slot, octant) != octant:
		_add("facing_changes")
	_octant[slot] = octant
	if not CrowdUpright.on() and absf(rad_to_deg(turn)) > LYING_DEG:
		_add("far_lying")


func _add(key: String) -> void:
	_count[key] = _count.get(key, 0) + 1


func _exit_tree() -> void:
	var f: FileAccess = FileAccess.open(out_path, FileAccess.WRITE)
	if f == null or not f.store_string(JSON.stringify({"counts": _count, "far_to_near": _changes})):
		Log.error("bench", "cannot write %s" % out_path)
