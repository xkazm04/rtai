class_name LooseMeter
extends Node2D
## A chequered case picked up on ejection. A belt strap follows the visible art.
## The dial winds down with the salvage clock. Never takes part in the simulation.

var _trip: CabMeter
var _rig: CutRig
var _strap: Vector2 = Vector2.ZERO
var _ink: Color = PaletteTokens.shared().color(&"ink")
var _paper: Color = PaletteTokens.shared().color(&"paper")
var _red: Color = PaletteTokens.shared().color(&"vermilion")


static func carry(actor: CutRig, trip: CabMeter) -> LooseMeter:
	var box: LooseMeter = LooseMeter.new()
	box._rig = actor
	box._trip = trip
	box.process_priority = 90
	box.z_index = 18
	actor.add_child(box)
	box._place()
	return box


func _process(_delta: float) -> void:
	_place()
	queue_redraw()
	if _trip.result != CabMeter.Result.LIVE:
		set_process(false)


func _place() -> void:
	var card: Sprite2D = _rig.head_card
	if card != null and card.visible and card.has_meta(RivetFrames.ON):
		_on_card(card)
		return
	var arm: RigLimbs = _rig.sides[BodyPlan.L]
	var hand: Vector2 = _rig.hip_world(BodyPlan.L)
	if not _rig.limbs_cold and arm.hand != null and arm.hand.visible:
		hand = arm.hand.global_position
	_strap = Vector2.ZERO
	global_transform = Transform2D(-0.15, hand)


func _on_card(card: Sprite2D) -> void:
	var frame: Rect2 = card.get_rect()
	var shift: float = -0.07 * _rig.fwd().x if RivetWalk.is_grid(card) else 0.0
	var belt: Vector2 = frame.position + frame.size * Vector2(0.5 + shift, 0.665)
	var reach: float = 0.17 * frame.size.y
	var at: Vector2 = card.to_global(belt + Vector2(reach, -reach * 0.48))
	var shoulder: Vector2 = card.to_global(belt + Vector2(-reach * 0.35, -reach * 0.10))
	global_transform = Transform2D(-0.12, at)
	_strap = to_local(shoulder)


func _draw() -> void:
	if _strap != Vector2.ZERO:
		draw_line(_strap, Vector2(0, 5), _ink, 4.0, true)
		draw_line(_strap, Vector2(0, 5), _paper, 1.5, true)
	var box: Rect2 = Rect2(-13, 4, 26, 19)
	draw_arc(Vector2(0, 5), 6, PI, TAU, 12, _ink, 4, true)
	draw_arc(Vector2(0, 5), 6, PI, TAU, 12, _red, 2, true)
	draw_rect(box.grow(2), _ink)
	draw_rect(box, _paper)
	draw_rect(box.grow(-1), _red)
	draw_rect(Rect2(-11, 6, 22, 10), _ink)
	draw_arc(Vector2(0, 15), 7, PI, TAU, 16, _paper, 2, true)
	var turn: float = float(_trip.left) / _trip.salvage_ticks
	draw_line(Vector2(0, 15), Vector2(0, 15) + Vector2.LEFT.rotated(turn * PI) * 7, _red, 2, true)
	draw_rect(Rect2(-10, 17, 20, 4), _paper)
	for i: int in 10:
		draw_rect(Rect2(i * 2 - 10, 17 + (i % 2) * 2, 2, 2), _ink)
