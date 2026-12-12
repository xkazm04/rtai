class_name ClashWatch
extends RefCounted
## n39 impact: names the earned contacts of a duel from the signals the duel already sends (view
## only, nothing written back). A parry is `perfect` when the boss's defence earned an opening on
## that very blow (BossDefence.earned moved before Duel.parried went out); an opening earned with
## no parry is a perfect roll (`slip`); StanceTally.finished is the counter-strike landing.
## The duel can be made after the view (BossDefence.enrol at the boss's mount), so bind() is
## called every frame and connects once per duel and per tally.

signal clashed(kind: StringName, at: Vector2, dir: Vector2)

const PARRY: StringName = &"parry"
const PERFECT: StringName = &"perfect"
const SLIP: StringName = &"slip"
const RIPOSTE: StringName = &"riposte"

var arena: CombatArena
var _duel: Duel = null
var _tally: StanceTally = null
var _earned_seen: int = -1000000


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
		tally.broke.connect(_on_broke)
		tally.finished.connect(_on_finished)
		@warning_ignore_restore("return_value_discarded")


## The boss defence the duel asks before a contact (Duel.brace is its absorb), or null.
func defence() -> BossDefence:
	if _duel == null or not _duel.brace.is_valid():
		return null
	return _duel.brace.get_object() as BossDefence


func _on_parried(at: Vector2, back: Vector2) -> void:
	clashed.emit(PERFECT if _fresh_earn() else PARRY, at, back)


func _on_broke(foe: Fighter) -> void:
	if not _fresh_earn():
		return  # an ordinary stance break, or the perfect parry already answered a tick ago
	var from: Vector2 = arena.rivet.pos
	clashed.emit(SLIP, from, from.direction_to(foe.pos))


func _on_finished(foe: Fighter, at: Vector2) -> void:
	var dir: Vector2 = arena.rivet.pos.direction_to(foe.pos)
	clashed.emit(RIPOSTE, at, dir if dir != Vector2.ZERO else Vector2.RIGHT)


## True once per opening the defence earned.
func _fresh_earn() -> bool:
	var d: BossDefence = defence()
	if d == null or d.earned <= _earned_seen:
		return false
	_earned_seen = d.earned
	return true
