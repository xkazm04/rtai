class_name ContactLens
extends Node
## After rig selection, the displayed source cell, UV-to-viewport map and moving camera.
## Deliberately do not read a solver's predicted contact. The ruler samples the art separately.

var _log: FileAccess
var _host: ArenaRigs
var _subjects: Array[Fighter]
var _route: ContactRoute
var _last: int = -1


func watch(host: ArenaRigs, actors: Array[Fighter], route: ContactRoute) -> bool:
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_drawn)
	_host = host
	_subjects = actors
	_route = route
	_log = FileAccess.open(OS.get_environment("GTAI_CONTACT_LOG"), FileAccess.WRITE)
	return _log != null


func _drawn() -> void:
	var arena: CombatArena = _host.stage.arena
	if arena.tick == _last:
		return
	_last = arena.tick
	var camera: Transform2D = get_viewport().get_canvas_transform()
	var actors: Array[Dictionary] = []
	for h: Fighter in _subjects:
		actors.append(sample(_host, h, arena.squad_ai.mind_for(h).agent))
	var frame: Dictionary = {
		"tick": arena.tick,
		"shot": _route.shot,
		"local": _route.local_tick,
		"cut": _route.cut,
		"command": _pair(_route.desired),
		"bearing": _pair(_route.bearing),
		"pitch": ViewMode.shared().pitch_deg,
		"camera": [_pair(camera.x), _pair(camera.y), _pair(camera.origin)],
		"ppm": SimConst.PX_PER_M,
		"actors": actors
	}
	if not _log.store_line(JSON.stringify(frame, "", false, true)):
		Log.error("contact_course", "trace write failed")
		get_tree().quit(1)


func _exit_tree() -> void:
	if RenderingServer.frame_post_draw.is_connected(_drawn):
		RenderingServer.frame_post_draw.disconnect(_drawn)
	if _log != null:
		_log.close()


static func sample(host: ArenaRigs, h: Fighter, agent: EnemyAgent) -> Dictionary:
	var record: Dictionary = {
		"kind": h.archetype,
		"id": h.id,
		"pos": _pair(h.pos),
		"face": _pair(h.facing),
		"vel": _pair(agent.vel),
		"state": agent.state,
		"hp": h.hp,
		"hurt": h.hurt_tick,
		"angle_limit": agent.arch.turn_rad_per_tick,
		"radius": agent.radius(),
		"intent": _pair(agent.goal),
		"speed_limit": agent.arch.speed_mps,
	}
	record["near"] = host.rigs.rig_for(h.id) != null
	var card: Sprite2D = visible_card(host, h)
	if card != null:
		record["card"] = CastFeetFrame.sample_sprite(card)
		record["offset"] = _pair(card.get_rect().position)
		record["flip"] = card.flip_h
		if card is FoeTurretCardView:
			record["apron"] = CastFeetFrame.sample_sprite(card.get_child(0) as Sprite2D)
	return record


static func visible_card(host: ArenaRigs, h: Fighter) -> Sprite2D:
	var rig: CutRig = host.rigs.rig_for(h.id)
	var sprite: Sprite2D
	if rig != null:
		sprite = rig.head_card
	elif host.robots != null and host.robots.rig_for(h.id) != null:
		sprite = RobotDeaths.card_of(host.robots.rig_for(h.id))
	elif host._cast != null and host._cast.card_for(h.id) != null:
		sprite = host._cast.card_for(h.id)
	elif host.wave_cards != null:
		sprite = host.wave_cards.card_for(h.id)
	if sprite == null or sprite.texture == null or not sprite.is_visible_in_tree():
		return null
	return sprite


static func _pair(v: Vector2) -> Array[float]:
	return [v.x, v.y]
