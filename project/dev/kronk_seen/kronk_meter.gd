extends Node
## n45 kronk-seen: the same frozen frame of the Kronk fight drawn as main has it (`off`), with the
## switch (`on`) and with only the scrap dulled (`scrap`, the rival), and the masks to measure them
## by: Rivet alone (`riv_a` / `riv_b`) and Kronk alone (`kro`). Pictures only; the numbers come from
## measure.py beside this file. Plays the arena as a child with its own launch flags.
##   GTAI_KS_OUT absolute folder   GTAI_KS_FROM / _TO / _EVERY ticks   GTAI_KS_NEAR metres: only
##   frames with Rivet this close   GTAI_KS_ARMS most frames kept

const NEEDS_WINDOW: bool = true
const ARENA: String = "res://dev/arena/arena.tscn"
const TINT: Color = Color(0.1, 5.0, 0.1)
const TOP_Z: int = 4000

var _out: String = OS.get_environment("GTAI_KS_OUT")
var _to: int = OS.get_environment("GTAI_KS_TO").to_int()
var _every: int = maxi(OS.get_environment("GTAI_KS_EVERY").to_int(), 1)
var _near: float = OS.get_environment("GTAI_KS_NEAR").to_float()
var _left: int = maxi(OS.get_environment("GTAI_KS_ARMS").to_int(), 1)
var _next: int = OS.get_environment("GTAI_KS_FROM").to_int()
var _game: ArenaGame = null
var _busy: bool = false
var _rows: Array[Dictionary] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 2000
	KronkSeen.forced = 1
	if not _out.is_absolute_path() or DirAccess.make_dir_recursive_absolute(_out) != OK:
		Log.error("kronk_meter", "needs GTAI_KS_OUT")
		get_tree().quit(2)
		return
	_game = (load(ARENA) as PackedScene).instantiate() as ArenaGame
	_game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_game)


func _process(_delta: float) -> void:
	if _busy or _game == null:
		return
	var at: int = _game.session.tick()
	RenderingServer.render_loop_enabled = at >= _next - 30
	if at >= _to or _left <= 0:
		_finish()
	elif at >= _next:
		var view: KronkBodyView = _find(_game, KronkBodyView) as KronkBodyView
		if view == null or view.arena == null:
			return
		if _near > 0.0 and view.fight.body.pos.distance_to(view.arena.rivet.pos) > _near:
			return
		_next = at + _every
		_left -= 1
		_busy = true
		await _sample(at, view)
		_busy = false


func _sample(tick: int, view: KronkBodyView) -> void:
	var twin: RivetSeen = _find(_game, RivetSeen) as RivetSeen
	var rig: CutRig = twin._rivet() if twin != null else null
	if rig == null or not RivetFrames.drawn(rig):
		return
	get_tree().paused = true
	var stem: String = _out.path_join("t%05d_" % tick)
	_dress(view, false, false)
	await _shot(stem + "off")
	view.modulate = TINT
	await _shot(stem + "kro")
	view.modulate = Color.WHITE
	_dress(view, false, true)
	await _shot(stem + "scrap")
	_dress(view, true, true)
	await _shot(stem + "on")
	twin.visible = false
	var z: int = rig.z_index
	rig.z_as_relative = false
	rig.z_index = TOP_Z
	await _shot(stem + "riv_a")
	rig.modulate = TINT
	await _shot(stem + "riv_b")
	rig.modulate = Color.WHITE
	rig.z_as_relative = true
	rig.z_index = z
	twin.visible = true
	var f: BossFight = view.fight
	var feet: Vector2 = rig.get_global_transform_with_canvas().origin
	var row: Dictionary = {"tick": tick, "x": feet.x, "y": feet.y, "state": f.state, "t": f.t}
	row["attack"] = String(f.attack.id) if f.attack != null else ""
	row["gap_m"] = f.body.pos.distance_to(view.arena.rivet.pos)
	_rows.append(row)
	get_tree().paused = false


## The look of one arm: the body's paint and the scrap's (false = as main prints it).
func _dress(view: KronkBodyView, body: bool, scrap: bool) -> void:
	var seen: KronkSeen = view._seen
	for ci: CanvasItem in [view, view._ground, view._air] as Array[CanvasItem]:
		ci.material = seen.soot if body else null
		ci.queue_redraw()
	for i: int in seen.layers.size():
		var shown: bool = scrap if seen.paints[i] == seen.dull else body
		seen.layers[i].material = seen.paints[i] if shown else null
		seen.layers[i].queue_redraw()
	view.paint._boom.arm = KronkSeen.ARM if body else KronkBoom.ARM
	view.paint._boom.pin = KronkSeen.PIN if body else KronkBoom.PIN


func _shot(path: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png(path + ".png") != OK:
		Log.error("kronk_meter", "cannot write " + path)


func _find(node: Node, kind: Script) -> Node:
	if is_instance_of(node, kind):
		return node
	for child: Node in node.get_children():
		var found: Node = _find(child, kind)
		if found != null:
			return found
	return null


func _finish() -> void:
	_busy = true
	var file: FileAccess = FileAccess.open(_out.path_join("rows.json"), FileAccess.WRITE)
	if not file.store_string(JSON.stringify(_rows)):
		Log.error("kronk_meter", "cannot write rows.json")
	Log.info("kronk_meter", "%d frames" % _rows.size())
	get_tree().quit(0)
