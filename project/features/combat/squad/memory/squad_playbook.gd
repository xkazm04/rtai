class_name SquadPlaybook
extends RefCounted
## n43 `--hunters-plans` (needs `--hunters-n43`; null when off): which of the squad's own tactics
## it fights with, picked from how he plays (SquadHabits). Every plan is one of the things the
## squad could already do, held on to:
##   RING     no habit: the slots round him, as before
##   BEHIND   he turtles: the slots split into two groups on opposite sides of him, so whichever
##            way he turns the guard somebody is at his back; two gunmen run there (SquadTurtle)
##   FLUSH    he camps: the same, one group on the side his cover leaves open
##   CUT_OFF  he kites: the same, one group where he is running to, the other behind
##   GIVE     he rushes: the gunman he runs at gives ground, his mates stay where they were
## A plan never changes how many may attack, how hard or how often: the tokens are EnemySquad's.
## It is told: one man turns to the others and calls it (SquadCall), with a word over his head
## (SquadShout). It ends when the habit does.

const FLAG: String = "--hunters-plans"
const RING: StringName = &"ring"
const BEHIND: StringName = &"behind"
const FLUSH: StringName = &"flush"
const CUT_OFF: StringName = &"cut_off"
const GIVE: StringName = &"give"
const ANSWERS: Dictionary[StringName, StringName] = {
	SquadHabits.NONE: RING,
	SquadHabits.TURTLE: BEHIND,
	SquadHabits.CAMP: FLUSH,
	SquadHabits.KITE: CUT_OFF,
	SquadHabits.RUSH: GIVE,
}
## The same plans in the conductor's words (squad_conductor.json): it says when, this says which.
const BRIEFS: Dictionary[StringName, StringName] = {
	RING: &"press", BEHIND: &"cage", FLUSH: &"flush", CUT_OFF: &"cut_off", GIVE: &"meet"
}
## A plan stands at least this long: an order every second is no order.
const HOLD_TICKS: int = 4 * SimClock.TICK_RATE
const MIN_MEN: int = 2
## An order waits this long for a man who is not attacking; then whoever is not mid-swing calls.
const CALL_WAIT: int = 45
## How much further off the hunted gunman wants to be, and within what reach he is hunted.
const GIVE_K: float = 1.6
const HUNTED_M: float = 9.0
## Half widths of the two arcs he is held between: the far one (his back, his open side, ahead of
## his run) and the one opposite.
const AHEAD_RAD: float = 1.2
const TAIL_RAD: float = 0.7
const RUN_FADE: float = 30.0
const RUN_MPS: float = 0.6

var habits: SquadHabits = SquadHabits.new()
var call: SquadCall = SquadCall.new()
## The squad's one line at a time: the memory's, which says what it lost and found (`shipped`).
var shout: SquadShout = SquadShout.new()
var standoff: SquadStandoff = SquadStandoff.new()
var plan: StringName = RING
var since: int = 0
var changes: int = 0
## Ticks each plan stood while the squad saw him (the gauge and the run's result read it).
var ticks: Dictionary[StringName, int] = {}
var _uncalled: bool = false
var _run: Vector2 = Vector2.ZERO
## The bearing of his back when BEHIND was called, and the open side found last (NAN: none).
var _back: float = NAN
var _side: float = NAN


## The plans over what `knows` holds; null with either flag off.
static func shipped(knows: SquadMemory) -> SquadPlaybook:
	if knows == null or not LaunchArgs.on(FLAG):
		return null
	var book: SquadPlaybook = SquadPlaybook.new()
	book.shout = knows.shout
	return book


## Once per tick from SquadTactics.plan, on what the squad knows.
func note(arena: CombatArena, pit: EnemyPit, knows: SquadMemory) -> void:
	_brief(pit)
	if _uncalled:
		_call(pit)
	standoff.note(arena, pit, knows.blind)
	if knows.blind > 0:
		habits.missed()
		return
	ticks[plan] = ticks.get(plan, 0) + 1
	_run += (pit.rivet_vel - _run) / RUN_FADE
	@warning_ignore("return_value_discarded")
	habits.note(arena, pit)
	var next: StringName = ANSWERS[habits.now]
	var men: int = 0
	for e: EnemyAgent in pit.agents:
		men += int(e.arch.speed_mps > 0.0)
	if men < MIN_MEN:
		next = RING
	if next == plan or (plan != RING and pit.tick - since < HOLD_TICKS):
		return
	plan = next
	since = pit.tick
	_back = (-arena.rivet.facing).angle()
	_side = NAN
	changes += 1
	_uncalled = SquadShout.PLANS.has(plan)


