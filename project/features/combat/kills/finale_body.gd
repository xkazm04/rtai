class_name FinaleBody
extends Node2D
## Carry the last visible pose across the LOD boundary. The first draw uses the actual sprite
## transform, including a shove or a car brace. The stock fall drawings take over at the knees.

const COPS: Dictionary[StringName,String] = {
	&"patrol_cop": "cop/head_cap", &"riot_cop": "cop/head_helmet", &"swat": "cop/head_swat"
}

var ground: Vector2
var landing: FinaleLanding = FinaleLanding.new()
var contact: CardContactShadow
var marks: FinaleMarks
var _live: Sprite2D
var _fall: Sprite2D
var _fixed: bool
var _new: bool
var _broken: bool
var _base: Vector2
var _reg: FinaleRegistration
var _lead: FinaleLead
var _end_heading: float
var _start: Transform2D
var _pivot: Node2D = Node2D.new()
var _plate: FinaleLead.Plate


static func snapshot(host: ArenaRigs, cue: FinaleCue, road: GauntletRest) -> FinaleBody:
	var rig: CutRig = RobotShutdownFx.rig_for(host, cue.victim)
	var card: Sprite2D = _card(host, rig, cue.victim)
	if card == null:
		return null
	var shot: FinaleBody = FinaleBody.new()
	shot._shadow(card)
	shot.add_child(shot._pivot)
	shot.ground = card.global_position
	shot._live = GibCut._copy(card)
	shot._plate = FinaleLead.Plate.capture(card, shot._live)
	shot._pivot.add_child(shot._live)
	shot._start = card.global_transform
	shot._start.origin -= shot.ground
	shot._live.transform = shot._start
	shot._fixed = cue.fixed
	shot._new = card is NewFoeCard
	shot._broken = shot._new and card.vframes == NewFoeDown.ROWS
	if not shot._sheet(cue):
		shot.free()
		return null
	shot._pivot.add_child(shot._fall)
	shot._reg = FinaleRegistration.bind(cue, shot._fall, shot._live)
	var end: FinaleMotion = FinaleMotion.sample(cue, FinaleMotion.SPAN)
	shot.landing.configure(road, shot.ground, end, shot._reg)
	shot._end_heading = shot.landing.heading
	if shot._reg != null:
		shot._reg.orient(RigHeadCard.frame_of(shot._end_heading))
	if cue.fixed:
		shot._apron(card)
	shot.hide()
	return shot


static func _card(host: ArenaRigs, rig: CutRig, id: int) -> Sprite2D:
	var c: Sprite2D = RobotDeaths.card_of(rig) if rig != null else null
	if c == null and rig != null:
		c = rig.head_card
	c = _shown(c)
	if c == null and host._cast != null:
		c = _shown(host._cast.card_for(id))
	if c == null and host.wave_cards != null:
		c = _shown(host.wave_cards.card_for(id))
	return c


static func _shown(c: Sprite2D) -> Sprite2D:
	if not is_instance_valid(c):
		return null
	if c.has_meta(SquadCarPose.CELL):
		var brace: Sprite2D = c.get_meta(SquadCarPose.CELL)
		if is_instance_valid(brace) and brace.is_visible_in_tree() and brace.texture != null:
			return brace
	return c if c.is_visible_in_tree() and c.texture != null else null


