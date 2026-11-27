class_name FlashStats
extends RefCounted
## n33 03i: the struck figure's pixels in a crop (where it differs from the same crop drawn without
## it): their mean luma and the share that is near-black.

## A pixel is the figure's where any channel differs from the plate by this much.
const DIFF: float = 0.08
const BLACK: float = 0.15
## The hit flash look under the arm `--tint` (dev only): `print` leaves the shipped tint material,
## `raw` makes it draw the card's own art (no flash), `card` the lifted drawing (InkHit flash).
const LINE_SHADER: String = "res://features/combat/hit_feel/ink_line.gdshader"
const CARD_LIFT: float = 0.6


static func read(shown: Image, plate: Image) -> Dictionary:
	var n: int = 0
	var dark: int = 0
	var sum: float = 0.0
	for y: int in shown.get_height():
		for x: int in shown.get_width():
			var a: Color = shown.get_pixel(x, y)
			var b: Color = plate.get_pixel(x, y)
			var d: float = maxf(maxf(absf(a.r - b.r), absf(a.g - b.g)), absf(a.b - b.b))
			if d < DIFF:
				continue
			var l: float = a.r * 0.299 + a.g * 0.587 + a.b * 0.114
			n += 1
			sum += l
			dark += 1 if l < BLACK else 0
	var k: float = 1.0 / float(maxi(n, 1))
	return {"px": n, "luma": snappedf(sum * k, 0.001), "black": snappedf(dark * k, 0.001)}


static func dress_tint(arm: String) -> void:
	if arm == "print":
		return
	var m: ShaderMaterial = PartMaterials.get_mat(PartMaterials.PartKind.PART, true, 0)
	m.shader = load(LINE_SHADER) as Shader
	m.set_shader_parameter("hit_edge", 0.0)
	m.set_shader_parameter("cells", Vector2.ONE)
	m.set_shader_parameter("flash", CARD_LIFT if arm == "card" else 0.0)
