class_name StreetWeight
extends Node
## n43 weight (render only, --weight-n43): the street's machines carry their limbs from one
## drawing to the next (PoseCarry): the thug's hand travels the swing it used to jump, and the
## winch, the lobber, the snapper and the pouncer load and let go as one body. The last pass over
## their cards, after the acting pass; a dead machine keeps its last drawing as it was painted.

const KINDS: Array[StringName] = [&"robot_thug"]
## A hit's own drawing is thrown, not eased into, this long after the blow.
const HIT_TICKS: int = 12

var host: ArenaRigs
var arena: CombatArena
var _bodies: Dictionary[Fighter, WeightedCard] = {}


static func attach(drawer: RigHost, stage: CombatArena) -> void:
	if not WeightFlag.on() or not drawer is ArenaRigs:
		return
	var pass_now: StreetWeight = StreetWeight.new()
	pass_now.host = drawer as ArenaRigs
	pass_now.arena = stage
	pass_now.process_priority = drawer.rigs.process_priority + 4
	drawer.add_child(pass_now)


static func takes(h: Fighter) -> bool:
	return h.alive() and (h.archetype in KINDS or NewFoes.is_kind(h.archetype))


func _process(_delta: float) -> void:
	for h: Fighter in _bodies.keys():
		if not h.alive() or not arena.hostiles.has(h):
			@warning_ignore("return_value_discarded")
			_bodies.erase(h)
	for h: Fighter in arena.hostiles:
		if takes(h):
			_carry(h)


func _carry(h: Fighter) -> void:
	var rig: CutRig = host.robots.rig_for(h.id)
	var card: Sprite2D = RobotDeaths.card_of(rig) if rig != null else null
	if card == null or not card.is_visible_in_tree() or card.texture == null:
		return
	if not _bodies.has(h):
		_bodies[h] = WeightedCard.new(&"machine")
	var d: PoseDrawing = PoseDrawing.of_sprite(card, h.pos * SimConst.PX_PER_M)
	var kind: PoseBeat.Kind = PoseBeat.Kind.REST
	var ahead: PoseDrawing = null
	if NewFoes.is_kind(h.archetype):
		var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
		d.stepping = d.cell.y <= 2 and card is NewFoeCard
		kind = foe_beat(brain)
		var row: int = foe_strike_row(brain, arena.tick)
		if row >= 0 and d.cell.y != NewFoeCard.ROW_HIT:
			ahead = d.other(Vector2i(d.cell.x, row))
	else:
		d.stepping = d.path.contains("walk")
		kind = _thug_beat(h)
		ahead = _thug_ahead(h, d)
	if arena.tick - h.hurt_tick < HIT_TICKS and h.hurt_tick >= 0 and ahead == null:
		kind = PoseBeat.Kind.HURT
	_bodies[h].step(card, d, arena.tick, kind, ahead)


## His hand sets out in two steps: from behind his back to the fold (StreetBeats.claw shows it on
## the last ticks, in profile), and from the fold to the reach.
func _thug_ahead(h: Fighter, d: PoseDrawing) -> PoseDrawing:
	if h.swing_left <= 0 or h.swing_left > 2 * PoseBeat.SET_OUT or not d.path.contains("attack"):
		return null
	if not StreetPerformance.showing(h, arena, "timing"):
		return d.other(Vector2i(d.cell.x, 2)) if h.swing_left <= PoseBeat.SET_OUT else null
	if h.swing_left <= PoseBeat.SET_OUT:
		return d.other(Vector2i(d.cell.x, 1))
	var folds: bool = StreetBeats.folds(h)
	return d.other(Vector2i(d.cell.x, StreetBeats.FOLD)) if folds else null


func _thug_beat(h: Fighter) -> PoseBeat.Kind:
	if h.swing_left > 0:
		return PoseBeat.Kind.TELL
	var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
	var age: int = StreetBeats.claw_age(h, mind.agent, arena.tick) if mind != null else -1
	if age < 0:
		return PoseBeat.Kind.REST
	return PoseBeat.Kind.STRIKE if age <= 1 else PoseBeat.Kind.SPENT


static func foe_beat(brain: NewFoeBrain) -> PoseBeat.Kind:
	if brain == null:
		return PoseBeat.Kind.REST
	match brain.pose:
		NewFoeBrain.TELL_A, NewFoeBrain.TELL_B:
			return PoseBeat.Kind.TELL
		NewFoeBrain.STRIKE_A, NewFoeBrain.STRIKE_B:
			return PoseBeat.Kind.STRIKE
		NewFoeBrain.RECOVER:
			return PoseBeat.Kind.SPENT
		NewFoeBrain.STAGGER:
			return PoseBeat.Kind.HURT
	return PoseBeat.Kind.REST


## The row a tell strikes in on its last ticks, or -1.
static func foe_strike_row(brain: NewFoeBrain, tick: int) -> int:
	if brain == null or brain.until - tick > PoseBeat.SET_OUT or brain.until <= tick:
		return -1
	match brain.pose:
		NewFoeBrain.TELL_A:
			return NewFoeCard.POSE_ROW[NewFoeBrain.STRIKE_A]
		NewFoeBrain.TELL_B:
			return NewFoeCard.POSE_ROW[NewFoeBrain.STRIKE_B]
	return -1
