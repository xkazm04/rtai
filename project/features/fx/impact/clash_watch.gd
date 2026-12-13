class_name ClashWatch
extends RefCounted
## n39 impact: names the earned contacts of a duel from the signals the duel already sends (view
## only, nothing written back). A parry is `perfect` when PerfectRead.at moved on that very blow
## (before Duel.parried went out); a perfect answer with no parry is a perfect roll (`slip`);
## StanceTally.finished is the counter-strike landing on a boss, a finisher on a street enemy.
## Under --duel-stack a boss answers a perfect parry himself (no knock-down, no finisher): the
## first hit Rivet lands in the window it earned is the `answer`. A perfect parry outside a boss
## duel is sized for a crowd (sized()).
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
const BREAK_BOSS: StringName = &"break_boss"
const BREAK_ROBOT: StringName = &"break_robot"
const BREAK_HUMAN: StringName = &"break_human"
const FINISHER_ROBOT: StringName = &"finisher_robot"
const FINISHER_HUMAN: StringName = &"finisher_human"

var arena: CombatArena
var _duel: Duel = null
var _tally: StanceTally = null
## The opening came from a perfect answer and its first hit has not landed yet (answers()).
var _owed: bool = false
var _earned_seen: int = -1000000
## The foe whose blow was last parried (StanceTally.parried comes before Duel.parried).
var _parried: Fighter = null
## The foe a perfect answer opened, while his opening lasts.
var _opened: Fighter = null
var _open_tick: int = 0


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
	if PerfectRead.own_answer(arena) and _fresh_earn():
		_slipped()  # a perfect roll the boss answers himself: no signal, the date moved


## The foe a perfect answer or a stance break opened, while the opening lasts (BossDefence.riposte,
## or the stance book's broken window: until he gets up or the counter-strike lands); null
## otherwise. The earning tick itself still counts.
func open_foe() -> Fighter:
	if _opened == null:
		return null
	var down: bool = PerfectRead.open(arena, _opened)
	if not _opened.alive() or not (down or arena.tick - _open_tick <= 2):
		_opened = null
		_owed = false
	return _opened


func _on_parried(at: Vector2, back: Vector2) -> void:
	var perfect: bool = _fresh_earn()
	if perfect:
		_open(_parried)
	clashed.emit(PERFECT if perfect else PARRY, at, back)


## The row a parry answers with: a perfect one outside a boss duel (the street's perfect window,
## or a boss's add) gets the crowd-sized answer.
func sized(kind: StringName) -> StringName:
	if kind != PERFECT:
		return kind
	var street: bool = _parried != null and _parried.kind != Fighter.Kind.BOSS
	return PERFECT_STREET if street or PerfectRead.defence(arena) == null else PERFECT


## True once per perfect opening, for the first hit Rivet lands on the foe it opened: the
## answering blow. Only where the boss answers a perfect parry himself; with the shared opening
## that hit is the finisher (StanceTally.finished: the counter-strike).
func answers(foe: Fighter) -> bool:
	if not _owed or foe == null or foe != open_foe() or not PerfectRead.own_answer(arena):
		return false
	_owed = false
	return true


## A perfect roll with no stance signal behind it (bind's poll): the ring off Rivet's heel.
func _slipped() -> void:
	var foe: Fighter = arena.boss
	if foe == null or not foe.alive():
		return
	_open(foe)
	clashed.emit(SLIP, arena.rivet.pos, arena.rivet.pos.direction_to(foe.pos))


func _on_broke(foe: Fighter) -> void:
	var from: Vector2 = arena.rivet.pos
	var dir: Vector2 = from.direction_to(foe.pos)
	var own: bool = PerfectRead.own_answer(arena)
	if not own and _fresh_earn():  # a perfect roll into the shared opening: no blades met
		_open(foe)
		clashed.emit(SLIP, from, dir)
	elif own or foe != _opened:  # an ordinary break (not the shared opening's own knock-down)
		if foe.kind == Fighter.Kind.BOSS:
			_open(foe)
			_owed = false  # a broken stance owes the finisher, not the answer
		clashed.emit(break_kind(foe), chest(foe), dir)


## A boss's contact point for a row that lifts from the feet: a big body's chest is higher than
## a row's fixed lift (Krump's counter-strike flare sat at his shins). Street bodies: their feet.
static func chest(foe: Fighter) -> Vector2:
	var up: float = foe.radius_m * BODY_UP if foe.kind == Fighter.Kind.BOSS else 0.0
	return foe.pos - Vector2(0.0, up)


## What a stance broken by ordinary parries and hits gives: the boss's is the duel's big beat when
## perfect answers are not in play; a street enemy's is small (the finisher is the big one).
static func break_kind(foe: Fighter) -> StringName:
	if foe.kind == Fighter.Kind.BOSS:
		return BREAK_BOSS
	return BREAK_ROBOT if foe.machine else BREAK_HUMAN


## Every caller but a plain stance break opens him by a perfect answer: the answer is owed.
func _open(foe: Fighter) -> void:
	_opened = foe
	_open_tick = arena.tick
	_owed = true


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
func _fresh_earn() -> bool:
	var at: int = PerfectRead.at(arena)
	if at <= _earned_seen:
		return false
	_earned_seen = at
	return true
