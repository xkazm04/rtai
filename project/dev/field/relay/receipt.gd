class_name RelayReceipt02
extends RefCounted
## Once every few dismantlings, a packing slip carries the robot's last words.
## Live and skipped-render runs see the same slip at the same tick.

const LINES: Array[StringName] = [
	&"RELAY__FRAGILE",
	&"RELAY__BOLTS",
	&"RELAY__WRAP",
	&"RELAY__WARRANTY",
	&"RELAY__REPAIR",
	&"RELAY__BODY",
	&"RELAY__DEAD",
	&"RELAY__PENSION"
]
const INK := Color("131a32")
const PAPER := Color("ffefd1")
const RED := Color("eb4937")

var since := -1000
var caption: String
var _index: int
var _near_left: bool


func scan(d: RelayRun02) -> void:
	var obj := d.struck
	if d.cooldown != RelayRun02.PULSE or not obj or obj.layers or obj.kind == &"boost":
		return
	if d.tick - since < 236 or obj.kind == &"relay":
		return
	caption = Loc.t(LINES[_index % LINES.size()])
	_near_left = obj.position.x > d.eye.x
	since = d.tick
	_index += 1


func show(canvas: Control, font: Font, now: int, calm: bool) -> void:
	var age := now - since
	if age < 5 or age > 86:
		return
	var side := -1. if _near_left else 1.
	var pop := 1. if calm else sin((age - 4.) * .41) * exp((4. - age) * .12) * .248 + 1.
	var lift := .0 if calm else age * .19
	var width := font.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var p := Vector2(canvas.size.x * (.5 + .296 * side), canvas.size.y * .217 - lift)
	var center := Vector2((width + 67.) * .5, 23.)
	var out := 1. - smoothstep(76., 87., age)
	var scale := minf(1., canvas.size.x * .274 / (2. * center.x))
	canvas.draw_set_transform(p, -.083 * side, Vector2.ONE * pop * scale)
	_slip(canvas, -center, out)
	var start := Vector2(-width * .5 + 15., 7.)
	canvas.draw_string(font, start, caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 21, Color(INK, out))
	canvas.draw_set_transform(Vector2.ZERO)


func _slip(canvas: Control, p: Vector2, alpha: float) -> void:
	var box := Rect2(p, -p * 2.)
	var ink := Color(INK, alpha)
	canvas.draw_rect(Rect2(p + Vector2(4, 5), box.size), ink)
	canvas.draw_rect(box, Color(PAPER, alpha))
	canvas.draw_rect(box, ink, false, 3., true)
	canvas.draw_rect(Rect2(p, Vector2(box.size.x, 5)), Color(RED, alpha))
	var strip := p + Vector2(12., 12.)
	for w: int in [2, 1, 3, 5, 2, 1]:
		canvas.draw_rect(Rect2(strip, Vector2(w, 26)), ink)
		strip.x += w + 2.
	canvas.draw_dashed_line(p + Vector2(42, 4), Vector2(p.x + 42, -p.y), ink, 1., 3., true, true)
