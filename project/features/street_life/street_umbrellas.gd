class_name StreetUmbrellas
extends Node2D
## Umbrellas over the city's own crowd (n43 street): about two walkers in three put one up as the
## rain starts, each at his own moment, and lose it when they run or fall. The crowd sim is only
## read (its last snapshot); an umbrella near Rivet closes so it never covers a fight.

const PX: float = SimConst.PX_PER_M
const SHARE: float = 0.65
const CLEAR_PX: float = 2.4 * PX
const HEAD_PX: float = 50.0
const OPEN_STEP: float = 1.0 / 16.0
const SHUT_STEP: float = 1.0 / 5.0

## How open each slot's umbrella is, 0..1; only open ones are kept.
var open: Dictionary[int, float] = {}
var _at: Dictionary[int, Vector2] = {}
var _art: Dictionary[int, StreetUmbrellaArt] = {}
var _spare: Array[StreetUmbrellaArt] = []


## `steps` ticks on, with the crowd's snapshot (SimConst.SNAP_STRIDE a body).
func step(snap: PackedFloat64Array, env: StreetEnv, view: Rect2, steps: int) -> void:
	if env.rain <= 0.0 and open.is_empty():
		return
	_at.clear()
	var r: int = 0
	while r + SimConst.SNAP_STRIDE <= snap.size() and snap[r] < SimConst.SNAP_PROJ_BASE:
		var slot: int = int(snap[r])
		var at: Vector2 = Vector2(snap[r + 4], snap[r + 5]) * PX
		if int(snap[r + 1]) == SimConst.K_PED and view.has_point(at):
			var salt: float = StreetEnv.unit(slot, 80)
			var up: bool = int(snap[r + 2]) == SimConst.M_WALK and salt < SHARE
			up = up and env.rain > 0.1 + 0.8 * salt
			up = up and (env.rivet == StreetEnv.NOWHERE or env.rivet.distance_to(at) > CLEAR_PX)
			var k: float = open.get(slot, 0.0)
			k = move_toward(k, 1.0 if up else 0.0, (OPEN_STEP if up else SHUT_STEP) * steps)
			if k > 0.0:
				open[slot] = k
				_at[slot] = at
		r += SimConst.SNAP_STRIDE
	for slot: int in open.keys():
		if not _at.has(slot):
			@warning_ignore("return_value_discarded")
			open.erase(slot)
	_show()


## Each walker keeps his own drawing while he is in view; those of the others wait for the next.
func _show() -> void:
	for slot: int in _art.keys():
		if not _at.has(slot):
			_art[slot].visible = false
			_spare.append(_art[slot])
			@warning_ignore("return_value_discarded")
			_art.erase(slot)
	for slot: int in _at:
		if not _art.has(slot):
			_art[slot] = _take()
		_art[slot].carry(slot, _at[slot] - Vector2(0.0, HEAD_PX), open[slot])


func _take() -> StreetUmbrellaArt:
	if not _spare.is_empty():
		return _spare.pop_back()
	var art: StreetUmbrellaArt = StreetUmbrellaArt.new()
	add_child(art)
	return art
