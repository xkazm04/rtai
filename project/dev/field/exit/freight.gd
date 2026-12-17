class_name ExitFreight04
extends RefCounted
## Each gate has a viable line on both sides. A crown can lead into a second,
## faster line across the next bend. Lap coordinates are in metres.

enum Kind { PARCEL, BLOCK, PAD, RAMP, TUG }


class Drop:
	var s: float
	var x: float
	var side: int
	var kind: Kind
	var hit: int = -1
	var kick: float
	var from: Vector2
	var cleared: bool
	var bonus: bool

	## A tug eases into its final lane. Both simulation and mesh use this point.
	func spot(front: float) -> Vector2:
		if kind != Kind.TUG:
			return Vector2(x, s)
		var ahead: float = s - front
		var sway: float = signf(x) * 2.1 * smoothstep(18., 83., ahead)
		return Vector2(x + sway, s - 19. * smoothstep(10., 86., ahead))


var items: Array[Drop] = []
var next: int = 0


func _init() -> void:
	# Leave the opening wide for the player to try a drift.
	_row(17, 3.)
	_row(26, 2.85)
	_row(47, 2.)
	_row(94, -3.4)
	_gate(156, 3.)
	_row(223, 4.)
	_jump(260., 3.25)
	_gate(330, -3.)
	_gate(420, 3.)
	_row(518, 1.8)
	_row(556, -2.)
	_row(596, -3.6, Kind.PAD)
	_row(596, 3.1)
	_gate(677, -3.)
	_convoy(765, 3.)
	_row(827, 3.)
	_row(867, -1.7)
	_convoy(948, 3.1)
	_row(1010, .2, Kind.PAD)
	_split()
	_home()


func _split() -> void:
	# Chase over the high viaduct or dive through the crown district.
	_row(1170, 3., Kind.RAMP, -1)
	_row(1170, -3., Kind.PARCEL, 1)
	_row(1191, 3., Kind.BLOCK, -1)
	_row(1210, -2., Kind.PARCEL, 1)
	_gate(1256, -3., -1)
	_row(1262, 2., Kind.PARCEL, 1)
	_row(1300, 3.4, Kind.PARCEL, 1)
	_row(1344, 3., Kind.RAMP, -1)
	_gate(1360, -3., 1)
	_row(1365, 3., Kind.BLOCK, -1)
	_row(1412, -3., Kind.PARCEL, 1)
	_gate(1446, 3., -1)
	_row(1466, 1., Kind.PARCEL, 1)
	_row(1492, 2., Kind.PAD, 1)


func _home() -> void:
	_gate(1622, -3.)
	_convoy(1702, 3.)
	_row(1772, 2.)
	_jump(1812., -3.)
	_gate(1870, 3.)
	_convoy(1956, -3.)
	_convoy(2040, 3.)
	_row(2117, 3.3)
	_row(2154, 2.8)
	_row(2197, -1.5)
	_gate(2268, 3.)
	_row(2318, 4., Kind.PAD)
	_row(2318, -3.1)
	_gate(2395, -3.)
	_convoy(2464, 3.)
	_convoy(2538, -3.)
	_jump(2616., 2.6)
	_row(2653, 3.2)
	_row(2695, -1.)


func _jump(s: float, x: float) -> void:
	_row(s, x, Kind.RAMP)
	_row(s, -x, Kind.PARCEL)
	_row(s + 21., x, Kind.BLOCK)


func _convoy(s: float, x: float) -> void:
	_row(s, -x, Kind.TUG)
	_row(s, x, Kind.PARCEL)


func _gate(s: float, x: float, side: int = 0) -> void:
	_row(s, -x, Kind.BLOCK, side)
	_row(s, x, Kind.PARCEL, side)


func _row(s: float, x: float, kind: Kind = Kind.PARCEL, side: int = 0) -> void:
	var item := Drop.new()
	item.s = s
	item.x = x
	item.kind = kind
	item.side = side
	items.append(item)
