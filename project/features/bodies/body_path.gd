class_name BodyPath
extends Node
## --body-jumps-n45 (render only, on the rigs' own ticks): the fallen do not jump. A fall is five
## drawings about the point where he stood, and from his knees to flat out the body in them moves
## 1.5 m from one tick to the next. Here what a new drawing moves the body by is paid out over the
## next ticks, so he pitches forward and comes to rest where the last drawing lays him. A body that
## lies already stays where it is seen when its sprites change hands. What throws him (the sim's
## throw, the blow's slide) is not held back. One pass takes every card's shift off before the
## frame touches it, the other puts it on after the rigs have posed: nobody reads a shifted card.

const FLAG: String = "--body-jumps-n45"
const BEFORE_ALL: int = -4000
## After the rigs and the acting passes, before what sorts and hides by the drawn body (101).
const AFTER_RIGS: int = 90
## Of what is left a tick, and the least and the most of it (px: 1 m and 5.4 m a second).
const SHARE: float = 0.16
const LEAST_PX: float = 0.55
const MOST_PX: float = 6.4
## A drawing that moves the body less than this has not jumped.
const FREE_PX: float = 2.0


## One body: where its drawing had it a tick ago, and how far off its place it is shown.
class Body:
	var drawing: int = 0
	var middle: Vector2 = Vector2.INF
	var ground: Vector2 = Vector2.INF
	var off: Vector2 = Vector2.ZERO
	var card: Sprite2D = null


class Restore:
	extends Node
	var host: BodyPath

	func _process(_delta: float) -> void:
		host.lift()


var _rigs: CharacterRigs
var _bodies: Dictionary[int, Body] = {}
var _ticks: int = 0


## With the switch off nothing is added to the tree.
static func attach(rigs: CharacterRigs) -> void:
	if not LaunchArgs.on(FLAG):
		return
	var path: BodyPath = BodyPath.new()
	path._rigs = rigs
	path.process_priority = AFTER_RIGS
	var before: Restore = Restore.new()
	before.host = path
	before.process_priority = BEFORE_ALL
	path.add_child(before)
	rigs.add_child(path)


func _process(_delta: float) -> void:
	var ticks: int = _rigs.ticks_stepped - _ticks
	_ticks = _rigs.ticks_stepped
	follow(ticks)


## How far `actor` is shown off his drawing's own place (px).
func off_of(actor: int) -> Vector2:
	return _bodies[actor].off if _bodies.has(actor) else Vector2.ZERO


## Every card back on its own place.
func lift() -> void:
	for b: Body in _bodies.values():
		if is_instance_valid(b.card) and b.off != Vector2.ZERO:
			b.card.global_position -= b.off
		b.card = null


## After the rigs posed, `ticks` ticks after the last call.
func follow(ticks: int) -> void:
	var feed: RigFeed = _rigs.feed
	var here: Dictionary[int, bool] = {}
	for i: int in feed.count:
		var actor: int = feed.ids[i]
		var rig: CutRig = _rigs.rig_for(actor)
		if feed.kinds[i] == BodyPlan.Kind.RIVET or rig == null or rig.head_card == null:
			continue
		var down: bool = StreetWalkerFall.down(rig)
		if down or _bodies.has(actor):
			here[actor] = _carry(actor, rig, feed.pos[i], ticks if down else maxi(ticks, 1))
	for actor: int in _bodies.keys():
		if not here.get(actor, false):
			_leave(actor)


## False once he is up and shown where he stands.
func _carry(actor: int, rig: CutRig, ground: Vector2, ticks: int) -> bool:
	var card: Sprite2D = rig.head_card
	var lying: Sprite2D = card.get_node_or_null(StreetDeadPlan.NODE) as Sprite2D
	var top: Sprite2D = lying if lying != null else card
	var middle: Vector2 = FallMiddles.shipped().of(top)
	var b: Body = _bodies.get(actor)
	if b == null:
		b = Body.new()
		_bodies[actor] = b
	if middle.is_finite():
		var drawing: int = hash([top.texture.get_rid().get_id(), top.frame, top.flip_h])
		if b.middle.is_finite() and drawing != b.drawing:
			var jump: Vector2 = middle - b.middle - (ground - b.ground)
			b.off -= jump if jump.length() > FREE_PX else Vector2.ZERO
		b.drawing = drawing
	b.middle = middle
	b.ground = ground
	for _k: int in ticks:
		b.off = b.off.move_toward(Vector2.ZERO, pace(b.off.length()))
	b.card = card
	if b.off != Vector2.ZERO:
		card.global_position += b.off
	return b.off != Vector2.ZERO or StreetWalkerFall.down(rig)


## The way a body `left` px off its place goes in a tick.
static func pace(left: float) -> float:
	return clampf(left * SHARE, LEAST_PX, MOST_PX)


## His rig is gone. Sprites that were left lying where he fell stay where they were seen.
func _leave(actor: int) -> void:
	var b: Body = _bodies[actor]
	@warning_ignore("return_value_discarded")
	_bodies.erase(actor)
	var kept: Vector2 = FallMiddles.shipped().of(_rigs.rest.top_sprite(actor))
	if not kept.is_finite() or not b.middle.is_finite():
		return
	var by: Vector2 = b.middle + b.off - kept
	for part: Node2D in _rigs.rest._kept[actor]:
		part.global_position += by
