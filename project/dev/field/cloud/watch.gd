class_name CloudWatch03
extends RefCounted
## Each command changes a unit's next ready time. The visible queue forecasts
## basic strikes, adjusted for the command currently under the cursor.

const INTERVAL: Array[int] = [91, 98, 116, 69]
const PREVIEW: int = 9

var order: Array[int] = []
var _due: Array[int] = [0, 27, 38, 51]


func active(hp: Array[int]) -> int:
	return _first(_due, hp)


func next_turn(hp: Array[int], cost: int, haste: bool) -> void:
	var unit: int = active(hp)
	_due[unit] += _delay(unit, cost, haste)


func push(ticks: int) -> void:
	_due[3] += ticks


func revive(i: int) -> void:
	_due[i] = _due[1] + 30


func forecast(hp: Array[int], cost: int, haste: bool, push_by: int = 0) -> void:
	var due: Array[int] = _due.duplicate()
	order.clear()
	for i: int in PREVIEW:
		var actor: int = _first(due, hp)
		order.append(actor)
		if i == 0:
			due[3] += push_by
		due[actor] += _delay(actor, cost if i == 0 else 0, haste)


func _first(due: Array[int], hp: Array[int]) -> int:
	var id: int = 3
	for i: int in 3:
		if hp[i] > 0 and due[i] <= due[id]:
			id = i
	return id


func _delay(id: int, cost: int, haste: bool) -> int:
	if id == 3:
		return INTERVAL[id] - (15 if haste else 0)
	return INTERVAL[id] + cost
