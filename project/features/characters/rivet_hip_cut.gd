extends RefCounted
## RivetHips.Cut: one half of one cell of Rivet, in the cell's texels.

## How dark an arm across the thighs is drawn: a shape in the shadow, not an arm.
const SHADE: float = 0.7
## A sheet's metal is moved this far at most.
const TONE: float = 0.3

## The collar's centre the halves join at.
var at: Vector2:
	get:
		if shipped == true_at or LaunchArgs.on(RivetHips.FLAG):
			return true_at
		return shipped
## The measured point (ZERO: nobody measured it), and the one the game used before n45.
var true_at: Vector2
var shipped: Vector2
## The same half with its `mend` outlines (RivetHips.cut hands it out with the lane on).
var mended: RefCounted
## The cell the texels come from (a legs cell may borrow its twin's).
var frame: int
## The grid the texels come from when it is not the card's own (a sibling of the same layout).
var sheet: Texture2D
var points: PackedVector2Array = []
var triangles: PackedInt32Array = []
## The first `dark` points are an arm or a mended hip kept as shade.
var dark: int = 0
## The metal of this half in this row (0-255), and of a legs sheet's helmet.
var bronze: Color
var head: Color
## The armed run's legs and helmet, for a reload or a blade (black: none).
var to: Color
var to_head: Color


func measured() -> bool:
	return true_at.x > 0.0 and true_at.y > 0.0


## The factor that brings this half's metal to `metal`.
func tone(metal: Color) -> Color:
	return Color(_level(metal.r, bronze.r), _level(metal.g, bronze.g), _level(metal.b, bronze.b))


static func _level(want: float, have: float) -> float:
	return clampf(want / maxf(have, 1.0), 1.0 - TONE, 1.0 + TONE)


func colors(tint: Color) -> PackedColorArray:
	var out: PackedColorArray = []
	for i: int in points.size():
		@warning_ignore("return_value_discarded")
		out.append(tint.darkened(SHADE) if i < dark else tint)
	return out


func add(flat: PackedFloat64Array) -> void:
	var line: PackedVector2Array = []
	for i: int in range(0, flat.size() - 1, 2):
		@warning_ignore("return_value_discarded")
		line.append(Vector2(flat[i], flat[i + 1]) + Vector2(0.5, 0.5))
	var from: int = points.size()
	for i: int in Geometry2D.triangulate_polygon(line):
		@warning_ignore("return_value_discarded")
		triangles.append(from + i)
	points.append_array(line)
