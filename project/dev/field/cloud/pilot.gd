class_name CloudPilot03
extends RefCounted
## A command and one optional timed input. No access to animation, the
## initiative clock or the mission's outcome beyond the public state.
var option: int = -1
var tap: bool = false


func decide(d: CloudBattle03) -> void:
	option = -1
	tap = false
	if d.stage == d.Stage.CHOOSE:
		if d.age >= 15:
			option = _choose(d)
			tap = d.age == (40 if d.turns <= 4 else 68) + (17 * d.turns) % 21
	elif d.stage == d.Stage.CAST:
		var offset: int = [1, -2, 3, 0, 0, 5, 2][d.turns % 7]
		tap = d.turns != 2 and d.age + 1 == d.contact - d.flight.window + offset


func _choose(d: CloudBattle03) -> int:
	if d.turns <= 4:
		return d.cursor
	var id: int = d.actor
	if d.energy[id] >= d.NEED and d.tuned[id] < 3:
		return d.Action.LINK
	if d.cover == 0 and d.watch.order[1] == d.FOE:
		return d.Action.COVER
	if id == 1 and d.energy[id] >= d.NEED and d.hp.min() < 77:
		return d.Action.LINK
	return d.Action.STRIKE
