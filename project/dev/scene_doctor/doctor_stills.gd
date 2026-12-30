class_name DoctorStills
extends RefCounted
## One small picture a finding, cut from the frame it was seen on, with the spot in a frame. For
## a thing that comes or goes: the frame before beside the frame after.

const CUT: Vector2i = Vector2i(480, 320)
const MARK: Color = Color(0.1, 1.0, 0.35)
const GAP: int = 6

var _before: Image = null


## After the sampled frame is drawn: the stills of the findings that are new on it.
func take(now: Image, fresh: Array[DoctorFinding], eyes: DoctorEyes) -> void:
	for f: DoctorFinding in fresh:
		var size: Vector2 = Vector2(now.get_size())
		var at: Vector2 = eyes.to_pixel(f.place, size)
		var edge: Vector2 = eyes.to_pixel(f.place + Vector2.ONE * f.radius_m, size)
		f.still = _cut(now, at, (edge - at).abs())
		if f.pair and _before != null:
			f.still = _beside(_cut(_before, at, (edge - at).abs()), f.still)
	_before = now


static func _cut(from: Image, at: Vector2, half: Vector2) -> Image:
	var size: Vector2i = from.get_size()
	var corner: Vector2i = (Vector2i(at) - CUT / 2).clamp(Vector2i.ZERO, size - CUT)
	var out: Image = from.get_region(Rect2i(corner, CUT))
	out.convert(Image.FORMAT_RGB8)
	var box: Rect2i = Rect2i(Vector2i(at - half) - corner, Vector2i(half * 2.0))
	_frame(out, box.intersection(Rect2i(Vector2i.ZERO, CUT)))
	return out


static func _frame(on: Image, box: Rect2i) -> void:
	if not box.has_area():
		return
	var w: int = box.size.x
	var h: int = box.size.y
	for strip: Rect2i in [
		Rect2i(box.position, Vector2i(w, 2)),
		Rect2i(box.position + Vector2i(0, h - 2), Vector2i(w, 2)),
		Rect2i(box.position, Vector2i(2, h)),
		Rect2i(box.position + Vector2i(w - 2, 0), Vector2i(2, h))
	]:
		on.fill_rect(strip, MARK)


static func _beside(a: Image, b: Image) -> Image:
	var out: Image = Image.create_empty(CUT.x * 2 + GAP, CUT.y, false, Image.FORMAT_RGB8)
	out.fill(Color.WHITE)
	out.blit_rect(a, Rect2i(Vector2i.ZERO, CUT), Vector2i.ZERO)
	out.blit_rect(b, Rect2i(Vector2i.ZERO, CUT), Vector2i(CUT.x + GAP, 0))
	return out
