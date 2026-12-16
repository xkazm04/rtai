class_name StanceSlump
extends Node
## Weekend lab --stance: a broken body hangs. Its standing card leans over about its feet
## and sways until the break ends. Runs after the rigs posed the card this frame. Render only.

const LEAN: float = 0.38
const SWAY: float = 0.05
const PRIORITY: int = 100

var arena: CombatArena
var figures: FigureTop
var _leaning: Dictionary[Sprite2D, bool] = {}
var _rest: Dictionary[Sprite2D, Transform2D] = {}
var _slumped: Dictionary[Sprite2D, Transform2D] = {}


static func over(host: CombatOverlays) -> StanceSlump:
	var s: StanceSlump = StanceSlump.new()
	s.arena = host.arena
	s.figures = host.figures
	s.process_priority = PRIORITY
	return s


func _process(_delta: float) -> void:
	restore_held()
	for card: Sprite2D in _leaning.keys():
		if is_instance_valid(card):
			card.rotation = 0.0
	_leaning.clear()
	for h: Fighter in arena.hostiles:
		if not h.alive() or not arena.duel.stance.broken(h.id):
			continue
		var card: Sprite2D = figures.card_of(h)
		if card == null or not card.is_visible_in_tree():
			continue
		var side: float = 1.0 if h.id % 2 == 0 else -1.0
		if (
			not h.machine
			and card.has_meta(StreetCopWalk.CONTACT)
			and EnemyRigFeed.contact_on(arena)
		):
			var sway: float = (
				0.0 if MotionPolicy.reduced() else sin(arena.tick * 0.16 + h.id) * SWAY
			)
			var left: int = arena.duel.stance.down_left(h.id)
			var row: StanceTable.Foe = StanceBreak.row_of(h)
			var amount: float = bend(left, row.broken_ticks) if row != null else 1.0
			hold(card, h.pos * SimConst.PX_PER_M, amount * (side * LEAN + sway))
			continue
		card.rotation = side * LEAN + sin(arena.tick * 0.16 + h.id) * SWAY
		_leaning[card] = true


## Show the break on its first tick. Load the leg for three ticks and bring
## the shoulders back over it before the gait is released.
static func bend(left: int, total: int) -> float:
	var edge: int = mini(left, total - left + 1)
	return clampf(float(edge) / clampf(ceilf(total * 0.5), 1.0, 3.0), 0.0, 1.0)


## A human card is a child of a turning head. Its lean lives in world space about the boot.
func hold(card: Sprite2D, ground: Vector2, angle: float) -> void:
	var contact: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
	var upright: Transform2D = Transform2D(0.0, card.global_scale, 0.0, ground)
	if contact.pinned and contact.support != null:
		upright = contact.support.placed
	var placed := Transform2D(upright.x.rotated(angle), upright.y.rotated(angle), upright.origin)
	if contact.registered != null:
		var ink: Vector4 = contact.registered.marks[
			card.frame_coords.x * card.vframes + card.frame_coords.y
		]
		var foot := Vector2(-ink.x if card.flip_h else ink.x, ink.y)
		placed.origin += upright * foot - placed * foot
	_rest[card] = upright
	_set_pose(card, placed)
	_slumped[card] = card.transform


## A half-rate rig may have skipped this tick. Preserve a new hit or drawing if it did pose.
func restore_held() -> void:
	for card: Sprite2D in _slumped:
		if is_instance_valid(card) and card.transform.is_equal_approx(_slumped[card]):
			_set_pose(card, _rest[card])
	_rest.clear()
	_slumped.clear()


static func _set_pose(card: Sprite2D, placed: Transform2D) -> void:
	card.global_transform = placed
	if card.has_meta(StreetCopWalk.CONTACT):
		var contact: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
		if contact.pinned:
			contact.placed = placed
