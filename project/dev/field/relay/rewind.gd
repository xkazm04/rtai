class_name RelayRewind02
extends RefCounted
## Active rewind is optional. There is one attempt per fully discharged spool.
## A well-timed input restores every cell and doubles the next outbound pulse.

const START := 52
const END := 32

var armed: bool
var amplified: bool
var locked: bool
var success_tick := -1
var wins: int
var _charge: int


func aligned(vent: int) -> bool:
	return vent <= START and vent >= END


func turn(vent: int, pressed: bool, tick: int) -> int:
	if not locked and pressed:
		if aligned(vent):
			success_tick = tick
			wins += 1
			armed = true
			return 0
		locked = true
	return vent - 1


func spend(panel: bool) -> void:
	_charge = 28
	locked = false
	amplified = armed and not panel
	if not panel:
		armed = false


func idle(cells: int) -> int:
	_charge -= 1
	if _charge <= 0:
		_charge = 10
		return cells + 1
	return cells
