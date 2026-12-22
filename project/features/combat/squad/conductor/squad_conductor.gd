class_name SquadConductor
extends RefCounted
## n43 (`--conductor-n43`): says WHEN a squad's attacks may arrive. Before, a token said only how
## many: two blows could land four ticks apart from two sides, and a parry bought nothing because
## the next blow was already on its way. Now attacks come as a phrase: a gun pins, one attacker
## commits, the next lands a beat later from another side, then nothing lands for a rest. A timed
## parry breaks the phrase: what is still being wound up is called off, the ring steps back and
## Rivet has `earned` ticks; a perfect dodge breaks it too, for `dodged` ticks and no step back.
## Gunfire is not in the phrase; it only falls silent after a parry. With n44's `--turns-n44` the
## robot gunner's cannon comes on top of the phrase's parts, on a beat of its own (may_add).
##
## For a tactics layer: `set_plan` names a plan of squad_conductor.json and may hint who opens,
## follows or pins. The plan decides who and from where, the conductor when; a hint that cannot
## be met (dead, out of reach) is passed over, so a plan never stalls a fight. Lives on `EnemyPit`.

enum Phase { OPEN, PIN, COMMIT, REST, EARNED }
## What a member is to the phrase: FREE = a gun, outside it; WAIT = an attacker not cast.
enum Part { FREE, PIN, LEAD, FOLLOW, WAIT }

const FLAG: String = "--conductor-n43"
const HEAVY: Array[StringName] = [&"rocket", &"war_cannon", &"lob"]
const LEAPS: Array[StringName] = [&"pounce", &"hook", &"snap"]

var rules: ConductorRules = ConductorRules.shipped()
var phase: Phase = Phase.OPEN
var since: int = 0  # the tick the phase began
var broke_at: int = -100000  # his last parry
var gap_until: int = 0  # what he earned: not even a blow he walks into lands before this
## No commit lands before this tick (the rest after a phrase, or what a parry earned).
var free_from: int = 0
var parts: int = 0  # how many attacks this phrase holds
var calendar: ConductorCalendar = ConductorCalendar.new()
var phrases: int = 0
var broken: int = 0
var _plan: StringName = ConductorRules.PRESS
var _hints: Dictionary[int, Part] = {}
var _cast: ConductorCast = ConductorCast.new()
var _pinner: int = -1
var _parries: int = 0
var _tick: int = 0
var _added: int = 0  # n44: the attack a salvo brings to its phrase, over and above its size


## Null when the flag is off.
static func shipped() -> SquadConductor:
	return SquadConductor.new() if LaunchArgs.on(FLAG) else null


## The plan from now on. `hints`: member id -> Part (LEAD, FOLLOW or PIN) for whoever the tactic
## wants there; the others are cast by the plan's row. An unknown name keeps the plan in force.
func set_plan(named: StringName, hints: Dictionary[int, Part] = {}) -> void:
	if not rules.plans.has(named):
		Log.warn("conductor", "unknown plan %s" % named)
		return
	_plan = named
	_hints = hints


func plan() -> StringName:
	return _plan


func row() -> ConductorRules.Plan:
	return rules.plans[_plan]


func hint(id: int) -> Part:
	return _hints.get(id, Part.FREE)


## What `e` is to the phrase now.
func part_of(e: EnemyAgent) -> Part:
	if e.id == _pinner:
		return Part.PIN
	if not commits(e):
		return Part.FREE
	var at: int = _cast.index(e.id)
	if at < 0 and not calendar.has(e.id):
		return Part.WAIT
	return Part.LEAD if at == 0 else Part.FOLLOW


## True for an attacker that keeps to the waiting ring: no part, or the one before it has not begun.
func holds_back(e: EnemyAgent) -> bool:
	return commits(e) and not calendar.has(e.id) and not _cast.on_cue(e.id)


## True for a member whose attack Rivet has to answer by itself (not a burst of small rounds).
static func commits(e: EnemyAgent) -> bool:
	return e.melee() or e.arch.weapon.id in HEAVY


## For `ticks` after his parry: the ring recoils, the guns are silent.
func earned(tick: int, ticks: int) -> bool:
	return tick - broke_at < ticks


func hushed(tick: int) -> bool:
	return earned(tick, rules.hush)


## Once a tick, before tokens are given out. `ready`: the members free to attack this tick.
func step(arena: CombatArena, ready: Array[EnemyAgent]) -> void:
	_tick = arena.tick
	calendar.sync(arena)
	var pit: EnemyPit = arena.squad_ai.pit
	var parries: int = ConductorCheck.parried(arena)
	if parries > _parries:
		broke_at = _tick
		_break(arena, rules.earned)
	elif calendar.slipped:
		_break(arena, rules.dodged)
	_parries = parries
	if phase == Phase.REST or phase == Phase.EARNED:
		if _tick < free_from - rules.cue or hushed(_tick):  # the next steps up while the rest runs
			return
		_enter(Phase.OPEN)
	_fill(pit, ConductorCheck.able(arena, ready))
	if phase == Phase.PIN and (_tick - since >= rules.pin or _cast.pinned(pit, _pinner, since)):
		_enter(Phase.COMMIT)
	if phase == Phase.COMMIT and _cast.spent(self, _tick):
		phrases += 1
		_added = 0
		_cast.clear()
		free_from = calendar.closes(rules.rest) + rules.rest
		_enter(Phase.REST)


