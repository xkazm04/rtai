class_name PerfectTiming
extends RefCounted
## The guard's side of Perfect: how old its fresh raise is. Every PlayerGuard has one and steps
## it; every contact the guard turns (a deflected round, a blocked blow, a timed parry) calls
## land(). Holding, mashing or tapping the guard inside rearm_ticks never arms it, a broken guard
## coming back does not either, and nothing waives the wait.

## Ticks since the fresh raise, counting its own tick as 0; -1 = not armed (held too long,
## raised too soon, spent, broken, down).
var age: int = -1
## The perfect parries landed (views poll it), and the timed parries of any kind (a parried
## blow never reaches the guard's own block counter: PlayerGuard.turned adds them).
var landed: int = 0
var timed: int = 0
## The street (PerfectStreet): attackers a perfect parry opened, and the last of them (0: none).
var paid: int = 0
var foe_id: int = 0
var _down: int = Perfect.row().rearm_ticks
var _was_up: bool = false
var _spoiled: bool = false
var _hit: bool = false
## A sim consumer asked: from then on the state is hashed (never with every flag off).
var _asked: bool = false


## Once per tick, after the guard itself stepped.
func step(up: bool) -> void:
	if up and not _was_up:
		age = 0 if _down >= Perfect.row().rearm_ticks and not _spoiled else -1
		_spoiled = false
	elif up and age >= 0 and not _hit:
		age = age + 1 if age + 1 < Perfect.row().parry_ticks else -1
	else:
		age = -1  # down, or the raise's one perfect parry is spent
	_hit = false
	_down = 0 if up else mini(_down + 1, Perfect.row().rearm_ticks)
	_was_up = up


## The guard turned a round or a blow this tick. True: perfectly (the raise is spent next tick,
## so two blows landing together are both perfect).
func land() -> bool:
	if not Perfect.timed(Perfect.PARRY, age):
		return false
	if not _hit:
		landed += 1
		foe_id = 0  # the street names him when it pays (PerfectStreet)
	_hit = true
	return true


## The guard broke: its next raise is not a parry.
func spoil() -> void:
	_spoiled = true
	age = -1


## The sim's consumers ask through this (BossDefence, SoulAnswer, PerfectStreet): from then on
## the state is hashed. A view reads the fields and never calls it.
func asked() -> PerfectTiming:
	_asked = true
	return self


func write_state(out: StreamPeerBuffer) -> void:
	if not _asked:
		return
	out.put_32(age)
	out.put_32(_down)
	out.put_32(landed)
	out.put_32(timed)
	out.put_32(paid)
	out.put_32(foe_id)
	out.put_u8(int(_was_up) | int(_spoiled) << 1 | int(_hit) << 2)
