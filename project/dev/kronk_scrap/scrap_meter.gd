extends Node
## n45 kronk-scrap: one frozen frame of the Kronk fight with the switch off and on, the masks to
## measure it (`kro` Kronk, `scr` his scrap, `riv_a` / `riv_b` Rivet), and for every tick who is
## covered by what (cover.json). The numbers come from measure.py beside this file.
##   GTAI_KS_OUT absolute folder   GTAI_KS_FROM / _TO / _EVERY ticks   GTAI_KS_NEAR metres: only
##   frames with Rivet this close   GTAI_KS_ARMS most frames kept   GTAI_KS_AT ticks, by comma

const NEEDS_WINDOW: bool = true
const ARENA: String = "res://dev/arena/arena.tscn"
const TINT: Color = Color(0.1, 5.0, 0.1)
const TOP_Z: int = 4000
## A frame of its own this many ticks after Rivet worked Kronk's guard open (KronkGuardDrop).
const DROP_AT: int = 6
## And one, at most every AGAIN ticks, where something of Kronk's lies on Rivet or right behind him.
const BAD: Array[String] = ["rivet_magnet_behind", "rivet_scrap_wrong"]
const AGAIN: int = 400
## The same for a chunk right before a man.
const FULL: Array[String] = ["rivet_scrap_full", "cult_scrap_full"]

var _out: String = OS.get_environment("GTAI_KS_OUT")
var _to: int = OS.get_environment("GTAI_KS_TO").to_int()
var _every: int = maxi(OS.get_environment("GTAI_KS_EVERY").to_int(), 1)
var _near: float = OS.get_environment("GTAI_KS_NEAR").to_float()
var _left: int = maxi(OS.get_environment("GTAI_KS_ARMS").to_int(), 1)
var _next: int = OS.get_environment("GTAI_KS_FROM").to_int()
var _at: Array[int] = []
var _game: ArenaGame = null
var _busy: bool = false
var _from: Dictionary[String, int] = {"bad": 300, "scrap": 300}
var _rows: Array[Dictionary] = []
var _cover: KronkCoverCount = KronkCoverCount.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	process_priority = 2000
	KronkSeen.forced = 1
	KronkGiveWay.forced = 1
	for tick: String in OS.get_environment("GTAI_KS_AT").split(",", false):
		_at.append(tick.to_int())
	if not _at.is_empty():
		_next = _at.pop_front()
		_left = 1000
	if not _out.is_absolute_path() or DirAccess.make_dir_recursive_absolute(_out) != OK:
		Log.error("scrap_meter", "needs GTAI_KS_OUT")
		get_tree().quit(2)
		return
	_game = (load(ARENA) as PackedScene).instantiate() as ArenaGame
	_game.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(_game)


func _process(_delta: float) -> void:
	if _busy or _game == null:
		return
	var at: int = _game.session.tick()
	var view: KronkBodyView = _find(_game, KronkBodyView) as KronkBodyView
	_cover.watch(view)
	var fell: int = KronkGuardDrop.age(view.fight) if view != null else -1
	var due: bool = at >= _next - 30 and _left > 0
	RenderingServer.render_loop_enabled = due or fell >= 0
	if at >= _to:
		_finish()
	elif fell == DROP_AT:
		await _hold(at, view, "drop")
	elif _due("scrap", FULL, at):
		await _hold(at, view, "scrap")
	elif _due("bad", BAD, at):
		await _hold(at, view, "bad")
	elif at >= _next and _left > 0:
		if view == null or view.arena == null:
			return
		var gap: float = view.fight.body.pos.distance_to(view.arena.rivet.pos)
		if _near > 0.0 and gap > _near:
			return
		_next = _at.pop_front() if not _at.is_empty() else at + _every
		_left -= 1
		await _hold(at, view, "plain")


func _hold(at: int, view: KronkBodyView, why: String) -> void:
	_busy = true
	await _sample(at, view, why)
	_busy = false


func _due(why: String, words: Array[String], at: int) -> bool:
	if at < _from[why] or not words.any(func(w: String) -> bool: return w in _cover.last):
		return false
	_from[why] = at + AGAIN
	return true


func _sample(tick: int, view: KronkBodyView, why: String) -> void:
	var twin: RivetSeen = _find(_game, RivetSeen) as RivetSeen
	var rig: CutRig = twin._rivet() if twin != null else null
	if rig == null or not RivetFrames.drawn(rig):
		return
	get_tree().paused = true
	RenderingServer.render_loop_enabled = true
	var stem: String = _out.path_join("t%05d_" % tick)
	var way: KronkGiveWay = view._seen.way
	await _shot(stem + "on")
	_dress(view, null)
	await _shot(stem + "off")
	view._ground.visible = false
	await _shot(stem + "air")
	view.modulate = TINT
	await _shot(stem + "kro")
	view.modulate = Color.WHITE
	view._ground.visible = true
	_tint_scrap(view, TINT)
	await _shot(stem + "scr")
	_tint_scrap(view, Color.WHITE)
	_dress(view, way)
	await _rivet_alone(stem, twin, rig)
	var f: BossFight = view.fight
	var feet: Vector2 = rig.get_global_transform_with_canvas().origin
	var row: Dictionary = {"tick": tick, "x": feet.x, "y": feet.y, "state": f.state, "t": f.t}
	row["attack"] = String(f.attack.id) if f.attack != null else ""
	row["gap_m"] = f.body.pos.distance_to(view.arena.rivet.pos)
	row["why"] = why
	row["cover"] = _cover.last
	row["fell"] = KronkGuardDrop.age(f)
	_rows.append(row)
	get_tree().paused = false


func _rivet_alone(stem: String, twin: RivetSeen, rig: CutRig) -> void:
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


## The look with the switch (`way`) or without it (null).
func _dress(view: KronkBodyView, way: KronkGiveWay) -> void:
	var seen: KronkSeen = view._seen
	seen.way = way
	KronkGiveWay.forced = int(way != null)
	view.queue_redraw()
	for i: int in 2:
		seen.layers[-1 - i].visible = way != null
	for n: Node2D in seen.layers:  # paused, nobody else redraws them
		n.queue_redraw()
	if way == null:
		for paint: ShaderMaterial in [seen.body, seen.soot, seen.dull, seen.steel]:
			paint.set_shader_parameter(&"him", KronkGiveWay.NOWHERE)


func _tint_scrap(view: KronkBodyView, tint: Color) -> void:
	for i: int in view._seen.layers.size():
		if view._seen.paints[i] in [view._seen.dull, view._seen.flung]:
			view._seen.layers[i].modulate = tint


func _shot(path: String) -> void:
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	if get_viewport().get_texture().get_image().save_png(path + ".png") != OK:
		Log.error("scrap_meter", "cannot write " + path)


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
	for part: Array in [["rows.json", _rows], ["cover.json", _cover.total]]:
		var file: FileAccess = FileAccess.open(_out.path_join(str(part[0])), FileAccess.WRITE)
		if not file.store_string(JSON.stringify(part[1])):
			Log.error("scrap_meter", "cannot write " + str(part[0]))
	get_tree().quit(0)
