extends "res://dev/gauntlet/gauntlet.gd"
## Read the live street once per drawn frame. With --result=PATH the trace is PATH.actors.jsonl.
## The transforms map texture-local pixels (card) and actor-layer pixels (camera) to the viewport.

const NEEDS_WINDOW: bool = true

var _file: FileAccess
var _routes: Dictionary[int, StringName] = {}
var _deaths: Array[Dictionary] = []
var _sample: int = 0


func _ready() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	super._ready()
	if cast == null or _result_path.is_empty():
		return
	_file = FileAccess.open(_result_path + ".actors.jsonl", FileAccess.WRITE)
	if _file == null:
		Log.error("street_trace", "cannot open actor trace for %s" % _result_path)
		get_tree().quit(2)
		return
	@warning_ignore_start("return_value_discarded")
	_watch()
	RenderingServer.frame_post_draw.connect(_observe)
	@warning_ignore_restore("return_value_discarded")


func _watch() -> void:
	@warning_ignore_start("return_value_discarded")
	session.stage.arena.kill_landed.connect(_on_death)
	if session.kills_hook != null:
		session.kills_hook.kills.killed.connect(_route)
	@warning_ignore_restore("return_value_discarded")


func _route(id: int, _s: int, row: SignatureKill, _at: Vector2, _d: Vector2) -> void:
	_routes[id] = row.id


func _on_death(h: Fighter, weapon: StringName, dir: Vector2, at: Vector2, kind: StringName) -> void:
	(
		_deaths
		. append(
			{
				"id": h.id,
				"kind": h.archetype,
				"weapon": weapon,
				"damage": kind,
				"tick": session.stage.arena.tick,
				"dir": _xy(dir),
				"at": _xy(at),
				"signature": _routes.get(h.id, ""),
				"shutdown": h.has_meta(KillEvent.SHUTDOWN),
				"rest": _xy(h.pos),
			}
		)
	)


func _observe() -> void:
	if session == null or cast == null or not cast.rigs.is_inside_tree():
		return
	var arena: CombatArena = session.stage.arena
	var actors: Array[Dictionary] = []
	for h: Fighter in arena.hostiles:
		actors.append(_actor(h, arena))
	var record: Dictionary = {
		"frame": _sample,
		"tick": session.tick(),
		"arena": arena.tick,
		"wave": run.wave,
		"camera": _matrix(cast.rigs.get_global_transform_with_canvas()),
		"player": _xy(arena.rivet.pos),
		"actors": actors,
		"deaths": _deaths
	}
	@warning_ignore("return_value_discarded")
	_file.store_line(JSON.stringify(record, "", false))
	_deaths.clear()
	_sample += 1
	if _sample % 60 == 0:
		_file.flush()


func _actor(h: Fighter, arena: CombatArena) -> Dictionary:
	var out: Dictionary = {
		"id": h.id,
		"kind": h.archetype,
		"pos": _xy(h.pos),
		"face": _xy(h.facing),
		"hp": h.hp,
		"tell": h.tell_left,
		"swing": h.swing_left,
		"hurt": h.hurt_tick,
		"consumed": cast.hidden.has(h.id),
		"gone": cast.gone.has(h.id)
	}
	if arena.squad_ai != null and arena.squad_ai.minds.has(h.id):
		out.merge(_intent(arena.squad_ai.minds[h.id]))
	var rig: CutRig = RobotShutdownFx.rig_for(cast, h.id)
	var card: Sprite2D = _card(rig, h.id)
	if card != null and card.texture != null and card.is_visible_in_tree():
		out["card"] = _image(card)
		if card.has_meta(StreetCopWalk.CONTACT):
			var pin: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
			out["pinned"] = pin.pinned
			out["support_half"] = floori(posmod(pin.cell, pin.drawings) / (pin.drawings * 0.5))
	if rig != null:
		out["rig"] = rig.is_visible_in_tree()
	if cast.robots != null:
		var fx: RobotDeathFx = cast.robots.deaths.fx_of(h.id)
		if fx != null:
			out["wreck"] = fx.kind
		if not h.alive():
			FinaleFrame.note(FinaleFrame.find(session.kills_hook, fx, h.id), out)
	return out


func _card(rig: CutRig, id: int) -> Sprite2D:
	var c: Sprite2D = RobotDeaths.card_of(rig) if rig != null else null
	if c == null and rig != null:
		c = rig.head_card
	if (c == null or not c.is_visible_in_tree()) and cast._cast != null:
		c = cast._cast.card_for(id)
	if (c == null or not c.is_visible_in_tree()) and cast.wave_cards != null:
		c = cast.wave_cards.card_for(id)
	if c != null and c.has_meta(SquadCarPose.CELL):
		var replacement: Sprite2D = c.get_meta(SquadCarPose.CELL)
		if is_instance_valid(replacement) and replacement.is_visible_in_tree():
			return replacement
	return c


static func _image(card: Sprite2D) -> Dictionary:
	return {
		"path": card.texture.resource_path,
		"frame": card.frame,
		"cell": [card.frame_coords.x, card.frame_coords.y],
		"grid": [card.hframes, card.vframes],
		"flip": [card.flip_h, card.flip_v],
		"rect": _xy(card.get_rect().position) + _xy(card.get_rect().size),
		"xf": _matrix(card.get_global_transform_with_canvas())
	}


static func _intent(m: SquadMind) -> Dictionary:
	var a: EnemyAgent = m.agent
	return {
		"state": a.state,
		"state_ticks": a.state_ticks,
		"aim": _xy(a.aim),
		"destination": _xy(m.destination()),
		"post": _xy(m._hide),
		"peek": m._peek,
		"goal": _xy(a.goal),
		"vel": _xy(a.vel),
		"sees": a.sees,
		"token": a.token,
		"shot_tick": a.shot_tick,
		"motion": m.motion,
		"strafing": m.strafing,
		"route_pending": m.route_pending,
		"stun_until": m.stun_until
	}


static func _matrix(t: Transform2D) -> Array[float]:
	return _xy(t.x) + _xy(t.y) + _xy(t.origin)


static func _xy(p: Vector2) -> Array[float]:
	return [p.x, p.y] if p.is_finite() else []


func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_observe):
		RenderingServer.frame_post_draw.disconnect(_observe)
	if _file != null:
		_file.close()
	super._exit_tree()
