class_name MachineJoltBlow
extends RefCounted
## wk03 CB-04 (--robot-jolt): one robot card's current blow for MachineJolt.jolted_gain. A new hit
## (a new hurt_tick) inside robot_jolt.json's cap window adds into the blow and keeps its clock;
## outside it starts a new blow. The hit's gain is RobotHitJolt.kick / extent, from the `damaged`
## weapon and k when that event belongs to this hurt tick (else a plain hit of no weapon).

var tick: int = -1000000
var gain: float = 0.0
var _seen: int = -1000000


## The ticks since this blow began, after reading `h`'s latest hit (-1: never hit).
func watch(h: Fighter, now: int, weapon: StringName, k: float, source_tick: int) -> int:
	if h.hurt_tick != _seen:
		_seen = h.hurt_tick
		var j: RobotHitJolt = RobotHitJolt.shipped()
		var own: bool = source_tick == h.hurt_tick
		var hit: float = j.kick(h.archetype, weapon if own else &"", k if own else 1.0)
		var age: int = h.hurt_tick - tick
		if age >= 0 and age < j.cap_window_ticks:
			gain = j.add(gain * j.extent, hit, age) / j.extent
		else:
			gain = hit / j.extent
			tick = h.hurt_tick
	return now - tick if tick > -1000000 else -1
