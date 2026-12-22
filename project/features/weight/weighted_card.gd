class_name WeightedCard
extends RefCounted
## n43 weight (render only): PoseCarry on a body that is drawn by Sprite2Ds (King's bust and pose
## cards, Torque's card, a street machine's). Call `step` once the host has placed its sprite for
## the frame; while the limbs travel the sprite draws the bent drawing, else its own.

var carry: PoseCarry = null
## He tips on over his feet when he stops short (the bosses' own bodies lean by themselves).
var tips: bool = false
## The sprite that shows him now. The King's other card is hidden by a scale of nothing, which a
## bent drawing, laid out through the inverse, would undo: only this one is ever bent.
var _on: Sprite2D = null
var _tick: int = -1
var _ground: Vector2 = Vector2.ZERO
var _speed: Vector2 = Vector2.ZERO
var _bent: bool = false
var _heard: Dictionary[int, bool] = {}


func _init(body: StringName) -> void:
	carry = PoseCarry.new(body)


## `card` shows the drawing `d` of the body at sim tick `now`.
func step(
	card: Sprite2D, d: PoseDrawing, now: int, kind: PoseBeat.Kind, ahead: PoseDrawing = null
) -> void:
	var ticks: int = 0 if _tick < 0 else maxi(now - _tick, 0)
	_tick = now
	if ticks > 0 and ticks < 8:
		var speed: Vector2 = (d.ground - _ground) / ticks
		if tips:
			carry.tip(PoseBeat.lost(_speed, speed))
		_speed = speed
	_ground = d.ground
	if not _heard.has(card.get_instance_id()):
		_heard[card.get_instance_id()] = true
		var err: Error = card.draw.connect(_draw.bind(card)) as Error
		assert(err == OK)
	if card != _on:
		if is_instance_valid(_on):
			_on.queue_redraw()
		_on = card
		card.queue_redraw()
	carry.follow(d, kind, ticks, ahead)
	if carry.stirs or carry.live() != _bent:
		card.queue_redraw()
	_bent = carry.live()


## The body is no longer carried (it died): its sprite draws itself as it was painted.
func let_go() -> void:
	if is_instance_valid(_on):
		_on.queue_redraw()
	_on = null


## Is `card` drawn bent now?
func bends(card: Sprite2D) -> bool:
	return card == _on and card.texture != null and carry.live()


## The sprite's own command is replaced (material, tint and instance values stay).
func _draw(card: Sprite2D) -> void:
	if not bends(card):
		return
	var item: RID = card.get_canvas_item()
	RenderingServer.canvas_item_clear(item)
	var into: Transform2D = card.global_transform.affine_inverse() * Transform2D(0.0, _ground)
	@warning_ignore("return_value_discarded")
	carry.draw(item, into)
