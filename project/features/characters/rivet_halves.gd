class_name RivetHalves
extends RefCounted
## n43 halves (`--halves-n43`): Rivet acts with his upper body while his legs keep running. Any
## action cell on his card (RivetFrames placed it as it always did: a claw strike, a reload) loses
## its own standing legs, and the walk or run cell he would be in draws its legs under it. The two
## are joined at the hazard collar, so his head rides the stride and the swing is his shoulders'.
## Standing still, the whole drawn figure is back. Render only.
##
## For a lane with a new action cell (n43 claw):
## 1. Place the cell on rig.head_card as RivetStrike.placed does (texture, META RivetFrames.ON =
##    the sheet's path, hframes, vframes, frame, offset, scale). Nothing else to call.
## 2. Give the sheet a row in tools/art/rivet_hips.json ("half": "upper", a `legs` box round each
##    boot and thigh per cell) and run tools/art/rivet_hips.py. A sheet or a cell without a row is
##    drawn whole, legs planted: a held pose (a throw, a seize) that should stand simply has none.
## 3. hit_index(rig) is the chain's hit (1 jab, 2 backhand, 3 slam; 0 = no strike) while a strike
##    plays: choose the row, column or sheet by it.
## 4. A point of the drawn cell (a claw's tip, a grip) is card.to_global(card.offset + texel) after
##    RivetFrames.step; shift(rig) is how far the join moved the cell from where it was placed.

const FLAG: String = "--halves-n43"
const HIT: StringName = &"rivet_hit_index"
const SHIFT: StringName = &"rivet_halves_shift"
const SIZE: StringName = &"rivet_halves_size"
const LEGS: NodePath = ^"halves_legs"
const POSE: NodePath = ^"guard_pose"


static func on() -> bool:
	return LaunchArgs.on(FLAG)


## The claw chain's running hit, 1-based; 0 outside a strike.
static func hit_index(rig: CutRig) -> int:
	return rig.get_meta(HIT, 0) if rig.clips.strike_t >= 0.0 else 0


## The rig feed names the hit whose clip it starts (ArenaRigs).
static func tell_hit(rig: CutRig, index: int) -> void:
	if rig != null:
		rig.set_meta(HIT, index)


## Global px the join moved this pose's card by; ZERO on a whole figure.
static func shift(rig: CutRig) -> Vector2:
	return rig.get_meta(SHIFT, Vector2.ZERO)


## True while the drawn figure is an upper body on running legs.
static func split(rig: CutRig) -> bool:
	return rig.head_card != null and RivetHalfSheet.on(rig.head_card)


## RivetFrames.step, between the placed card and its beats. `s`: figure scale per 110-space px.
static func join(rig: CutRig, card: Sprite2D, s: float) -> void:
	_hold(rig, card)
	RivetGlide.land(card)  # n45: on his boots, not on his flame
	var path: String = str(card.get_meta(RivetFrames.ON, ""))
	var top: RivetHips.Cut = null
	var free: bool = not rig.dead and not rig.clips.rolling() and not _covered(card)
	if on() and free:
		RivetSize.note(rig, card, path)
		card.global_scale *= RivetSize.fit(rig, card, path)
		top = RivetHips.cut(RivetHips.UPPER, path, card.frame)
	var legs: Sprite2D = _legs(card, top != null)
	var low: RivetHips.Cut = _stride(rig, card, legs, s) if top != null else null
	if low == null:
		RivetHalfSheet.release(card)
		rig.set_meta(SHIFT, Vector2.ZERO)
		if legs != null:
			legs.hide()
		RivetGlide.carry(rig, card, top != null, "", Vector2.ZERO)  # n45
		return
	var to: Vector2 = legs.to_global(legs.offset + low.at)
	var at: Transform2D = legs.global_transform
	card.global_rotation += RivetLevel.turn(path, card.frame)  # n44: his hips over the run's
	var from: Vector2 = card.to_global(card.offset + _seen(card, top.at))
	card.global_position += to - from
	legs.global_transform = at
	rig.set_meta(SHIFT, to - from)
	var on_legs: String = RivetPaint.sheet_of(legs)
	RivetGlide.carry(rig, card, true, on_legs, to - from)  # n45: no hop as his legs start or stop
	_draw(rig, card, top, low)


static func _art() -> String:
	return ViewMode.shared().art


