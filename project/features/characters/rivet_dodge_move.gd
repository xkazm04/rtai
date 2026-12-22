class_name RivetDodgeMove
extends RefCounted
## n44 roll: one row of rivet_dodge.json, a dodge as a strip of poses with their holds (RivetDodge).
## The per-pose numbers are read at a tick: a pose's own while it holds, `along_m` eased inside it,
## `lift_m` and `shadow_k` blended from pose to pose so nothing under him jumps.

const FACINGS: int = 5


## A moment he meets the road: dust thrown the given ways off his path (degrees), a sound.
class Touch:
	extends RefCounted
	var tick: int
	var dust: float
	var ways_deg: Array
	var cue: StringName


var id: StringName
var flag: String
var strip: String
var cols: int
var rows: int
var foot_px: float
var ticks: int = 0
var touches: Array[Touch] = []
var _holds: PackedInt32Array = []
var _lift: PackedFloat32Array = []
var _shadow: PackedFloat32Array = []
var _along: PackedVector2Array = []
var _size: Dictionary
var _exits: Dictionary = {}


static func read(t: DataTable, row: Dictionary) -> RivetDodgeMove:
	var m: RivetDodgeMove = RivetDodgeMove.new()
	m.id = StringName(t.text(row, "id"))
	m.flag = t.text(row, "flag")
	m.strip = t.text(row, "strip")
	m.cols = t.integer(row, "cols")
	m.rows = t.integer(row, "rows")
	m.foot_px = t.num(row, "foot_px")
	m._size = t.object(row, "size")
	if row.has("exit_cols"):
		m._exits = t.object(row, "exit_cols")
	for n: float in t.array(row, "hold_ticks"):
		@warning_ignore("return_value_discarded")
		m._holds.append(int(n))
		m.ticks += int(n)
	for k: float in t.array(row, "lift_m"):
		@warning_ignore("return_value_discarded")
		m._lift.append(k)
	for k: float in t.array(row, "shadow_k"):
		@warning_ignore("return_value_discarded")
		m._shadow.append(k)
	for pair: Array in t.array(row, "along_m"):
		var from: float = pair[0]
		var to: float = pair[1]
		@warning_ignore("return_value_discarded")
		m._along.append(Vector2(from, to))
	for at: Dictionary in t.array(row, "touches") if row.has("touches") else []:
		var touch: Touch = Touch.new()
		touch.tick = t.integer(at, "tick")
		touch.dust = t.num(at, "dust")
		touch.ways_deg = t.array(at, "ways_deg")
		touch.cue = StringName(t.text(at, "cue"))
		m.touches.append(touch)
	return m


## True when every per-pose list names each of the `cols` poses.
func whole() -> bool:
	return (
		_holds.size() == cols
		and _lift.size() == cols
		and _shadow.size() == cols
		and _along.size() == cols
	)


func path(art: String) -> String:
	return RivetStrips.DIR + art + "/" + strip


func owns(sheet: String) -> bool:
	return sheet.ends_with("/" + strip)


func size_of(art: String) -> float:
	return _size.get(art, 1.0)


## The run's column that goes on from the last drawing facing octant `o`, -1 where none is named.
func exit_col(art: String, o: int) -> int:
	if not _exits.has(art):
		return -1
	var by_row: Array = _exits[art]
	return int(str(by_row[RivetFrames.BASE_OCT[o]]))


## The pose at `tick`.
func col(tick: int) -> int:
	return int(_at(tick).x)


## The tick pose `pose_col` begins on, and how long it holds.
func starts(pose_col: int) -> int:
	var sum: int = 0
	for i: int in pose_col:
		sum += _holds[i]
	return sum


func hold(pose_col: int) -> int:
	return _holds[pose_col]


func along_m(tick: float) -> float:
	var at: Vector2 = _at(tick)
	return lerpf(_along[int(at.x)].x, _along[int(at.x)].y, at.y)


func lift_m(tick: float) -> float:
	return _blend(_lift, tick)


func shadow_k(tick: float) -> float:
	return _blend(_shadow, tick)


## Puts `card` on this strip's cell: pose `pose_col` for `octant`, its contact point on the origin.
func pose(card: Sprite2D, octant: int, pose_col: int, s: float) -> void:
	card.hframes = cols
	card.vframes = rows
	var mirrored: bool = rows == FACINGS
	var row: int = RigHeadCard.OCT_FRAME[octant] if mirrored else RivetFrames.BASE_OCT[octant]
	card.frame_coords = Vector2i(pose_col, row)
	card.flip_h = mirrored and RigHeadCard.OCT_FLIP[octant] == 1
	var cell: Vector2 = card.texture.get_size() / Vector2(cols, rows)
	card.offset = Vector2(-cell.x * 0.5, foot_px - cell.y)
	card.skew = 0.0
	card.global_rotation = 0.0
	card.global_scale = Vector2(s, s) / RivetWalk.RES


## The pose at `tick` (x) and how far through its hold it is (y, 0..1).
func _at(tick: float) -> Vector2:
	var left: float = maxf(tick, 0.0)
	for i: int in cols:
		if left < _holds[i] or i == cols - 1:
			return Vector2(i, clampf(left / float(_holds[i]), 0.0, 1.0))
		left -= _holds[i]
	return Vector2.ZERO


func _blend(list: PackedFloat32Array, tick: float) -> float:
	var at: Vector2 = _at(tick)
	var i: int = int(at.x)
	return lerpf(list[i], list[mini(i + 1, cols - 1)], at.y)
