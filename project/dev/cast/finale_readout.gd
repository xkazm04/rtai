class_name FinaleReadout
extends RefCounted
## Record the lethal signal separately from both visual owners. Sample the finished frame.
## In the isolated pass hide external marks before drawing. Never touch the animation clocks.

var cases: Dictionary[int, Dictionary] = {}
var frame: int = -1
var _hit: int
var _host: ArenaRigs
var _hook: BrutalityHook
var _arena: CombatArena
var _cast: Array[Fighter]
var _file: FileAccess
var _hits: Dictionary[int, int] = {}
var _serial: Dictionary[int, int] = {}
var _sig: Dictionary[int, StringName] = {}


func open(path: String, hit: int, isolate: bool) -> bool:
	_file = FileAccess.open(path, FileAccess.WRITE)
	if _file == null:
		return false
	_hit = hit
	if isolate:
		@warning_ignore("return_value_discarded")
		RenderingServer.frame_pre_draw.connect(_isolate)
	return true


func bind(session: GauntletSession, host: ArenaRigs, actors: Array[Fighter]) -> void:
	_host = host
	_cast = actors
	_arena = session.stage.arena
	_hook = session.kills_hook
	@warning_ignore_start("return_value_discarded")
	_hook.kills.killed.connect(_signature)
	_arena.kill_landed.connect(_event)
	RenderingServer.frame_post_draw.connect(_observe)
	@warning_ignore_restore("return_value_discarded")


func close() -> void:
	if RenderingServer.frame_post_draw.is_connected(_observe):
		RenderingServer.frame_post_draw.disconnect(_observe)
	if RenderingServer.frame_pre_draw.is_connected(_isolate):
		RenderingServer.frame_pre_draw.disconnect(_isolate)
	if _file != null:
		_file.close()


func _isolate() -> void:
	if _hook == null:
		return
	_hook.view.styles.hide()
	_hook.view.ground.hide()
	RenderingServer.canvas_item_set_self_modulate(_hook.view.get_canvas_item(), Color.TRANSPARENT)
	for h: Fighter in _cast:
		var fx: RobotDeathFx = _host.robots.deaths.fx_of(h.id)
		var body: FinaleBody = FinaleFrame.find(_hook, fx, h.id)
		if body != null and body.contact != null:
			body.contact.hide()
		if fx != null:
			fx.over.hide()
			fx.marks.hide()
			RenderingServer.canvas_item_set_self_modulate(fx.get_canvas_item(), Color.TRANSPARENT)


func _event(h: Fighter, weapon: StringName, _dir: Vector2, _at: Vector2, kind: StringName) -> void:
	_hits[h.id] = _hits.get(h.id, 0) + 1
	cases[h.id]["resolved"] = _hook._fire.weapon_of(h.id, weapon)
	cases[h.id].merge(
		{"weapon": weapon, "damage": kind, "shutdown": h.has_meta(KillEvent.SHUTDOWN)}
	)


func _signature(id: int, s: int, row: SignatureKill, _at: Vector2, _dir: Vector2) -> void:
	_serial[id] = s
	_sig[id] = row.id


func _observe() -> void:
	if frame < 0:
		return
	var actors: Array[Dictionary] = []
	for h: Fighter in _cast:
		actors.append(_sample(h))
	var rec: Dictionary = {
		"frame": frame, "tick": _arena.tick, "actors": actors, "kills": _arena.kills
	}
	@warning_ignore("return_value_discarded")
	_file.store_line(JSON.stringify(rec, "", false))


func _sample(h: Fighter) -> Dictionary:
	var xf: Transform2D = _host.rigs.get_global_transform_with_canvas()
	var at: Vector2 = xf * (h.pos * SimConst.PX_PER_M)
	var rig: CutRig = RobotShutdownFx.rig_for(_host, h.id)
	var card: Sprite2D = RobotDeaths.card_of(rig) if rig != null else null
	if card == null and rig != null:
		card = rig.head_card
	if (card == null or not card.is_visible_in_tree()) and _host._cast != null:
		card = _host._cast.card_for(h.id)
	if (card == null or not card.is_visible_in_tree()) and _host.wave_cards != null:
		card = _host.wave_cards.card_for(h.id)
	var vis: bool = card != null and card.is_visible_in_tree() and card.texture != null
	var fx: RobotDeathFx = _host.robots.deaths.fx_of(h.id)
	var holder: Node2D = _hook.view._holders.get(_serial.get(h.id, -1))
	var row: Dictionary = {
		"id": h.id,
		"x": at.x,
		"y": at.y,
		"face": [h.facing.x, h.facing.y],
		"hp": h.hp,
		"tell": RangedTell.left(h, _arena) if h.has_meta(RangedTell.SCRIPT_DUE) else h.tell_left,
		"swing": h.swing_left,
		"hurt": h.hurt_tick,
		"events": _hits.get(h.id, 0),
		"rig": rig != null and rig.is_visible_in_tree(),
		"card": card.frame if vis else -1,
		"hidden": _host.hidden.has(h.id),
		"sig": _sig.get(h.id, ""),
		"holder": holder != null,
		"fx": fx.kind if fx != null else ""
	}
	FinaleFrame.note(FinaleFrame.find(_hook, fx, h.id), row)
	row["ground"] = _hook.view._grounds.has(_serial.get(h.id, -1))
	if frame == _hit or frame == _hit - 1:
		row["request"] = cases[h.id]
		if vis:
			row["source"] = card.texture.resource_path
	return row