## With --conductor-n43: the plan by its name there, and whoever ran round him strikes second.
func _brief(pit: EnemyPit) -> void:
	if pit.conductor == null:
		return
	var hints: Dictionary[int, SquadConductor.Part] = {}
	if pit.tactics.n40 != null:
		for id: int in pit.tactics.n40.turtle.runs:
			hints[id] = SquadConductor.Part.FOLLOW
	pit.conductor.set_plan(BRIEFS[plan], hints)


## The order: a man who is not attacking turns to the others and calls it.
func _call(pit: EnemyPit) -> void:
	var who: Array[EnemyAgent] = []
	var mid: Vector2 = Vector2.ZERO
	for e: EnemyAgent in pit.agents:
		mid += e.pos / pit.agents.size()
		var free: bool = e.state != EnemyAgent.State.WINDUP and e.state != EnemyAgent.State.PANIC
		free = free and (not e.token or pit.tick - since > CALL_WAIT)
		if free and e.sees and SquadShout.talks(e):
			who.append(e)
	if who.is_empty():
		return
	_uncalled = false
	call.give(who, pit.rivet_pos, mid, pit.tick)
	shout.say(call.caller, SquadShout.PLANS[plan], pit.tick, true)
	Log.info("squad", "plan %s at tick %d (he plays %s)" % [plan, pit.tick, habits.now])


## True while two men at a time run round him: behind his guard, past his cover, ahead of him.
func goes_round() -> bool:
	return plan == BEHIND or aims()


## True when that run has a bearing of its own (run_to), not the back of a raised guard.
func aims() -> bool:
	return plan == FLUSH or (plan == CUT_OFF and _run.length() >= RUN_MPS)


## The bearing from him the runners make for (NAN: there is none).
func run_to(pit: EnemyPit, map: GuardRouteMap, ring_m: float) -> float:
	if plan == CUT_OFF:
		return _run.angle()
	_side = open_side(pit, map, ring_m)
	return _side


## The middle of the far group's arc under the plan that stands (NAN: no such plan).
func far_side() -> float:
	match plan:
		BEHIND:
			return _back
		FLUSH:
			return _side
		CUT_OFF:
			return _run.angle() if _run.length() >= RUN_MPS else NAN
	return NAN


## The ring a gunman holds, given the one his own brain asked for.
func ring(e: EnemyAgent, asked: float, pit: EnemyPit) -> float:
	if plan != GIVE or e.melee() or e.pos.distance_to(pit.rivet_pos) > HUNTED_M:
		return asked
	return asked * GIVE_K if SquadPick.hunted(e, pit) else asked


static func narrowed(
	pit: EnemyPit, open: PackedFloat32Array, members: Array[EnemyAgent]
) -> PackedFloat32Array:
	var play: SquadPlaybook = pit.tactics.playbook if pit.tactics != null else null
	return play.bearings(open, members.size()) if play != null else open


## The open bearings round him the slots may use: under a plan with a far side only the two arcs
## there and opposite, when that leaves enough for `men`.
func bearings(open: PackedFloat32Array, men: int) -> PackedFloat32Array:
	var far: float = far_side()
	if is_nan(far):
		return open
	var out: PackedFloat32Array = PackedFloat32Array()
	for a: float in open:
		var off: float = absf(angle_difference(a, far))
		if off <= AHEAD_RAD or off >= PI - TAIL_RAD:
			@warning_ignore("return_value_discarded")
			out.append(a)
	return out if out.size() >= men else open


## The bearing from him that his cover leaves open: a clear line at `ring` metres, as far round
## from where the squad stands as there is. NAN: he has the whole street shut.
func open_side(pit: EnemyPit, map: GuardRouteMap, ring_m: float) -> float:
	var mid: Vector2 = Vector2.ZERO
	for e: EnemyAgent in pit.agents:
		mid += pit.rivet_pos.direction_to(e.pos)
	var best: float = NAN
	var best_off: float = 0.0
	for i: int in SquadSlots.DIRS:
		var a: float = TAU * i / SquadSlots.DIRS
		var at: Vector2 = pit.rivet_pos + Vector2.from_angle(a) * ring_m
		if not pit.bounds.has_point(at) or not map.clear_line(at, pit.rivet_pos):
			continue
		var off: float = absf(angle_difference(a, mid.angle()))
		if off > best_off:
			best = a
			best_off = off
	return best


func counts() -> Dictionary:
	return {"plan_changes": changes, "plan_ticks": ticks.duplicate(), "standoffs": standoff.calls}