## A heavy hit's drawn cell stands in for his card (PlayerGuardPose): on the move it loses its own
## legs too and rides the running ones. After the pose is shown (PlayerGuardView).
static func ride(rig: CutRig) -> void:
	var card: Sprite2D = rig.head_card
	var pose: Sprite2D = card.get_node_or_null(POSE) as Sprite2D
	if pose == null:
		return
	var was: Vector2 = pose.get_meta(SHIFT, Vector2.ZERO)
	pose.set_meta(SHIFT, Vector2.ZERO)
	pose.global_position -= was
	var top: RivetHips.Cut = null
	if on() and pose.visible and not rig.dead:
		top = RivetHips.cut(RivetHips.UPPER, RivetPaint.sheet_of(pose), pose.frame)
	var size: float = 1.0
	if top != null and not RivetStand.on():  # n44: PlayerGuardPose draws it at that size already
		size = RivetSize.fit(rig, pose, RivetPaint.sheet_of(pose))
	var had: float = pose.get_meta(SIZE, 1.0)
	pose.global_scale *= size / had
	pose.set_meta(SIZE, size)  # PlayerGuardPose places it by this until the next pose
	var legs: Sprite2D = _legs(card, top != null)
	var s: float = RivetFrames.scale_of(_art())
	var low: RivetHips.Cut = _stride(rig, card, legs, s) if top != null else null
	if low == null:
		RivetHalfSheet.release(pose)
		return
	var by: Vector2 = legs.to_global(legs.offset + low.at)
	by -= pose.to_global(pose.offset + _seen(pose, top.at))
	pose.set_meta(SHIFT, by)
	pose.global_position += by
	pose.self_modulate = Color(1.0, 1.0, 1.0, pose.self_modulate.a)
	legs.self_modulate = pose.self_modulate
	_draw(rig, pose, top, low)


## Each half in the metal of that half of the run he is in, so nothing flashes when an action starts
## or ends: the bare grid's as RivetBeatsDraw grades it, or for a reload the armed grid's.
static func _draw(rig: CutRig, upper: Sprite2D, top: RivetHips.Cut, low: RivetHips.Cut) -> void:
	var legs: Sprite2D = _legs(rig.head_card, false)
	var head: Color = top.to_head
	var sheet: String = RivetPaint.sheet_of(upper)  # n45
	sheet = RivetArmedBody.strip(sheet)
	var metal: Color = top.to
	if metal == Color.BLACK or RivetLevel.knows(sheet):  # n44: bare legs too
		var name: String = str(legs.get_meta(RivetFrames.ON)).trim_prefix(RivetStrips.DIR)
		var grade: Color = Color.WHITE
		if RivetBeatsDraw.of(rig) != null:
			grade = RivetBeatsDraw.GRADE.get(name, Color.WHITE)
			grade = RivetLevel.gain(RivetStrips.DIR + name, legs.frame, grade)  # n44
		head = low.head * grade
		metal = low.bronze * grade
	var tint: Color = top.tone(head)  # n44: the level the whole cell has when he stands
	tint = RivetLevel.gain(sheet, upper.frame, tint)
	RivetHalfSheet.show(upper, top, tint)
	RivetHalfSheet.show(legs, low, low.tone(metal), RivetPlant.bend(rig))
	legs.show()


## Poses `legs` on the bare walk or run cell of this stride; null when he stands or the cell has
## no cut.
static func _stride(rig: CutRig, card: Sprite2D, legs: Sprite2D, s: float) -> RivetHips.Cut:
	var art: String = _art()
	var path: String = RivetWalk.bare_path(rig, art) if RivetWalk.moving(rig) else ""
	if path.is_empty():
		return null
	if str(legs.get_meta(RivetFrames.ON, "")) != path:
		RivetFrames.set_strip(legs, path)
	var phase: float = RivetWalk.phase_of(rig, art, s, legs)
	var row: int = RivetArmedRun.row(rig, RivetFrames.oct_of(rig))
	legs.frame = RivetWalk.frame_of(row, phase, legs.hframes)
	legs.global_rotation = 0.0
	legs.global_scale = Vector2(s, s * RivetBob.stretch(legs)) * RivetFit.texel(legs)
	legs.global_position = rig.global_position - RivetBob.up(legs, s)
	legs.self_modulate = Color(1.0, 1.0, 1.0, card.self_modulate.a)
	RivetPlant.apply(rig, legs)
	return RivetHips.cut(RivetHips.LEGS, path, legs.frame)


## The contact's hang keeps the cell the blow landed in (RivetBeatsDraw, which runs after the join):
## the cut has to be that cell's.
static func _hold(rig: CutRig, card: Sprite2D) -> void:
	var feel: RivetBeats = RivetBeatsDraw.of(rig) if on() else null
	if feel == null or feel.beat != RivetBeats.Beat.IMPACT or feel.age >= RivetBeats.IMPACT_HOLD:
		return
	if feel.held_frame >= 0 and feel.held_cells == card.hframes * card.vframes:
		card.frame = feel.held_frame
		card.flip_h = feel.held_flip


## True while the guard pose (a block, a hit, a fall) stands in for the card.
static func _covered(card: Sprite2D) -> bool:
	var pose: Sprite2D = card.get_node_or_null(POSE) as Sprite2D
	return pose != null and pose.visible


## The cell point as the card shows it (mirrored with it).
static func _seen(card: Sprite2D, at: Vector2) -> Vector2:
	if not card.flip_h:
		return at
	return Vector2(card.texture.get_width() / float(card.hframes) - at.x, at.y)


static func _legs(card: Sprite2D, make: bool) -> Sprite2D:
	var legs: Sprite2D = card.get_node_or_null(LEGS) as Sprite2D
	if legs == null and make:
		legs = Sprite2D.new()
		legs.name = LEGS.get_name(0)
		legs.centered = false
		legs.show_behind_parent = true
		legs.use_parent_material = true
		card.add_child(legs)
	return legs
