class_name ParryTiming
extends RefCounted
## When Rivet's raised guard is a parry: the first window_ticks of a raise that had the guard down
## for rearm_ticks. A parry that lands waives the wait, so a second attacker can be read at once;
## mashing the guard never leaves it down long enough to open the window again.

var window_ticks: int
var rearm_ticks: int
var _left: int = 0
var _down: int
var _was_up: bool = false
## A landed parry armed the next raise.
var _waived: bool = false


func _init(table: StanceTable) -> void:
	window_ticks = table.window_ticks
	rearm_ticks = table.rearm_ticks
	_down = rearm_ticks


## Once per tick, after the guard itself stepped.
func step(up: bool) -> void:
	if up and not _was_up:
		_left = window_ticks if _waived or _down >= rearm_ticks else 0
		_waived = false
	elif up:
		_left = maxi(_left - 1, 0)
	else:
		_left = 0
	_down = 0 if up else mini(_down + 1, rearm_ticks)
	_was_up = up


func open() -> bool:
	return _left > 0


## First ticks of an armed raise, starting with the tick the guard came up.
func fresh(ticks: int) -> bool:
	return open() and window_ticks - _left < ticks


## The parry landed: the next raise opens its window at once.
func landed() -> void:
	_waived = true


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_left)
	out.put_32(_down)
	out.put_u8(int(_was_up) | int(_waived) << 1)
