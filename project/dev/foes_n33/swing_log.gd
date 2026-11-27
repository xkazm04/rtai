class_name SwingLog
extends RefCounted
## n33 foes (b10d): one line per swing of the followed foe, fed once a tick. A swing starts when
## swing_left goes from 0 to above 0 and strikes on the tick it returns to 0 (FoeAttacks.swing);
## `hit` is Rivet's hp dropping on that same tick (melee_hit is the only blow a melee foe lands).
## Line: `swing foe=<id> start=<t> strike=<t> dodge=<t or -1> dist=<m> hit=<0|1>`.

var rows: PackedStringArray = PackedStringArray()
var _foe: int = -1
var _prev_left: int = 0
var _prev_hp: float = 0.0
var _start: int = -1


## Feed one tick; returns the row written this tick (empty when no strike).
func step(tick: int, foe: Fighter, rivet: Fighter, dodge_at: int) -> String:
	var foe_id: int = foe.id
	var swing_left: int = foe.swing_left
	var rivet_hp: float = rivet.hp
	var dist_m: float = foe.pos.distance_to(rivet.pos)
	if foe_id != _foe:
		_foe = foe_id
		_prev_left = 0
		_start = -1
	var row: String = ""
	if _prev_left == 0 and swing_left > 0:
		_start = tick
	elif _prev_left > 0 and swing_left == 0:
		var dodged: int = dodge_at if dodge_at >= _start else -1
		var hit: int = 1 if rivet_hp < _prev_hp else 0
		row = (
			"swing foe=%d start=%d strike=%d dodge=%d dist=%.2f hit=%d"
			% [foe_id, _start, tick, dodged, dist_m, hit]
		)
		rows += PackedStringArray([row])
	_prev_left = swing_left
	_prev_hp = rivet_hp
	return row
