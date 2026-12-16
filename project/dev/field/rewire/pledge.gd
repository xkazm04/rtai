class_name RewirePledge09
extends RefCounted
## A draft can replace one discarded card at a cost. Show the exact price
## before selection and never touch a carried card or an unseen draw.
const HULL: int = 3
const BONUS: int = 1
const OPTION: int = 6

var armed: bool
var target: int = -1
var paid: int = -1
var removed: Array[int] = []
var bought_at: Array[int] = []


func offer(tray: Array[int]) -> void:
	armed = false
	paid = -1
	target = tray.front() if not tray.is_empty() else -1


func available(hp: int) -> bool:
	return target >= 0 and hp > HULL


func toggle(hp: int) -> void:
	armed = not armed and available(hp)


func settle(table: RewireTable09, tick: int) -> void:
	var tray: Array[int] = table.shoe.tray
	if not armed or not available(table.hp) or tray.is_empty() or tray.front() != target:
		armed = false
		return
	armed = false
	table.hp -= HULL
	table.energy += BONUS
	paid = tick
	removed.append(tray.pop_front())
	bought_at.append(tick)
