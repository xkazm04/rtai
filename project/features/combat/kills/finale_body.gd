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
var _cold: Texture2D
var _new: bool
var _broken: bool
var _base: Vector2
var _reg: FinaleRegistration
var _lead: FinaleLead
var _end_heading: float
var _start: Transform2D
var _pivot: Node2D = Node2D.new()
var _plate: FinaleLead.Plate
var _shield: FinaleShield


static func snapshot(
	card: Sprite2D, cue: FinaleCue, road: GauntletRest, table: SignatureKillTable
) -> FinaleBody:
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
	if cue.actor == &"shield_robot" and ViewMode.shared().art == "p70":
		shot._shield = FinaleShield.new()
		shot._fall.add_child(shot._shield)
	shot.prepare(cue, table)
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
		if _fixed:
			_cold = StreetStrips.get_tex(set_of.hit)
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
	if _lead != null:
		_lead.dress(_fall)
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
	position = _base + m.shift + landing.offset(age, m.fold)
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
			if _fixed:
				FinaleMount.cool(_live, _cold)
			if _lead != null:
				_lead.show_pose(_live, age, _reg)
		if _fixed and age > 0:
			KillFallCells.face(_live, m.heading)
		return
	_settle(m)
	if _shield != null:
		_shield.slide(_fall, age)


func _settle(m: FinaleMotion) -> void:
	LooseLie.undo(_fall)
	KillFallCells.face(_fall, m.heading if _fixed else _end_heading)
	var row: int = LooseLie.row(roundi(m.fold * (_fall.vframes - 1)), _fall.vframes)
	if _new:
		row = NewFoeDown.BROKEN_B if _broken else NewFoeDown.DYING
		if m.fold >= 0.84:
			row = NewFoeDown.WRECK
	if _lead != null and _lead.continues:
		_lead.show_fall(_fall, m.fold)
	else:
		_fall.frame_coords = Vector2i(_fall.frame_coords.x, row)
		StreetFallFit.fit(_fall)
	if _reg != null:
		_reg.register_pose(_fall, m.fold)
	if _lead != null and _lead.continues:  # n45 no-boards: the weapon's own fall, on the same spot
		LooseLie.lay(_fall)
