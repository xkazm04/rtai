class_name SpellPeople
extends RefCounted
## n45 city-spell (dev): the city sim's people in the picture: who walks on the spot, turns to and
## fro, stands in a car or in another man, comes out of nothing or is gone, is run over.

const VIEW_IN: Vector2 = Vector2(19.0, 10.5)
const REACH_M: float = 30.0
const LOOKS: int = 11  # a second of trail
const WALKS: float = 0.5  # m/s: his legs go
const GOT: float = 0.3  # of the way his legs made
const HELD_S: float = 1.0
const IN_MAN_M: float = 0.35
const JUMP_M: float = 2.0
const FLIPS: int = 3
const FLIP_LOOKS: int = 25

var seen_s: float = 0.0
var _faults: SpellFaults
var _trail: Dictionary[int, PackedVector2Array] = {}
var _legs: Dictionary[int, PackedFloat64Array] = {}  # the speed his legs made, beside _trail
var _mode: Dictionary[int, int] = {}
var _heads: Dictionary[int, PackedVector2Array] = {}


func _init(faults: SpellFaults) -> void:
	_faults = faults


func see(city: CitySystem, cars: Array[PackedFloat64Array]) -> void:
	var s: PackedFloat64Array = city.sim.snapshot()
	var live: Dictionary[int, bool] = {}
	var near: Array[PackedFloat64Array] = []
	for k: int in range(0, s.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if s[k] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(s[k + 1]) != SimConst.K_PED and int(s[k + 1]) != SimConst.K_COP:
			continue
		var at: Vector2 = Vector2(s[k + 4], s[k + 5])
		if at.distance_to(city.focus) > REACH_M:
			continue
		live[int(s[k])] = true
		near.append(PackedFloat64Array([s[k], at.x, at.y, s[k + 6], s[k + 7], s[k + 8], s[k + 2]]))
	for r: PackedFloat64Array in near:
		_one(r, city)
	for a: int in near.size():
		if _in(SpellEyes.at_of(near[a]), city) and int(near[a][6]) != SimConst.M_DEAD:
			_company(near, a, cars)
	_gone(live, city)


func _in(at: Vector2, city: CitySystem) -> bool:
	return absf(at.x - city.focus.x) < VIEW_IN.x and absf(at.y - city.focus.y) < VIEW_IN.y


func _one(r: PackedFloat64Array, city: CitySystem) -> void:
	var slot: int = int(r[0])
	var at: Vector2 = SpellEyes.at_of(r)
	var old: PackedVector2Array = _trail.get(slot, PackedVector2Array())
	var seen: bool = _in(at, city)
	if old.is_empty() or old[-1].distance_to(at) > JUMP_M:
		if seen and _faults.now > 0.5:
			_faults.see("comes", "man%d" % slot, at, 0.0, "")
		old = PackedVector2Array()
		_heads[slot] = PackedVector2Array()
		_legs[slot] = PackedFloat64Array()
		_mode[slot] = int(r[6])
	@warning_ignore("return_value_discarded")
	old.append(at)
	var legs: PackedFloat64Array = _legs[slot]
	@warning_ignore("return_value_discarded")
	legs.append(r[5])
	if old.size() > LOOKS:
		old = old.slice(1)
		legs = legs.slice(1)
	_trail[slot] = old
	_legs[slot] = legs
	if seen:
		seen_s += SpellEyes.DT
	if seen and int(r[6]) == SimConst.M_DEAD and _mode[slot] != SimConst.M_DEAD:
		_faults.see("run_over", "man%d" % slot, at, 0.0, "")
	_mode[slot] = int(r[6])
	if not seen or int(r[6]) != SimConst.M_WALK:
		return
	_spot(slot, r, city)
	_flips(r)


## His legs went for a second and he made hardly any way. The way he made, not how far he is from
## where he was: one who turned round got on too. One who stood in that second made no steps.
func _spot(slot: int, r: PackedFloat64Array, city: CitySystem) -> void:
	var old: PackedVector2Array = _trail[slot]
	var way: float = 0.0
	var steps: float = 0.0
	for k: int in range(1, old.size()):
		way += old[k].distance_to(old[k - 1])
		steps += _legs[slot][k] * SpellEyes.DT
	if old.size() == LOOKS and steps > WALKS and way < steps * GOT:
		var c: int = city.sim.cell_at(r[1] + r[3], r[2] + r[4])
		var note: String = "%.2f m for %.2f m of steps, cell %d" % [way, steps, c]
		_faults.see("treadmill", str(slot), SpellEyes.at_of(r), 0.0, note)


## Turned round FLIPS times in FLIP_LOOKS looks.
func _flips(r: PackedFloat64Array) -> void:
	var slot: int = int(r[0])
	var heads: PackedVector2Array = _heads.get(slot, PackedVector2Array())
	@warning_ignore("return_value_discarded")
	heads.append(Vector2(r[3], r[4]))
	if heads.size() > FLIP_LOOKS:
		heads = heads.slice(1)
	_heads[slot] = heads
	var n: int = 0
	for k: int in range(1, heads.size()):
		n += 1 if heads[k].dot(heads[k - 1]) < 0.5 else 0
	if n >= FLIPS:
		_faults.see(
			"jitter",
			str(slot),
			SpellEyes.at_of(r),
			0.0,
			"%d turns in 2.5 s: %s" % [n, _heads_of(heads)]
		)


## Which way he went, one letter for each turn.
static func _heads_of(heads: PackedVector2Array) -> String:
	var out: String = ""
	for k: int in range(1, heads.size()):
		if heads[k].dot(heads[k - 1]) < 0.5:
			var h: Vector2 = heads[k]
			out += (
				("E" if h.x > 0.0 else "W")
				if absf(h.x) > absf(h.y)
				else ("S" if h.y > 0.0 else "N")
			)
	return out


func _company(near: Array[PackedFloat64Array], a: int, cars: Array[PackedFloat64Array]) -> void:
	var at: Vector2 = SpellEyes.at_of(near[a])
	for c: PackedFloat64Array in cars:
		var d: Vector2 = at - SpellEyes.at_of(c)
		var h: Vector2 = Vector2(c[3], c[4])
		if absf(d.dot(h)) < c[6] - 0.2 and absf(d.cross(h)) < c[7] - 0.2:
			var note: String = "v %.1f, mode %d" % [c[5], int(near[a][6])]
			_faults.see("person_in_car", "%d:%d" % [int(near[a][0]), int(c[0])], at, 0.2, note)
	for b: int in range(a + 1, near.size()):
		if int(near[b][6]) == SimConst.M_DEAD:
			continue
		if SpellEyes.at_of(near[b]).distance_to(at) < IN_MAN_M:
			var who: String = "%d:%d" % [int(near[a][0]), int(near[b][0])]
			_faults.see("person_in_person", who, at, HELD_S, "")


func _gone(live: Dictionary[int, bool], city: CitySystem) -> void:
	for slot: int in _trail.keys():
		if live.has(slot):
			continue
		if _in(_trail[slot][-1], city):
			var note: String = "mode %d" % _mode.get(slot, 0)
			_faults.see("goes", "man%d" % slot, _trail[slot][-1], 0.0, note)
		@warning_ignore_start("return_value_discarded")
		_trail.erase(slot)
		_heads.erase(slot)
		_legs.erase(slot)
		_mode.erase(slot)
		@warning_ignore_restore("return_value_discarded")
