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


## The boss defence the duel asks before a contact (Duel.brace is its absorb), or null.
func defence() -> BossDefence:
	if _duel == null or not _duel.brace.is_valid():
		return null
	return _duel.brace.get_object() as BossDefence


## The foe a perfect parry or roll opened, while the opening lasts (BossDefence.riposte: until he
## gets up or the counter-strike lands); null otherwise. The earning tick itself still counts.
func open_foe() -> Fighter:
	if _opened == null:
		return null
	var d: BossDefence = defence()
	if d == null or not _opened.alive() or not (d.riposte or arena.tick - _open_tick <= 2):
		_opened = null
	return _opened


func _on_parried(at: Vector2, back: Vector2) -> void:
	var perfect: bool = _fresh_earn()
	if perfect:
		_open(_parried)
	clashed.emit(PERFECT if perfect else PARRY, at, back)


func _on_broke(foe: Fighter) -> void:
	if not _fresh_earn():
		return  # an ordinary stance break, or the perfect parry already answered a tick ago
	_open(foe)
	var from: Vector2 = arena.rivet.pos
	clashed.emit(SLIP, from, from.direction_to(foe.pos))


func _open(foe: Fighter) -> void:
	_opened = foe
	_open_tick = arena.tick


func _on_finished(foe: Fighter, at: Vector2) -> void:
	_opened = null
	var dir: Vector2 = arena.rivet.pos.direction_to(foe.pos)
	clashed.emit(finish_kind(foe), at, dir if dir != Vector2.ZERO else Vector2.RIGHT)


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
