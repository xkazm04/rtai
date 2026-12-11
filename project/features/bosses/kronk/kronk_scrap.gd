class_name KronkScrap
extends RefCounted
## First-pass scrap shapes for Kronk's halo and heaps (KronkDraw): a car door, a wheel, a
## girder, a torn plate; a heap is a pile of them on a dark mound. Everything is in the caller's
## px and colours (this file names no palette). Render only.

const KINDS: int = 4
const STEEL: Color = Color("#8E8B86")
const RUST: Color = Color("#8A5A32")
const RUST_DARK: Color = Color("#4F3320")
const GLASS: Color = Color("#5E6E72")


## One piece of scrap of `kind` (0..KINDS-1) at `at`, radius `r` px, turned by `turn` radians.
static func piece(
	ci: CanvasItem, at: Vector2, r: float, turn: float, kind: int, ink: Color
) -> void:
	var art: Texture2D = KronkArt.tex(StringName("scrap_%d" % posmod(kind, KINDS)))
	if art != null:
		KronkArt.stamp(ci, art, at, r * 2.6, Vector2(turn, ink.a))
		return
	ci.draw_set_transform(at, turn, Vector2.ONE)
	match posmod(kind, KINDS):
		0:  # a car door: a panel with its window
			ci.draw_rect(Rect2(-r * 1.1, -r * 0.8, r * 2.2, r * 1.6), ink)
			ci.draw_rect(Rect2(-r * 0.95, -r * 0.65, r * 1.9, r * 1.3), RUST)
			ci.draw_rect(Rect2(-r * 0.75, -r * 0.5, r * 0.9, r * 0.55), GLASS)
		1:  # a wheel
			ci.draw_circle(Vector2.ZERO, r, ink)
			ci.draw_circle(Vector2.ZERO, r * 0.55, STEEL)
			ci.draw_circle(Vector2.ZERO, r * 0.2, ink)
		2:  # a girder
			ci.draw_rect(Rect2(-r * 1.4, -r * 0.4, r * 2.8, r * 0.8), ink)
			ci.draw_rect(Rect2(-r * 1.25, -r * 0.25, r * 2.5, r * 0.5), STEEL.darkened(0.2))
			ci.draw_line(Vector2(-r * 1.2, 0.0), Vector2(r * 1.2, 0.0), ink, 2.0)
		_:  # a torn plate
			var pts: Array[Vector2] = []
			var inner: Array[Vector2] = []
			for i: int in 5:
				var k: float = 0.75 + 0.25 * absf(sin(float(i) * 2.1 + float(kind)))
				pts.append(Vector2.from_angle(TAU * float(i) / 5.0) * r * 1.1 * k)
				inner.append(pts[i] * 0.74)
			ci.draw_colored_polygon(PackedVector2Array(pts), ink)
			ci.draw_colored_polygon(PackedVector2Array(inner), RUST_DARK.lightened(0.15))
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## A scrap heap filling `box` (px): a dark mound with pieces of scrap piled on it.
static func heap(ci: CanvasItem, box: Rect2, ink: Color) -> void:
	var c: Vector2 = box.get_center()
	var half: Vector2 = box.size * 0.5
	var mound: Array[Vector2] = []
	var top: Array[Vector2] = []
	for i: int in 10:
		var k: float = 0.86 + 0.14 * sin(float(i) * 2.7 + box.position.x * 0.01)
		var dir: Vector2 = Vector2.from_angle(TAU * float(i) / 10.0)
		mound.append(c + Vector2(dir.x * half.x, dir.y * half.y) * 1.08 * k)
		top.append(c + Vector2(dir.x * half.x, dir.y * half.y) * 0.94 * k)
	ci.draw_colored_polygon(PackedVector2Array(mound), ink)
	ci.draw_colored_polygon(PackedVector2Array(top), RUST_DARK)
	var r: float = minf(half.x, half.y) * 0.42
	for i: int in 5:
		var off: Vector2 = Vector2.from_angle(float(i) * 2.4 + box.position.y * 0.01)
		var at: Vector2 = c + Vector2(off.x * half.x, off.y * half.y) * 0.5 - Vector2(0.0, r * 0.4)
		piece(ci, at, r, float(i) * 1.3, i + int(box.position.x), ink)
