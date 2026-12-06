class_name StanceBook
extends RefCounted
## Every enrolled fighter's stance, by fighter id, on the simulation tick. A drained stance breaks
## for its row's broken ticks, then comes back full. Enrolling again keeps the stance it has.


class Row:
	extends RefCounted
	var most: float = 1.0
	var left: float = 1.0
	var broken_ticks: int = 1
	var refill_per_tick: float = 0.0
	## Ticks of the break still to run; 0 = standing.
	var down: int = 0


var tally: StanceTally = StanceTally.new()
var ammo: StanceAmmo = StanceAmmo.new()
var _rows: Dictionary[int, Row] = {}


func enrol(id: int, most: float, broken_ticks: int, refill_per_tick: float) -> void:
	if _rows.has(id) or most <= 0.0:
		return
	var r: Row = Row.new()
	r.most = most
	r.left = most
	r.broken_ticks = maxi(broken_ticks, 1)
	r.refill_per_tick = refill_per_tick
	_rows[id] = r


func has(id: int) -> bool:
	return _rows.has(id)


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_rows.erase(id)


func step() -> void:
	for id: int in _rows:
		var r: Row = _rows[id]
		if r.down > 0:
			r.down -= 1
			if r.down == 0:
				r.left = r.most
		else:
			r.left = minf(r.most, r.left + r.refill_per_tick)


## Takes `amount` of stance. True only on the hit that breaks it.
func hit(id: int, amount: float) -> bool:
	var r: Row = _rows.get(id, null)
	if r == null or r.down > 0 or amount <= 0.0:
		return false
	r.left = maxf(0.0, r.left - amount)
	if r.left > 0.0:
		return false
	r.down = r.broken_ticks
	return true


## Standing again with a full stance, before the break ran out.
func restore(id: int) -> void:
	if _rows.has(id):
		_rows[id].down = 0
		_rows[id].left = _rows[id].most


## Ticks of the break still to run (0 = standing).
func down_left(id: int) -> int:
	return _rows[id].down if _rows.has(id) else 0


func broken(id: int) -> bool:
	return _rows.has(id) and _rows[id].down > 0


## 0 (broken) to 1 (full); 1 for a fighter that is not enrolled.
func share(id: int) -> float:
	return _rows[id].left / _rows[id].most if _rows.has(id) else 1.0


func write_state(out: StreamPeerBuffer) -> void:
	var ids: Array = _rows.keys()
	ids.sort()
	out.put_32(ids.size())
	for id: int in ids:
		out.put_32(id)
		out.put_float(_rows[id].left)
		out.put_32(_rows[id].down)
	ammo.write_state(out)
