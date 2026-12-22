class_name PoseDrawing
extends RefCounted
## n43 weight (render only): one drawing as a body shows it this tick: the sheet, the cell, and
## where a pixel of that cell lands on the body (`place`: cell px to px about his ground point,
## the lean, the squash and the mirror in it).

var tex: Texture2D = null
var path: String = ""
var cell: Vector2i = Vector2i.ZERO
var place: Transform2D = Transform2D.IDENTITY
var mirrored: bool = false
## A walk or stand cell the gait has placed: changes among these are the gait's own business.
var stepping: bool = false
## As the drawing ahead: the ticks until it is shown (over SET_OUT, the body still loads for it).
var due: int = 0
## The global point (px) the body stands on: `place` is about it.
var ground: Vector2 = Vector2.ZERO


static func make(p_tex: Texture2D, p_cell: Vector2i, p_place: Transform2D) -> PoseDrawing:
	var d: PoseDrawing = PoseDrawing.new()
	d.tex = p_tex
	d.path = p_tex.resource_path if p_tex != null else ""
	d.cell = p_cell
	d.place = p_place
	d.mirrored = p_place.determinant() < 0.0
	return d


## A Sprite2D as it stands, about the point `ground` (global px).
static func of_sprite(card: Sprite2D, on: Vector2) -> PoseDrawing:
	var into: Transform2D = Transform2D(0.0, -on) * card.global_transform * local(card)
	var d: PoseDrawing = make(card.texture, card.frame_coords, into)
	d.ground = on
	return d


## A pixel of the sprite's cell to the sprite's own space.
static func local(card: Sprite2D) -> Transform2D:
	var size: Vector2 = card.texture.get_size() / Vector2(card.hframes, card.vframes)
	var from: Vector2 = card.offset - (size * 0.5 if card.centered else Vector2.ZERO)
	if card.flip_h:
		return Transform2D(Vector2(-1.0, 0.0), Vector2(0.0, 1.0), from + Vector2(size.x, 0.0))
	return Transform2D(0.0, from)


## This drawing with another cell (of another sheet, if given) laid on the same place.
func other(p_cell: Vector2i, p_tex: Texture2D = null) -> PoseDrawing:
	return make(tex if p_tex == null else p_tex, p_cell, place)


## The row of this sheet he will strike in, `ticks` from now; null for no row.
func blow(row: int, ticks: int) -> PoseDrawing:
	if row < 0 or ticks <= 0:
		return null
	var d: PoseDrawing = other(Vector2i(cell.x, row))
	d.due = ticks
	return d


func same(d: PoseDrawing) -> bool:
	return d != null and path == d.path and cell == d.cell and mirrored == d.mirrored


func marks() -> PoseMarks:
	var m: PoseMarks = PoseMarks.of(path)
	return m if m != null and m.has(cell) else null


## Where its marks stand on the body as drawn.
func rest() -> PackedVector2Array:
	var m: PoseMarks = marks()
	return place * m.points(cell) if m != null else PackedVector2Array()
