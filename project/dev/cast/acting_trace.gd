class_name ActingTrace
extends RefCounted
## Record the frontmost owner, sprite cell and screen transform separately from the
## simulated foot point. The rig fallback has no sheet, so report hands and feet instead.

var _file: FileAccess
var _cast: ArenaRigs


func open(host: ArenaRigs, pitch: int) -> bool:
	_cast = host
	var path: String = OS.get_environment("GTAI_ACTING_TRACE")
	if path.is_empty():
		return true
	_file = FileAccess.open(path, FileAccess.WRITE)
	if _file == null:
		return false
	var header: Dictionary = {
		"schema": "gtai.acting-lab/1",
		"pitch": pitch,
		"ppm": 32,
		"hz": 60,
		"reduced": MotionPolicy.reduced(),
		"build": OS.get_environment("GTAI_ACTING_BUILD"),
	}
	return _file.store_line(JSON.stringify(header))


func write(frame: int, arena: CombatArena, bodies: Array[Fighter]) -> void:
	if _file == null:
		return
	var xf: Transform2D = _cast.rigs.get_global_transform_with_canvas()
	var actors: Array[Dictionary] = []
	for h: Fighter in bodies:
		var mind: SquadMind = arena.squad_ai.minds[h.id]
		var at: Vector2 = xf * (h.pos * SimConst.PX_PER_M)
		var row: Dictionary = {
			"id": h.id,
			"kind": h.archetype,
			"ground": [at.x, at.y],
			"facing": [h.facing.x, h.facing.y],
			"hp": h.hp,
			"hurt": h.hurt_tick,
			"tell": maxi(RangedTell.left(h, arena), maxi(h.tell_left, h.swing_left)),
			"shot": mind.agent.shot_tick,
		}
		_read(h, row)
		actors.append(row)
	var sample: Dictionary = {"frame": frame, "tick": arena.tick, "cam": _xf(xf), "actors": actors}
	if not _file.store_line(JSON.stringify(sample)):
		Log.error("acting_lab", "could not write sample %d" % frame)


func close() -> void:
	if _file != null:
		_file.close()


func _read(h: Fighter, row: Dictionary) -> void:
	var human: CutRig = _cast.rigs.rig_for(h.id)
	var robot: CutRig = _cast.robots.rig_for(h.id)
	var rig: CutRig = robot if robot != null else human
	var count: int = 0
	if rig != null and rig.is_visible_in_tree():
		count += 1
		row["rig"] = rig.actor_id
		if StreetWalkerCards.hides_parts(rig):
			_card(rig.head_card, row)
		else:
			_parts(rig, row)
	if robot != null:
		var card: Sprite2D = RobotDeaths.card_of(robot)
		if card != null and card.is_visible_in_tree():
			count += 1
			_card(card, row)
	var far: Sprite2D = _cast._cast.card_for(h.id)
	var wave: Sprite2D = _cast.wave_cards.card_for(h.id)
	for sprite: Sprite2D in [far, wave]:
		if sprite != null and sprite.is_visible_in_tree():
			count += 1
			_card(sprite, row)
			row["far"] = true
	row["owners"] = count


func _parts(rig: CutRig, row: Dictionary) -> void:
	var ends: Array[Array] = []
	for side: RigLimbs in rig.sides:
		for spr: Sprite2D in [side.hand if side.hand != null else side.fore, side.foot]:
			if spr != null and spr.is_visible_in_tree() and spr.texture != null:
				var p: Vector2 = spr.get_global_transform_with_canvas().origin
				ends.append([p.x, p.y])
			else:
				ends.append([])
	row["parts"] = ends
	row["body"] = _xf(rig.body.get_global_transform_with_canvas())


func _card(card: Sprite2D, row: Dictionary) -> void:
	if card.has_meta(SquadCarPose.CELL):
		var cover: Sprite2D = card.get_meta(SquadCarPose.CELL)
		if cover.is_visible_in_tree():
			card = cover
	if card.texture == null or not card.is_visible_in_tree():
		return
	row["sheet"] = card.texture.resource_path
	if card.region_enabled:
		row["region"] = [card.region_rect.position.x, card.region_rect.size.x]
	row["cell"] = [card.frame_coords.x, card.frame_coords.y, card.hframes, card.vframes]
	row["xf"] = _xf(card.get_global_transform_with_canvas())
	var offset: Vector2 = card.get_rect().position
	row["offset"] = [offset.x, offset.y]
	row["flip"] = [card.flip_h, card.flip_v]
	if card.has_meta(StreetCopWalk.CONTACT):
		var contact: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
		if contact.pinned:
			row["support"] = posmod(contact.cell, contact.drawings) >= (contact.drawings >> 1)


func _xf(xf: Transform2D) -> Array[float]:
	return [xf.x.x, xf.x.y, xf.y.x, xf.y.y, xf.origin.x, xf.origin.y]
