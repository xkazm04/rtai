class_name RangeLabels
extends Node2D
## n36 shooting range (dev only): each dummy's name and readout on a small ink plate on its row's
## far side (over the north row's heads, under the south row's feet: Rivet works between the rows,
## so a plate never covers him), drawn in screen space (projected as SurvivalEdgeMarks projects a
## foe). Every other post's plate sits further out so neighbours never overlap. The dummy that took
## the latest hit gets a cream rule on its side of the plate.

const FONT_PX: int = 13
const LINE_PX: float = 15.0
const ABOVE_M: float = 2.4
const BELOW_M: float = 0.8
const STAGGER_M: float = 2.4
const PLATE: Color = Color(0.090, 0.075, 0.106, 0.82)
const POOR: Color = Color(0.62, 0.60, 0.58)

var dummies: RangeDummies
var floor_view: Node2D


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if dummies == null or floor_view == null:
		return
	var projection: Transform2D = floor_view.get_global_transform_with_canvas()
	var font: Font = ThemeDB.fallback_font
	var latest: RangePost = dummies.latest()
	for i: int in dummies.posts.size():
		var post: RangePost = dummies.posts[i]
		var south: bool = post.at.y > 0.0
		var off: float = (
			(BELOW_M if south else -ABOVE_M)
			+ (STAGGER_M if i % 2 == 1 else 0.0) * (1.0 if south else -1.0)
		)
		var anchor: Vector2 = projection * Ink.px(post.at + Vector2(0.0, off))
		_plate(font, anchor, post, post == latest, south)


func _plate(font: Font, anchor: Vector2, post: RangePost, latest: bool, down: bool) -> void:
	var text: PackedStringArray = RangeRead.lines(post)
	var width: float = 0.0
	for line: String in text:
		width = maxf(width, font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_PX).x)
	var tall: float = LINE_PX * text.size() + 8.0
	var top: float = 0.0 if down else tall
	var box: Rect2 = Rect2(anchor - Vector2(width * 0.5 + 6.0, top), Vector2(width + 12.0, tall))
	draw_rect(box, PLATE)
	if latest:  # the rule on the dummy's side of the plate
		var rule_y: float = box.position.y if down else box.end.y - 2.0
		draw_rect(Rect2(box.position.x, rule_y, box.size.x, 2.0), Ink.CREAM)
	for j: int in text.size():
		var at: Vector2 = box.position + Vector2(6.0, 4.0 + LINE_PX * (j + 1) - 3.0)
		draw_string(font, at, text[j], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_PX, _colour(post, j))


## The rating line (the third) reads in its own tone; the rest in cream.
static func _colour(post: RangePost, line: int) -> Color:
	if line != 2:
		return Ink.CREAM if line == 0 else Color(Ink.CREAM, 0.85)
	if post.last_rating == TypeHint.EFFECTIVE:
		return Ink.CREAM
	return POOR if post.last_rating == TypeHint.POOR else Color(Ink.CREAM, 0.7)
