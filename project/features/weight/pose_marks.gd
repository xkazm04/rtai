class_name PoseMarks
extends RefCounted
## n43 weight (render only): where the limbs are in every drawing of a boss or a machine
## (data/tables/pose_marks.json, read off the sheets by hand). A sheet names its marks (the
## head, both hands, the hem or the feet, ...) and gives each cell the box of its ink and one point
## a mark, in pixels of the cell. PoseCarry moves the marks, PoseMesh bends the drawing to them.

const PATH: String = "res://data/tables/pose_marks.json"
const SCHEMA: String = "gtai.pose_marks/1"

static var _sheets: Dictionary[String, PoseMarks] = {}
static var _read: bool = false

var cols: int = 1
var lines: int = 1
## The cell's size (px).
var cell: Vector2 = Vector2.ZERO
## How fast each mark follows the body (1 = with it; under 1 it trails: a cape, a muzzle).
var pace: PackedFloat32Array = []
## How far a limb may leave the stiff piece, as a share of PoseSettle.LEASH_K: a door does not bend.
var give: float = 1.0
## Marks that change places when the drawing is mirrored: [left, right, left, right, ...].
var pairs: PackedInt32Array = []
var _boxes: Array[Rect2] = []
var _points: Array[PackedVector2Array] = []
var _meshes: Dictionary[int, PoseMesh] = {}


## The marks of the sheet at `path` (a texture's resource_path), or null: it has none.
static func of(path: String) -> PoseMarks:
	if not _read:
		_read = true
		_load(DataTable.open(PATH, SCHEMA))
	return _sheets.get(path)


static func paths() -> PackedStringArray:
	@warning_ignore("return_value_discarded")
	of("")
	return PackedStringArray(_sheets.keys())


static func _load(table: DataTable) -> void:
	for path: String in table.object(table.raw, "sheets"):
		var row: Dictionary = table.object(table.object(table.raw, "sheets"), path)
		var m: PoseMarks = PoseMarks.new()
		m.cols = table.integer(row, "cols")
		m.lines = table.integer(row, "lines")
		var size: PackedFloat32Array = _floats(row, "cell")
		m.cell = Vector2(size[0], size[1])
		m.pace = _floats(row, "pace")
		m.give = float(str(row.get("give", 1.0)))
		for i: float in _floats(row, "pairs"):
			m.pairs.append_array([int(i)])
		var cells: Array = row.get("cells", [])
		for flat: String in cells:
			m._add(PackedFloat32Array(Array(flat.split_floats(" ", false))))
		_sheets[path] = m
	if not table.ok():
		Log.error("weight", "pose_marks: %s" % "; ".join(table.errors()))


static func _floats(row: Dictionary, key: String) -> PackedFloat32Array:
	var list: Array = row.get(key, [0, 0])
	return PackedFloat32Array(list)


## One cell: x0, y0, x1, y1 of its ink, then x, y of each mark.
func _add(flat: PackedFloat32Array) -> void:
	_boxes.append(Rect2(flat[0], flat[1], flat[2] - flat[0], flat[3] - flat[1]))
	var out: PackedVector2Array = []
	for i: int in range(4, flat.size(), 2):
		out.append_array([Vector2(flat[i], flat[i + 1])])
	_points.append(out)


func has(at: Vector2i) -> bool:
	return at.x >= 0 and at.x < cols and at.y >= 0 and at.y * cols + at.x < _points.size()


func points(at: Vector2i) -> PackedVector2Array:
	return _points[at.y * cols + at.x]


func box(at: Vector2i) -> Rect2:
	return _boxes[at.y * cols + at.x]


## The mesh that bends cell `at` through its marks (built the first time it is asked for).
func mesh(at: Vector2i) -> PoseMesh:
	var i: int = at.y * cols + at.x
	if not _meshes.has(i):
		_meshes[i] = PoseMesh.new(
			_boxes[i], _points[i], Vector2(at) * cell, cell * Vector2(cols, lines)
		)
	return _meshes[i]


## Mirrored, his left hand is drawn where his right was: which mark of `was` each mark of `now`
## carries on from, whichever is the shorter way for the pair.
func traded(was: PackedVector2Array, now: PackedVector2Array) -> PackedInt32Array:
	var order: PackedInt32Array = PackedInt32Array(range(now.size()))
	for i: int in range(0, pairs.size(), 2):
		var a: int = pairs[i]
		var b: int = pairs[i + 1]
		var own: float = was[a].distance_to(now[a]) + was[b].distance_to(now[b])
		if was[a].distance_to(now[b]) + was[b].distance_to(now[a]) < own:
			order[a] = b
			order[b] = a
	return order
