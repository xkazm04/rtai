class_name Overclock
extends RefCounted
## Weekend lab (--overclock=on): the one authority over live difficulty. Fighting well charges
## Rivet's core through levels 0-4, being hit cools it, death drops it hard (overclock.json).
## A level changes how the squad plays (OverclockFoes), how much lost health can be won back
## (OverclockReclaim) and what a cleared wave pays (RunPurse). Nothing here scales health or damage.

const KILL_CLEAN: StringName = &"kill_clean"
const KILL_HURT: StringName = &"kill_hurt"
const DEATH: StringName = &"death"

var tuning: OverclockTuning = OverclockTuning.shipped()
var reclaim: OverclockReclaim = OverclockReclaim.new()
## View reads: what moved the meter last, when, and the last level change (+1 or -1).
var why: StringName = &""
var why_tick: int = -1000
var turned: int = 0
var turn_tick: int = -1000
## Run totals for the gauntlet row, over ticks with a hostile alive.
var ticks_at: PackedInt32Array = PackedInt32Array([0, 0, 0, 0, 0])
var ups: int = 0
var downs: int = 0
var _level: int = 0
var _charge: float = 0.0
var _hurt_tick: int = -1000
var _fall_tick: int = -1000


## The arena's meter, or null with the flag off.
static func of(arena: CombatArena) -> Overclock:
	return arena.duel.clock if arena != null and arena.duel != null else null


## Level 2 up: a gunman answers a rush with his told melee strike (FoeClose.wants).
static func answers_rush(arena: CombatArena) -> bool:
	var clock: Overclock = of(arena)
	return clock != null and clock._level >= clock.tuning.rush_answer_level


func level() -> int:
	return _level


## 0 to 1 toward the next level.
func charge() -> float:
	return _charge


func pay_k() -> float:
	return tuning.pay_k[_level]


func report(arena: CombatArena, beat: StringName, amount: float) -> void:
	if beat == Duel.HURT:
		_hurt(arena, amount)
		return
	if beat == Duel.HIT:
		reclaim.landed()
		return
	var id: StringName = beat
	if beat == Duel.KILL:
		reclaim.win(arena.rivet, tuning.per_kill)
		id = KILL_CLEAN if arena.tick - _hurt_tick >= tuning.clean_ticks else KILL_HURT
	_note(id, arena.tick)
	_charge += tuning.gain.get(id, 0.0) * tuning.gain_k[_level]
	if _charge < 1.0:
		return
	if _level == OverclockTuning.MAX_LEVEL:
		_charge = 1.0
		return
	_turn(1, tuning.rise_charge, arena.tick)


func step(arena: CombatArena) -> void:
	reclaim.step(arena, tuning)
	OverclockFoes.drive(arena, self)
	if arena.hostiles_alive() > 0:
		ticks_at[_level] += 1


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_level)
	out.put_float(_charge)
	out.put_32(_hurt_tick)
	out.put_32(_fall_tick)
	reclaim.write_state(out)


func snapshot() -> Dictionary:
	return {
		"charge": snappedf(_charge, 0.01),
		"downs": downs,
		"level": _level,
		"reclaimed": snappedf(reclaim.won, 0.1),
		"ticks_at": Array(ticks_at),
		"ups": ups,
	}


func _hurt(arena: CombatArena, amount: float) -> void:
	_hurt_tick = arena.tick
	if not arena.rivet.alive():
		_note(DEATH, arena.tick)
		reclaim.clear()
		if _level > 0:
			_turn(-mini(_level, tuning.death_levels), 0.0, arena.tick)
		_charge = 0.0
		return
	_note(Duel.HURT, arena.tick)
	reclaim.lose(arena, amount * tuning.share[_level], tuning)
	_charge -= amount * tuning.hurt_per_hp * tuning.hurt_k[_level]
	if _charge > 0.0:
		return
	# One burst costs one level: a fresh drop cannot drop again until its grace has run.
	if _level == 0 or arena.tick - _fall_tick < tuning.grace_ticks:
		_charge = 0.0
		return
	_turn(-1, tuning.fall_charge, arena.tick)


func _turn(by: int, start: float, tick: int) -> void:
	_level += by
	_charge = start
	turned = signi(by)
	turn_tick = tick
	if by > 0:
		ups += 1
	else:
		downs += 1
		_fall_tick = tick


func _note(id: StringName, tick: int) -> void:
	why = id
	why_tick = tick
