class_name ClashWatch
extends RefCounted
## n39 impact: names the earned contacts of a duel from the signals the duel already sends (view
## only, nothing written back). A parry is `perfect` when PerfectRead.at moved on that very blow
## (before Duel.parried went out); a perfect answer with no parry is a perfect roll (`slip`);
## StanceTally.finished is the counter-strike landing on a boss, a finisher on a street enemy.
## Under --duel-stack a boss answers a perfect parry himself (no knock-down, no finisher): the
## first hit Rivet lands in the window it earned is the `answer`.
## The duel can be made after the view (BossDefence.enrol at the boss's mount), so bind() is
## called every frame and connects once per duel and per tally.

signal clashed(kind: StringName, at: Vector2, dir: Vector2)

const PARRY: StringName = &"parry"
const PERFECT: StringName = &"perfect"
## A perfect parry of a street enemy: the same answer sized and budgeted for a crowd.
const PERFECT_STREET: StringName = &"perfect_street"
const ANSWER: StringName = &"answer"
const SLIP: StringName = &"slip"
const RIPOSTE: StringName = &"riposte"
const OPENING: StringName = &"opening"
## How far up a boss's body (in radii) his rows lift on top of their own lift_m.
const BODY_UP: float = 0.6
## Rivet's card as drawn (m; about 2.3 m tall in the street view, 2.8 in the boss pitch): its
## middle above his feet and its half extents plus a margin. A parry's flare sits on its edge
## toward the attacker (guard_edge), not on his chest.
const RIVET_MID_M: float = 1.15
const RIVET_EDGE_M: Vector2 = Vector2(0.9, 1.5)
## The half extents of the card itself (no margin): on_rivet.
const RIVET_HALF_M: Vector2 = Vector2(0.6, 1.3)
const BREAK_BOSS: StringName = &"break_boss"
const BREAK_ROBOT: StringName = &"break_robot"
const BREAK_HUMAN: StringName = &"break_human"
const FINISHER_ROBOT: StringName = &"finisher_robot"
const FINISHER_HUMAN: StringName = &"finisher_human"

var arena: CombatArena
var _duel: Duel = null
var _tally: StanceTally = null
var _perfect_seen: int = PerfectRead.NEVER
## The foe whose blow was last parried (StanceTally.parried comes before Duel.parried).
var _parried: Fighter = null
## The foe a perfect answer opened, while his opening lasts.
var _opened: Fighter = null
var _open_tick: int = 0
## The opening came from a perfect answer and its first hit has not landed yet (answers()).
var _owed: bool = false


func _init(p_arena: CombatArena) -> void:
	arena = p_arena


## Connects to the arena's duel and its tally when either is new. Cheap: two identity checks.
func bind() -> void:
	var duel: Duel = arena.duel
	if duel == null:
		return
	if duel != _duel:
		_duel = duel
		@warning_ignore("return_value_discarded")
		duel.parried.connect(_on_parried)
	var tally: StanceTally = duel.stance.tally if duel.stance != null else null
	if tally != null and tally != _tally:
		_tally = tally
		@warning_ignore_start("return_value_discarded")
		tally.parried.connect(func(foe: Fighter) -> void: _parried = foe)
		tally.broke.connect(_on_broke)
		tally.finished.connect(_on_finished)
		@warning_ignore_restore("return_value_discarded")
	if PerfectRead.own_answer(arena) and _fresh_perfect():
		_slipped()  # a perfect roll the boss answers himself: no signal, the date moved


## The foe a perfect answer or a stance break opened, while the opening lasts (BossDefence.riposte,
## or the stance book's broken window: until he gets up or the counter-strike lands); null
## otherwise. The earning tick itself still counts.
func open_foe() -> Fighter:
	if _opened == null:
		return null
	var open: bool = PerfectRead.open(arena, _opened) or arena.tick - _open_tick <= 2
	if not (_opened.alive() and open):
		_opened = null
		_owed = false
	return _opened


## True once per perfect opening, for the first hit Rivet lands on the foe it opened: the
## answering blow. Only where the boss answers a perfect parry himself; with the shared opening
## that hit is the finisher (StanceTally.finished: the counter-strike).
func answers(foe: Fighter) -> bool:
	if not _owed or foe == null or foe != open_foe() or not PerfectRead.own_answer(arena):
		return false
	_owed = false
	return true


