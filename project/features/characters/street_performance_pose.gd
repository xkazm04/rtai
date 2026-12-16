class_name StreetPerformancePose
extends RefCounted
## A render sample follows a fighter between the full rig and the cheap card. All
## clocks are combat ticks. The same tick drawn twice must keep one pose.

const STILL_M: float = StreetWalkerCards.MOVING / SimConst.PX_PER_M / SimClock.TICK_RATE
const MOBILES: Array[StringName] = [&"patrol_cop", &"contractor", &"robot_gunner", &"robot_thug"]

var kind: StringName
var facing: Vector2
var hurt_age: int
var shot_age: int
var tell: int
var moving: bool
var still: int
var pinned: int
var calm: bool
var tick: int = -1
var _point: Vector2 = Vector2.INF
var _card: Sprite2D
var _sheet: Texture2D
var _children: Dictionary[Node2D, Transform2D] = {}
var _offset: Vector2
var _frame: int
var _mirror: bool
var _base: Transform2D
var _contact: StreetCopWalk.RigContact
var _placed: Transform2D
var _rig: CutRig
var _pelvis: Transform2D
var _torso: Transform2D
var _head: Transform2D


func read(h: Fighter, arena: CombatArena, reduced: bool) -> void:
	if tick == arena.tick:
		return
	var dt: int = 1 if tick < 0 else clampi(arena.tick - tick, 1, 4)
	tick = arena.tick
	kind = h.archetype
	facing = h.facing
	hurt_age = tick - h.hurt_tick
	tell = maxi(RangedTell.left(h, arena), maxi(h.swing_left, h.tell_left))
	var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
	shot_age = tick - mind.agent.shot_tick if mind != null else -1
	if kind == &"robot_thug" and mind != null:
		shot_age = StreetBeats.claw_age(h, mind.agent, tick)
	calm = reduced
	moving = _point.is_finite() and h.pos.distance_to(_point) > STILL_M * dt
	_point = h.pos
	still = 0 if moving else still + dt
	var pushing: bool = mind != null and mind.agent.vel.length_squared() > 0.6
	pinned = pinned + dt if pushing and not moving else 0


func restore() -> void:
	if kind == &"patrol_cop" and is_instance_valid(_card):
		StreetStand.release(_card)
	if is_instance_valid(_card) and _card.texture == _sheet:
		if kind == &"contractor":
			StreetBuild.untrim(_card)
			_card.flip_h = _mirror
		elif kind == &"robot_thug":
			_card.offset = _offset
		_card.transform = _base
		if _frame < _card.hframes * _card.vframes:
			_card.frame = _frame
		if _contact != null:
			_contact.placed = _placed
	for n: Node2D in _children:
		if is_instance_valid(n):
			n.transform = _children[n]
	_children.clear()
	_card = null
	_contact = null
	_sheet = null
	if is_instance_valid(_rig):
		StreetParts.restore(_rig)
		_rig.torso.transform = _torso
		_rig.pelvis.transform = _pelvis
		_rig.head.transform = _head
	_rig = null


func draw_card(card: Sprite2D, shape: bool, timing: bool) -> void:
	_card = card
	_sheet = card.texture
	_frame = card.frame
	_mirror = card.flip_h
	_offset = card.offset
	_base = card.transform
	var source: Transform2D = card.global_transform
	if card.has_meta(StreetCopWalk.CONTACT):
		var contact: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
		if contact.pinned:
			_contact = contact
			_placed = contact.placed
			source = _placed
	if timing:
		StreetBeats.sequence(card, self)
	var sole: Vector2 = StreetBuild.sole(card, _contact)
	var stance: Transform2D = StreetBuild.stance(self) if shape else Transform2D.IDENTITY
	if timing:
		stance *= StreetBeats.lean(self)
	var result: Transform2D = pivot(source, stance, sole)
	if shape:
		result.origin -= result.x * StreetBuild.rest_x(card, self)
		if kind == &"patrol_cop":
			StreetStand.settle(card, self)
		elif kind == &"contractor":
			StreetBuild.trim(card)
		elif kind == &"robot_thug":
			card.offset.x += StreetBuild.frontal_reach(card)
	card.global_transform = result
	if _contact != null:
		_contact.placed = result
	if card is CastFarCard:
		_ground_children(card, result.affine_inverse() * source)


## The siblings of the feet (a contact shadow, an attack mark or the snapper's cable)
## already received the world point for this frame. Keep it through the change of pose.
func _ground_children(card: Sprite2D, undo: Transform2D) -> void:
	for child: Node in card.get_children():
		if child is CardContactShadow or child is NewFoeMarks or child is SnapperNeck:
			var n: Node2D = child as Node2D
			_children[n] = n.transform
			n.transform = undo * n.transform


func draw_rig(rig: CutRig, shape: bool, timing: bool) -> void:
	if kind not in MOBILES:
		return
	_rig = rig
	_torso = rig.torso.transform
	_pelvis = rig.pelvis.transform
	_head = rig.head.transform
	if shape:
		StreetBuild.pose_rig(rig, self)
		StreetParts.wear(rig, kind)
	if timing:
		var turn: float = StreetBeats.turn(self)
		rig.torso.rotation += turn
		rig.head.rotation -= turn * 0.72
		rig.pelvis.rotation -= turn * 0.36


static func pivot(source: Transform2D, change: Transform2D, local: Vector2) -> Transform2D:
	var result: Transform2D = source * change
	result.origin += source * local - result * local
	return result
