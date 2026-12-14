class_name FoeLabPilot
extends GauntletPilot
## A scripted Rivet for the lab. He walks to STAND_M of the nearest foe (a new kind first), aims
## at it and holds the trigger; `answer` is what he does about a new kind's tell:
## ignore = nothing; dodge = walks across the locked line; roll = rolls across it; guard = holds
## the guard up the whole fight; parry = raises it on the tick the blow arrives (--stance=on);
## parry-late = raises it a few ticks earlier, a plain (not perfect) parry.
## shoot_s > 0 holds his fire for that long after each kind's first tell (to film a clean tell).

const STAND_M: float = 5.5
## Bare-handed he walks in to this and mashes the claw every MASH_EVERY ticks.
const MELEE_M: float = 1.5
const MASH_EVERY: int = 5
const SIGHT_M: float = 14.0
## Ticks before a locked attack leaves that the dodge starts, and how long he keeps moving.
const REACT_TICKS: int = 4
const DODGE_TICKS: int = 34
## The parry is raised when the blow is this many ticks away (the window is 8; perfect is 4):
## parry is perfect, parry-late is a plain parry inside the window.
const PARRY_LEAD: int = 3
const LATE_LEAD: int = 6
## He walks until he is this far from where a canister will land.
const LEAVE_M: float = 3.4

var answer: String = "ignore"
## always | punish (only while the new kind is open: landed, staggered, reeling in) | never.
var fire: String = "always"
var _arena: CombatArena
var _actions: PlayerActions
var _first: bool = true
var _dodge_left: int = 0
var _side: Vector2 = Vector2.ZERO


func bind(_run: GauntletRun, session: ArenaSession) -> void:
	_arena = session.stage.arena
	_actions = session.actions


func sample(tick: int) -> TickInput:
	if _arena == null or not _arena.rivet.alive():
		return TickInput.new()
	var me: Vector2 = _arena.rivet.pos
	var foe: Fighter = _nearest(me)
	var buttons: int = _actions.draw_sidearm(0) if _first else 0
	_first = false
	if foe == null:
		return _input(buttons | _bit(&"sprint"), Vector2.RIGHT)
	var to: Vector2 = foe.pos - me
	buttons |= PlayerCommand.pack_aim(to.normalized(), _actions, to.length())
	var armed: bool = _arena.gun != null and _arena.rivet.weapon != &""
	var stand: float = STAND_M if armed else MELEE_M
	var move: Vector2 = to.normalized() if to.length() > stand else Vector2.ZERO
	var threat: Fighter = _urgent(foe)
	var brain: NewFoeBrain = NewFoes.brain_for(_arena, threat)
	var guard_up: bool = answer == "guard"
	if brain != null:
		var lead: int = LATE_LEAD if answer == "parry-late" else PARRY_LEAD
		guard_up = guard_up or (answer.begins_with("parry") and _blow_in(brain, threat, me) <= lead)
		move = _evade(brain, me, move)
		if answer == "roll" and _dodge_left == DODGE_TICKS - 1:
			buttons |= _bit(&"roll")
	if guard_up:
		buttons |= _bit(&"guard")
	elif _may_fire(brain) and (_dodge_left == 0 or answer == "dodge"):
		if armed and to.length() <= SIGHT_M:
			buttons |= _bit(&"fire")
		elif not armed and to.length() <= MELEE_M + 0.4 and tick % MASH_EVERY == 0:
			buttons |= _bit(&"melee")
	return _input(buttons, move)


func _may_fire(brain: NewFoeBrain) -> bool:
	if fire != "punish" or brain == null:
		return fire != "never"
	return brain.phase in [NewFoeBrain.P_RECOVER, NewFoeBrain.P_STAGGER, WinchBrain.P_RETRACT]