func _on_parried(at: Vector2, back: Vector2) -> void:
	var perfect: bool = _fresh_perfect()
	var street: bool = _parried != null and _parried.kind != Fighter.Kind.BOSS
	if perfect and not street:
		_open(_parried, true)
	clashed.emit((PERFECT_STREET if street else PERFECT) if perfect else PARRY, at, back)
	_parried = null


## A perfect roll with no stance signal behind it (bind's poll): the ring off Rivet's heel.
func _slipped() -> void:
	var foe: Fighter = arena.boss
	if foe == null or not foe.alive():
		return
	_open(foe, true)
	clashed.emit(SLIP, arena.rivet.pos, arena.rivet.pos.direction_to(foe.pos))


func _on_broke(foe: Fighter) -> void:
	var from: Vector2 = arena.rivet.pos
	var dir: Vector2 = from.direction_to(foe.pos)
	var own: bool = PerfectRead.own_answer(arena)
	if not own and _fresh_perfect():  # a perfect roll into the shared opening: no blades met
		_open(foe, true)
		clashed.emit(SLIP, from, dir)
	elif own or foe != _opened:  # an ordinary break (not the shared opening's own knock-down)
		if foe.kind == Fighter.Kind.BOSS:
			_open(foe, false)
		clashed.emit(break_kind(foe), chest(foe), dir)


## A boss's contact point for a row that lifts from the feet: a big body's chest is higher than
## a row's fixed lift (Krump's counter-strike flare sat at his shins). Street bodies: their feet.
static func chest(foe: Fighter) -> Vector2:
	var up: float = foe.radius_m * BODY_UP if foe.kind == Fighter.Kind.BOSS else 0.0
	return foe.pos - Vector2(0.0, up)


## Where a parry's flare is drawn: the edge of Rivet's card toward the attacker (`toward`, unit).
## The guard point itself is a ground point half a body from his feet: lifted to chest height
## it is ON his card whenever the attacker stands north of him in the tilted view.
static func guard_edge(rivet: Fighter, toward: Vector2) -> Vector2:
	return rivet.pos - Vector2(0.0, RIVET_MID_M) + toward * RIVET_EDGE_M


## True when `point` (m, as drawn) lies on Rivet's card: a mark that is not his own does not
## belong there (a wreck he is standing on shorts under his boots, not on his chest).
static func on_rivet(rivet: Fighter, point: Vector2) -> bool:
	var off: Vector2 = (point - rivet.pos + Vector2(0.0, RIVET_MID_M)).abs()
	return off.x < RIVET_HALF_M.x and off.y < RIVET_HALF_M.y


## The contact is met at Rivet's guard (a parry of any timing): its flare goes to guard_edge.
static func at_guard(kind: StringName) -> bool:
	return kind in [PARRY, PERFECT, PERFECT_STREET]


## What a stance broken by ordinary parries and hits gives: the boss's is the duel's big beat when
## perfect answers are not in play; a street enemy's is small (the finisher is the big one).
static func break_kind(foe: Fighter) -> StringName:
	if foe.kind == Fighter.Kind.BOSS:
		return BREAK_BOSS
	return BREAK_ROBOT if foe.machine else BREAK_HUMAN


func _open(foe: Fighter, perfect: bool) -> void:
	_opened = foe
	_open_tick = arena.tick
	_owed = perfect


func _on_finished(foe: Fighter, at: Vector2) -> void:
	_opened = null
	_owed = false
	var dir: Vector2 = arena.rivet.pos.direction_to(foe.pos)
	var where: Vector2 = chest(foe) if foe.kind == Fighter.Kind.BOSS else at
	clashed.emit(finish_kind(foe), where, dir if dir != Vector2.ZERO else Vector2.RIGHT)


## A boss's opening answered is the counter-strike (the long held frame). A street finisher can
## chain every few ticks, so it gets a shorter answer inside the camera's own caps: sparks and
## plating off a robot, a flare and a ring only off a human (humans bleed, they do not spark).
static func finish_kind(foe: Fighter) -> StringName:
	if foe.kind == Fighter.Kind.BOSS:
		return RIPOSTE
	return FINISHER_ROBOT if foe.machine else FINISHER_HUMAN


## True once per perfect answer: PerfectRead's date moved since the last one seen.
func _fresh_perfect() -> bool:
	var at: int = PerfectRead.at(arena)
	if at <= _perfect_seen:
		return false
	_perfect_seen = at
	return true
