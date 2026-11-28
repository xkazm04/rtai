class_name FoeSigStill
extends RefCounted
## Each trooper counts consecutive slow target samples, including between tells.

var _still_ticks: int = 0
var _last_tick: int = -2
var _tell_cap: int = 0


func step(pit: EnemyPit, sig: FoeSigRow) -> void:
	if pit.tick != _last_tick + 1:
		_still_ticks = 0
	_last_tick = pit.tick
	_tell_cap = 0
	if sig == null or pit.rivet_vel.length() >= sig.still_mps:
		_still_ticks = 0
		return
	_still_ticks += 1
	if _still_ticks >= sig.still_ticks:
		_tell_cap = sig.still_tell_ticks


func clamp_tell(h: Fighter) -> void:
	if _tell_cap > 0:
		h.tell_left = mini(h.tell_left, _tell_cap)
