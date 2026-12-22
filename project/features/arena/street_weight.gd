class_name StreetWeight
extends Node
## n43 weight (render only, --weight-n43): the street's machines carry their limbs from one
## drawing to the next (PoseCarry): the thug's hand travels the swing it used to jump, and the
## winch, the lobber, the snapper, the pouncer, the door carrier and the pile driver load and let
## go as one body. The last pass over
## their cards, after the acting pass; a dead machine keeps its last drawing as it was painted.

const THUG: StringName = &"robot_thug"
const DOOR: StringName = &"shield_robot"
const WALKER: StringName = &"war_machine"
const KINDS: Array[StringName] = [THUG, DOOR, WALKER]
## The row each drives home in: the door's lunge, the walker's shot and its stomp.
const LUNGE_ROW: int = 2
const SHOT_ROW: int = 2
const STOMP_ROW: int = 1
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
			_bodies[h].let_go()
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
		_bodies[h].tips = true
	var d: PoseDrawing = PoseDrawing.of_sprite(card, h.pos * SimConst.PX_PER_M)
	var kind: PoseBeat.Kind = PoseBeat.Kind.REST
	var ahead: PoseDrawing = null
	if NewFoes.is_kind(h.archetype):
		var brain: NewFoeBrain = NewFoes.brain_for(arena, h)
		d.stepping = d.cell.y <= 2 and card is NewFoeCard
		kind = foe_beat(brain)
		if brain != null and d.cell.y != NewFoeCard.ROW_HIT:
			ahead = d.blow(foe_strike_row(brain), brain.until - arena.tick)
	else:
		d.stepping = d.path.contains("walk")
		var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
		if h.archetype == THUG:
			kind = _thug_beat(h, mind)
			ahead = _thug_ahead(h, d)
		elif mind != null and not d.stepping:
			kind = (
				door_beat(h, mind) if h.archetype == DOOR else walker_beat(mind.agent, arena.tick)
			)
			if h.archetype == DOOR:
				ahead = d.blow(LUNGE_ROW, h.swing_left)
			elif mind.agent.state == EnemyAgent.State.WINDUP:
				ahead = d.blow(walker_row(mind), mind.agent.timer)
	if arena.tick - h.hurt_tick < HIT_TICKS and h.hurt_tick >= 0 and ahead == null:
		kind = PoseBeat.Kind.HURT
	_bodies[h].step(card, d, arena.tick, kind, ahead)


## His hand sets out in two steps: from behind his back to the fold (StreetBeats.claw shows it on
## the last ticks, in profile), and from the fold to the reach.
func _thug_ahead(h: Fighter, d: PoseDrawing) -> PoseDrawing:
	if not d.path.contains("attack"):
		return null
	if not StreetPerformance.showing(h, arena, "timing"):
		return d.blow(2, h.swing_left)
	if h.swing_left > PoseBeat.SET_OUT and StreetBeats.folds(h):
		return d.blow(StreetBeats.FOLD, h.swing_left - PoseBeat.SET_OUT)
	return d.blow(1, h.swing_left)


func _thug_beat(h: Fighter, mind: SquadMind) -> PoseBeat.Kind:
	if h.swing_left > 0:
		return PoseBeat.Kind.TELL
	var age: int = StreetBeats.claw_age(h, mind.agent, arena.tick) if mind != null else -1
	if age < 0:
		return PoseBeat.Kind.REST
	return PoseBeat.Kind.STRIKE if age <= 1 else PoseBeat.Kind.SPENT


static func door_beat(h: Fighter, mind: SquadMind) -> PoseBeat.Kind:
	if mind.shield != null and mind.shield.lunge_left > 0:
		return PoseBeat.Kind.STRIKE
	return PoseBeat.Kind.TELL if h.swing_left > 0 else PoseBeat.Kind.SPENT


static func walker_beat(e: EnemyAgent, tick: int) -> PoseBeat.Kind:
	if e.state == EnemyAgent.State.WINDUP:
		return PoseBeat.Kind.TELL
	return PoseBeat.Kind.STRIKE if tick - e.shot_tick <= 1 else PoseBeat.Kind.SPENT


static func walker_row(mind: SquadMind) -> int:
	var stomps: bool = (
		mind.walker != null and mind.walker.attack != null and mind.walker.attack.melee
	)
	return STOMP_ROW if stomps else SHOT_ROW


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


## The row a tell strikes in, or -1.
static func foe_strike_row(brain: NewFoeBrain) -> int:
	match brain.pose:
		NewFoeBrain.TELL_A:
			return NewFoeCard.POSE_ROW[NewFoeBrain.STRIKE_A]
		NewFoeBrain.TELL_B:
			return NewFoeCard.POSE_ROW[NewFoeBrain.STRIKE_B]
	return -1
