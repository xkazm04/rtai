class_name ClashWatch
extends RefCounted
## n39 impact: names the earned contacts of a duel from the signals the duel already sends (view
## only, nothing written back). A parry is `perfect` when the boss's defence earned an opening on
## that very blow (BossDefence.earned moved before Duel.parried went out); an opening earned with
## no parry is a perfect roll (`slip`); StanceTally.finished is the counter-strike landing on a
## boss, a finisher on a street enemy.
## The duel can be made after the view (BossDefence.enrol at the boss's mount), so bind() is
## called every frame and connects once per duel and per tally.

signal clashed(kind: StringName, at: Vector2, dir: Vector2)

const PARRY: StringName = &"parry"
const PERFECT: StringName = &"perfect"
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
var _earned_seen: int = -1000000
## The foe whose blow was last parried (StanceTally.parried comes before Duel.parried).
var _parried: Fighter = null
## The foe a perfect answer opened, while his opening lasts.
var _opened: Fighter = null
var _open_tick: int = 0
## n39 rivet: the guard's perfect parries already answered (PerfectTiming.landed).
var _landed: int = 0


func _init(p_arena: CombatArena) -> void:
	arena = p_arena


## Connects to the arena's duel and its tally when either is new. Cheap: two identity checks.
func bind() -> void:
	_street()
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


## The boss defence the duel asks before a contact (Duel.brace is its absorb), or null.
func defence() -> BossDefence:
	if _duel == null or not _duel.brace.is_valid():
		return null
	return _duel.brace.get_object() as BossDefence


## The foe a perfect answer or a stance break opened, while the opening lasts (BossDefence.riposte,
## or the stance book's broken window: until he gets up or the counter-strike lands); null
## otherwise. The earning tick itself still counts.
func open_foe() -> Fighter:
	if _opened == null:
		return null
	var d: BossDefence = defence()
	var book: StanceBook = _duel.stance
	var down: bool = (d != null and d.riposte) or (book != null and book.broken(_opened.id))
	if not _opened.alive() or not (down or arena.tick - _open_tick <= 2):
		_opened = null
	return _opened


## n39 rivet: a perfect parry nobody signalled (a round deflected, a blow blocked with --stance
## off: the street has no duel to say it). Perfect is the one definition; the guard counted it.
func _street() -> void:
	var t: PerfectTiming = arena.guard.perfect if arena.guard != null else null
	if t == null or t.landed == _landed:
		return
	_landed = t.landed
	var r: Fighter = arena.rivet
	clashed.emit(PERFECT, RivetBeatPose.clash_at(r, r.pos + r.facing * r.radius_m), r.facing)


func _on_parried(at: Vector2, back: Vector2) -> void:
	var t: PerfectTiming = arena.guard.perfect if arena.guard != null else null
	var earned: bool = _fresh_earn()
	var perfect: bool = earned or Perfect.parry(t)  # n39 rivet: Perfect, not only an opening
	_landed = t.landed if t != null else 0
	if earned or (perfect and _parried != null and _parried.kind != Fighter.Kind.BOSS):
		_open(_parried)
	clashed.emit(PERFECT if perfect else PARRY, at, back)


func _on_broke(foe: Fighter) -> void:
	var from: Vector2 = arena.rivet.pos
	var dir: Vector2 = from.direction_to(foe.pos)
	if _fresh_earn():  # a perfect roll: no blades met
		_open(foe)
		clashed.emit(SLIP, from, dir)
	elif foe != _opened:  # an ordinary stance break (a perfect parry answered a tick ago)
		if foe.kind == Fighter.Kind.BOSS:
			_open(foe)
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


func _open(foe: Fighter) -> void:
	_opened = foe
	_open_tick = arena.tick


func _on_finished(foe: Fighter, at: Vector2) -> void:
	_opened = null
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


## True once per opening the defence earned.
func _fresh_earn() -> bool:
	var d: BossDefence = defence()
	if d == null or d.earned <= _earned_seen:
		return false
	_earned_seen = d.earned
	return true