func _sheet(cue: FinaleCue) -> bool:
	var texture: Texture2D
	var rows: int = StreetWalkerFall.FALL_FRAMES
	var art: String = ViewMode.shared().art
	var k: float = 1.0
	if _new:
		texture = NewFoeDown.texture(cue.actor)
		rows = NewFoeDown.ROWS
	elif COPS.has(cue.actor):
		var path: String = StreetWalkerFall.path_of(art, COPS[cue.actor])
		if path.is_empty():
			return false
		texture = StreetStrips.get_tex(StreetWalkerCards.DIR + path)
		rows = StreetFallBetween.rows_of(path)
		k = StreetCrowdCards.body_scale(cue.victim, StreetCrowdCards.COP_SCALE_VAR)
	else:
		var set_of: CastCards.Sheets = CastCards.current(cue.actor)
		if set_of == null or set_of.fall.is_empty():
			return false
		texture = StreetStrips.get_tex(set_of.fall)
		k = set_of.scale_of(cue.victim)
	if texture == null:
		return false
	_fall = Sprite2D.new()
	_fall.texture = texture
	_fall.hframes = RigHeadCard.FRAMES
	_fall.vframes = rows
	if _fixed or _new:
		_fall.centered = false
		_fall.offset = _live.offset
		_fall.scale = _live.scale
	else:
		var height: float = StreetWalkerCards.HEIGHT_BY_ART.get(art, StreetWalkerCards.HEIGHT_M)
		_fall.scale = Vector2.ONE * (height * SimConst.PX_PER_M * k / StreetWalkerFall.STILL_PX)
	return true


func _shadow(card: Sprite2D) -> void:
	if ViewMode.shared().cast_k <= 0.0:
		return
	contact = CardContactShadow.new()
	contact.material = ContactHatch.material()
	contact.radius = clampf(CardContactShadow.radius_of(card), 13.0, 24.0)
	add_child(contact)


func _apron(card: Sprite2D) -> void:
	for node: Node in card.get_children():
		var part: Sprite2D = node as Sprite2D
		if part != null and part.is_visible_in_tree() and part.texture != null:
			var clone: Sprite2D = GibCut._copy(part)
			clone.transform = _start * part.transform
			_pivot.add_child(clone)


func prepare(cue: FinaleCue, table: SignatureKillTable) -> void:
	_lead = FinaleLead.select_pose(cue, _fall, table)
	marks = FinaleMarks.make(cue, table.gore_full)
	if marks != null:
		add_child(marks)


func mount(holder: Node2D) -> void:
	for node: Node in holder.get_children():
		if node is CanvasItem:
			(node as CanvasItem).hide()
	if holder is RobotDeathFx:
		holder.global_position = ground
		holder.set_process(false)
		holder.self_modulate = Color.TRANSPARENT
	name = "StreetFall"
	reparent(holder, false)
	_base = holder.to_local(ground)
	show()


func step(m: FinaleMotion, age: int, sink: float) -> void:
	position = _base + m.shift + landing.shift * smoothstep(0.0, 1.0, m.fold)
	if contact != null:
		contact.position.y = m.lift
		contact.modulate.a = (1.0 - m.lift / 37.0) * (1.0 - smoothstep(0.5, 1.0, m.fold))
		contact.visible = m.fold < 1.0
	scale = Vector2.ONE * sink
	_pivot.rotation = m.turn
	_pivot.scale.y = 1.0 - m.dip
	if marks != null:
		var centre: Vector2 = Vector2.UP * 21.0
		if _reg != null:
			centre = _reg._standing.lerp(_reg._end, smoothstep(0.0, 1.0, m.fold))
		marks.set_frame(m, age, _pivot.transform * centre)
	# A stance break is a bent, recoverable pose. Playing it before DYING
	# makes the snapper drop its neck then stand up again.
	_live.visible = m.fold < (0.25 if _new else 0.0)
	_fall.visible = not _live.visible
	if _live.visible:
		var releasing: bool = _plate != null and _plate.unwind(_live, age)
		if not releasing and age >= 2:
			_live.material = CardKeyline.material()
			if _lead != null:
				_lead.show_pose(_live, age, _reg)
		if _fixed and age > 0:
			KillFallCells.face(_live, m.heading)
		return
	KillFallCells.face(_fall, m.heading if _fixed else _end_heading)
	var row: int = roundi(m.fold * (_fall.vframes - 1))
	if _new:
		row = NewFoeDown.BROKEN_B if _broken else NewFoeDown.DYING
		if m.fold >= 0.84:
			row = NewFoeDown.WRECK
	_fall.frame_coords = Vector2i(_fall.frame_coords.x, row)
	StreetFallFit.fit(_fall)
	if _reg != null:
		_reg.register_pose(_fall, m.fold)
