class_name StreetUmbrellas
extends Node2D
## Umbrellas over the city's own crowd (n43 street): about two walkers in three put one up as the
## rain starts, each at his own moment, and lose it when they run or fall. The crowd sim is only
## read (its last snapshot); an umbrella near Rivet closes so it never covers a fight.
## n45: each lies over its walker as he is drawn: at head height and over the parts of a full rig,
## which stands upright; along the figure of the crowd layer, which turns with his heading (upright
## too under --crowd-upright-n45); and shut while a building hides him.

const PX: float = SimConst.PX_PER_M
const SHARE: float = 0.65
const CLEAR_PX: float = 2.4 * PX
const HEAD_PX: float = 50.0
## Along the flat crowd figure from his spot to his head and shoulders.
const CROWD_HEAD_PX: float = 30.0
## A rig's parts take this many z steps over its own (RigDepthSort.STEP).
const OVER_PARTS: int = RigDepthSort.STEP - 1
## After RigDepthSort (100) and CityOcclusion's lift (101) have set this frame's z.
const AFTER_DEPTH: int = 102
const OPEN_STEP: float = 1.0 / 16.0
const SHUT_STEP: float = 1.0 / 5.0

## How open each slot's umbrella is, 0..1; only open ones are kept.
var open: Dictionary[int, float] = {}
## slot -> his full rig (a CanvasItem), or null: the crowd layer draws him. Unset: all upright.
var rig_of: Callable = Callable()
## (feet, point) -> a building hides what is drawn there. Unset: nothing is hidden.
var roofed: Callable = Callable()
## n45: the crowd layer's figures stand upright too.
var upright: bool = CrowdUpright.on()
var _heading: Dictionary[int, Vector2] = {}
var _at: Dictionary[int, Vector2] = {}
var _art: Dictionary[int, StreetUmbrellaArt] = {}
var _spare: Array[StreetUmbrellaArt] = []


func _init() -> void:
	process_priority = AFTER_DEPTH


## The rigs' depth is sorted after the step: each umbrella follows its walker's this frame.
func _process(_delta: float) -> void:
	for slot: int in _art:
		if _at.has(slot):
			_lay(slot)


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
			_heading[slot] = Vector2(snap[r + 6], snap[r + 7])
			up = up and not (roofed.is_valid() and roofed.call(at, over(slot, at)))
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
		_lay(slot)


## Where the umbrella of the walker with his feet at `at` lies.
func over(slot: int, at: Vector2) -> Vector2:
	var turned: bool = ViewMode.shared().cards and not upright
	if turned and rig_of.is_valid() and rig_of.call(slot) == null:
		var h: Vector2 = _heading.get(slot, Vector2.RIGHT)
		return at + Vector2(h.y, -h.x) * CROWD_HEAD_PX
	return at - Vector2(0.0, HEAD_PX)


func _lay(slot: int) -> void:
	var art: StreetUmbrellaArt = _art[slot]
	art.carry(slot, over(slot, _at[slot]), open[slot])
	var got: Object = rig_of.call(slot) if rig_of.is_valid() else null
	var rig: CanvasItem = got as CanvasItem
	art.z_index = rig.z_index + OVER_PARTS if rig != null else 0


func _take() -> StreetUmbrellaArt:
	if not _spare.is_empty():
		return _spare.pop_back()
	var art: StreetUmbrellaArt = StreetUmbrellaArt.new()
	add_child(art)
	return art
