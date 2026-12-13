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
## A boss comes back in his next phase (ImpactFlag.watch_phases): he sheds plating and sparks.
const BOSS_PHASE: StringName = &"boss_phase"
const SLIP: StringName = &"slip"
const RIPOSTE: StringName = &"riposte"
const OPENING: StringName = &"opening"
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
var _counter_seen: int = PerfectRead.NEVER
var _phase_seen: int = 0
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
	_phase()
	if PerfectRead.own_answer(arena):
		if _fresh_earn():
			_slipped()  # a perfect roll the boss answers himself: no signal, the date moved
		_counter()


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


## The row a parry answers with: a perfect one outside a boss duel (the street's perfect window,
## or a boss's add) gets the crowd-sized answer.
func sized(kind: StringName) -> StringName:
	if kind != PERFECT:
		return kind
	var street: bool = _parried != null and not ClashKind.act_boss(_parried)
	return PERFECT_STREET if street or PerfectRead.defence(arena) == null else PERFECT


## True once per perfect opening, for the first hit Rivet lands on the foe it opened: the
## answering blow. Only where the boss answers a perfect parry himself (with the shared opening
## that hit is the finisher: StanceTally.finished) and the duel does not book the counter.
func answers(foe: Fighter) -> bool:
	var mine: bool = PerfectRead.own_answer(arena) and not PerfectRead.books_counter(arena)
	if not _owed or foe == null or foe != open_foe() or not mine:
		return false
	_owed = false
	return true


## A boss changed phase since the last look: one burst on his chest.
func _phase() -> void:
	var noted: Vector2i = ImpactFlag.phase_of(arena)
	var foe: Fighter = ClashKind.boss_of(arena) if noted.x > _phase_seen else null
	_phase_seen = maxi(_phase_seen, noted.x)
	if foe != null:
		clashed.emit(BOSS_PHASE, ClashKind.chest(foe), arena.rivet.pos.direction_to(foe.pos))


## The duel booked Rivet's counter (PerfectRead.counter_at moved): the answer lands on that tick,
## the one the boss's recoil pose starts from.
func _counter() -> void:
	var at: int = PerfectRead.counter_at(arena)
	if at <= _counter_seen:
		return
	_counter_seen = at
	_owed = false
	var foe: Fighter = ClashKind.boss_of(arena)
	if foe != null:
		clashed.emit(ANSWER, ClashKind.chest(foe), arena.rivet.pos.direction_to(foe.pos))


## A perfect roll with no stance signal behind it (bind's poll): the ring off Rivet's heel.
func _slipped() -> void:
	var foe: Fighter = ClashKind.boss_of(arena)
	if foe == null:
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
		if ClashKind.act_boss(foe):
			_open(foe)
			_owed = false  # a broken stance owes the finisher, not the answer
		clashed.emit(ClashKind.of_break(foe), ClashKind.chest(foe), dir)


## Every caller but a plain stance break opens him by a perfect answer: the answer is owed.
func _open(foe: Fighter) -> void:
	_opened = foe
	_open_tick = arena.tick
	_owed = true


func _on_finished(foe: Fighter, at: Vector2) -> void:
	_opened = null
	_owed = false
	var dir: Vector2 = arena.rivet.pos.direction_to(foe.pos)
	var where: Vector2 = ClashKind.chest(foe) if ClashKind.act_boss(foe) else at
	clashed.emit(ClashKind.of_finish(foe), where, dir if dir != Vector2.ZERO else Vector2.RIGHT)


## True once per perfect answer: PerfectRead's date moved since the last one seen.
func _fresh_earn() -> bool:
	var at: int = PerfectRead.at(arena)
	if at <= _earned_seen:
		return false
	_earned_seen = at
	return true