## The dodge and roll answers: across the locked line once the attack is about to leave.
func _evade(brain: NewFoeBrain, me: Vector2, move: Vector2) -> Vector2:
	if answer not in ["dodge", "roll"]:
		return move
	var locked: bool = brain.attacking() and brain.pose == NewFoeBrain.TELL_A
	locked = locked and brain.until - _arena.tick <= brain.row.ticks("lock_s") + REACT_TICKS
	var close: bool = brain.pose == NewFoeBrain.TELL_B and not _reeling(brain)
	var lobber: LobberBrain = brain as LobberBrain
	if lobber != null:  # the answer to a canister: walk straight off its landing spot
		var flying: bool = lobber.shell_lands >= 0 and not lobber.shell_back
		if flying and lobber.shell_to.distance_to(me) < LEAVE_M:
			var away: Vector2 = me - lobber.shell_to
			return away.normalized() if away.length() > 0.05 else brain.aim.orthogonal()
		locked = false
	if _dodge_left == 0 and (locked or close):
		_dodge_left = DODGE_TICKS
		_side = brain.aim.orthogonal() if locked else brain.aim
		if locked and absf((me + _side * 2.0).y) > absf((me - _side * 2.0).y):
			_side = -_side  # toward the middle of the street, never into a wall
	if _dodge_left > 0:
		_dodge_left -= 1
		return _side
	return move


func _reeling(brain: NewFoeBrain) -> bool:
	return brain is WinchBrain and brain.phase == WinchBrain.P_REEL


## Ticks until `brain`'s blow reaches Rivet (a large number when none is on its way).
func _blow_in(brain: NewFoeBrain, foe: Fighter, me: Vector2) -> int:
	var pounce: PouncerBrain = brain as PouncerBrain
	if pounce != null and brain.phase == PouncerBrain.P_LEAP:
		var gap: float = (
			foe.pos.distance_to(me) - brain.row.num("contact_m") - _arena.rivet.radius_m
		)
		return ceili(gap / (brain.row.num("leap_mps") * SimClock.TICK_DT))
	var winch: WinchBrain = brain as WinchBrain
	if winch != null and brain.phase == WinchBrain.P_THROW:
		var gap: float = (
			winch.hook_at.distance_to(me) - brain.row.num("hook_r_m") - _arena.rivet.radius_m
		)
		return ceili(gap / (brain.row.num("hook_mps") * SimClock.TICK_DT))
	var snapper: SnapperBrain = brain as SnapperBrain
	if snapper != null and snapper.jaw_out and not snapper.holding:
		var gap: float = snapper.jaw_at.distance_to(me) - brain.row.num("bite_r_m")
		return ceili((gap - _arena.rivet.radius_m) / (brain.row.num("jaw_mps") * SimClock.TICK_DT))
	var lobber: LobberBrain = brain as LobberBrain
	if lobber != null and lobber.shell_lands >= 0 and not lobber.shell_back:
		return lobber.shell_lands - _arena.tick
	if brain.pose == NewFoeBrain.TELL_B and not _reeling(brain):
		return brain.until - _arena.tick
	return 1000


## The new kind whose first attack is due soonest (the one to answer now); `foe` when none is.
func _urgent(foe: Fighter) -> Fighter:
	var best: Fighter = foe
	var soonest: int = 1 << 30
	for h: Fighter in _arena.hostiles:
		var brain: NewFoeBrain = NewFoes.brain_for(_arena, h) if h.alive() else null
		if brain != null and brain.lands_at >= _arena.tick and brain.lands_at < soonest:
			soonest = brain.lands_at
			best = h
	return best


func _nearest(me: Vector2) -> Fighter:
	var best: Fighter = null
	var score: float = INF
	for h: Fighter in _arena.hostiles:
		if not h.alive():
			continue
		var d: float = me.distance_to(h.pos) - (100.0 if NewFoes.is_kind(h.archetype) else 0.0)
		if d < score:
			score = d
			best = h
	return best


func _bit(action: StringName) -> int:
	var bit: int = _actions.bit(action)
	return 1 << bit if bit >= 0 else 0


func _input(buttons: int, move: Vector2) -> TickInput:
	return TickInput.new(
		buttons, roundi(move.x * TickInput.AXIS_MAX), roundi(move.y * TickInput.AXIS_MAX)
	)