## True when `e` may hold an attack token now.
func admits(e: EnemyAgent) -> bool:
	if not commits(e):
		return not hushed(_tick)
	return _cast.waits(e.id)


## True when a member that holds a token may keep it: a blow under way ends, a silenced gun stops.
func keeps(e: EnemyAgent, attacking: bool) -> bool:
	return admits(e) or (attacking and commits(e))


## The start gate of an attacker's own step: a tell of `told` ticks, then `flight` in the air.
static func starts(arena: CombatArena, e: EnemyAgent, told: int, flight: int = 0) -> bool:
	var c: SquadConductor = arena.squad_ai.pit.conductor if arena.squad_ai != null else null
	return c == null or c.may_commit(e, arena.tick, arena.tick + told + flight, told)


## The same for a shell or a rocket: its tell, then its flight to where Rivet stands now.
static func launches(arena: CombatArena, e: EnemyAgent) -> bool:
	var speed: float = maxf(1.0, e.arch.weapon.speed_mps)
	var flight: int = ceili(
		e.pos.distance_to(SquadMemory.target(arena)) / speed * SimClock.TICK_RATE
	)
	return starts(arena, e, e.arch.telegraph_ticks, flight)


## The one question before a tell: may `e` start an attack that reaches Rivet at `lands`? True
## books it. `told`: the ticks its body winds up (-1: all the way to the blow).
func may_commit(e: EnemyAgent, tick: int, lands: int, told: int = -1) -> bool:
	if phase != Phase.COMMIT or not _cast.waits(e.id):
		return false
	_cast.asks(e.id, tick)
	if lands < free_from or not calendar.clear(e.id, lands, rules.beat):
		return false
	calendar.book(e.id, lands, tick + told if told >= 0 else lands)
	_cast.begun(e.id, tick)
	return true


## The same for a blow Rivet asked for by walking up (a rake, a punch, a swat): no part needed,
## only a beat of its own and not in the gap a parry earned.
func may_answer(e: EnemyAgent, lands: int) -> bool:
	if lands < gap_until:
		return false
	return calendar.clear(e.id, lands, rules.beat)


## n44: a salvo on top of the phrase's parts. It has a beat of its own on both sides, it never
## lands in the rest after a phrase, and one that lands in the phrase counts for where that rest
## begins. For the time it takes, the phrase holds one attack more, if somebody is free to make it.
## `span`: the ticks from its first shell to its last.
func may_add(e: EnemyAgent, lands: int, told: int, span: int) -> bool:
	var tail: int = ConductorShells.tail(span, rules.beat)
	if hushed(_tick) or lands < free_from or not calendar.clear(e.id, lands, rules.beat, tail):
		return false
	calendar.book(e.id, lands, _tick + told, tail, span)
	_added = 1
	return true


## That salvo was broken off by no parry: if it was the last of the phrase, the rest begins with
## the blow before it.
func call_off(e: EnemyAgent) -> void:
	calendar.drop(e.id)
	if phase == Phase.REST:
		free_from = mini(free_from, calendar.closes(rules.rest) + rules.rest)


func _enter(next: Phase) -> void:
	phase = next
	since = _tick


func _fill(pit: EnemyPit, ready: Array[EnemyAgent]) -> void:
	_cast.drop_late(_tick, phase == Phase.COMMIT, self, pit.rivet_pos)
	var attackers: int = 0
	for e: EnemyAgent in pit.agents:
		attackers += int(e.alive() and commits(e))
	parts = rules.size(attackers)
	parts = mini(parts + _added, maxi(parts, attackers))
	_cast.take(parts - _cast.size(), ready, pit, self)
	if phase == Phase.OPEN and _cast.size() > 0:
		_pinner = ConductorCast.pinner(ready, pit, self)
		_enter(Phase.PIN)
	elif phase == Phase.COMMIT and _cast.size() == 0:
		_enter(Phase.OPEN)


func _break(arena: CombatArena, gap: int) -> void:
	broken += 1
	_added = 0
	_enter(Phase.EARNED)
	gap_until = _tick + gap
	free_from = gap_until
	_cast.clear()
	_pinner = -1
	for h: Fighter in arena.hostiles:
		if calendar.has(h.id) and ConductorCheck.off(arena, h):
			calendar.drop(h.id)
