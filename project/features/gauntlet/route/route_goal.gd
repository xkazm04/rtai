class_name RouteGoal
extends RefCounted
## What one route wave asks. It says when the next group may walk in, and when the wave has been
## answered: from then on nobody else comes and the living break and run.
##   clear   everyone falls
##   quick   everyone falls before the clock runs out (late: the wave still ends, unpaid)
##   caller  one man comes with the second group, keeps back and calls group after group
##           until he falls
##   hold    they keep coming, more of them than anyone can count, until the time is out
##   guns    two emplaced guns keep the block shut until both are wrecks

enum State { OPEN, MET, LATE }

const CLEAR: StringName = &"clear"
const QUICK: StringName = &"quick"
const CALLER: StringName = &"caller"
const HOLD: StringName = &"hold"
const GUNS: StringName = &"guns"
## The next group comes at once when this few are left standing.
const LULL: int = 2
## ... but never sooner than this after the last one.
const BREATH_TICKS: int = SimClock.TICK_RATE

var block: RouteBlock
var state: State = State.OPEN
## The tick the goal was met (-1: not yet).
var met_tick: int = -1
## Those the goal is about: the caller, or the guns.
var marked: Array[Fighter] = []
## Group arrivals so far, and the tick of the last one (the caller's mark reads it).
var groups: int = 0
var last_call: int = -1
var ran_off: int = 0
var _next: int = 0


func _init(p_block: RouteBlock) -> void:
	block = p_block


func rule() -> RouteTable.Goal:
	return block.goal


## True once nobody else comes and the living are leaving.
func over() -> bool:
	return state == State.MET and block.goal.group > 0


## True while the block fills up again however many fall: a held one, and one with a caller on it.
func endless() -> bool:
	return state == State.OPEN and (block.goal.id == HOLD or block.goal.id == CALLER)


## A cleared wave pays unless its clock ran out.
func won() -> bool:
	return state != State.LATE


func first_group(size: int) -> int:
	return size if block.goal.group == 0 else mini(size, ceili(size * block.goal.first_share))


## How many of the wave may walk in this tick.
func release(wave: GauntletLiveWave, tick: int) -> int:
	if over():
		return 0
	if wave.start_tick < 0:
		_next = tick + block.goal.gap_ticks
		return first_group(wave.remaining())
	if wave.members.size() < first_group(wave.kinds().size()):
		return first_group(wave.kinds().size()) - wave.members.size()
	if tick < _next and (standing(wave) > LULL or tick - last_call < BREATH_TICKS):
		return 0
	_next = tick + block.goal.gap_ticks
	groups += 1
	last_call = tick
	return block.goal.group


static func standing(wave: GauntletLiveWave) -> int:
	var count: int = 0
	for foe: Fighter in wave.members:
		count += int(foe.alive())
	return count


func seconds_left(wave: GauntletLiveWave, tick: int) -> float:
	if block.goal.seconds == 0 or wave.start_tick < 0:
		return -1.0
	return maxf(0.0, block.goal.seconds - wave.seconds(tick))


func marks_left() -> int:
	var count: int = 0
	for foe: Fighter in marked:
		count += int(foe.alive())
	return count


## True on the tick the goal is met with members still standing or still to come.
func step(wave: GauntletLiveWave, tick: int) -> bool:
	if state != State.OPEN or wave.start_tick < 0:
		return false
	match block.goal.id:
		QUICK:
			if seconds_left(wave, tick) <= 0.0:
				state = State.LATE
		HOLD:
			if seconds_left(wave, tick) <= 0.0:
				_meet(tick)
		CALLER, GUNS:
			if not marked.is_empty() and marks_left() == 0:
				_meet(tick)
	return state == State.MET


func _meet(tick: int) -> void:
	state = State.MET
	met_tick = tick


func to_row(start_tick: int) -> Dictionary:
	var met_s: float = (met_tick - start_tick) * SimClock.TICK_DT if met_tick >= 0 else -1.0
	return {
		"met_s": snappedf(met_s, 0.01),
		"goal": String(block.goal.id),
		"crowd": String(block.crowd_id()),
		"won": won(),
		"groups": groups,
		"ran_off": ran_off,
	}
