extends RefCounted
## The small pictures of BarMeter (n45 bar-clear): every STEP-th pixel of every STEP-th row, what
## differs between two of them, and how that lies under the bar.

const STEP: int = 4
## Red, green and blue together must change by more than this (0..765): grain and light do not.
const CHANGE: int = 40

var wide: int = 0
var high: int = 0


func shot(view: Viewport) -> PackedByteArray:
	RenderingServer.force_draw(false)
	var img: Image = view.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	wide = int(float(img.get_width()) / STEP)
	high = int(float(img.get_height()) / STEP)
	img.resize(wide, high, Image.INTERPOLATE_NEAREST)
	return img.get_data()


## The pixels (y * width + x) that differ between two small pictures, in columns `cols.x`..`cols.y`.
func changed(a: PackedByteArray, b: PackedByteArray, cols: Vector2i) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	for y: int in high:
		for i: int in range(y * wide + cols.x, y * wide + cols.y):
			var p: int = i * 3
			var d: int = absi(a[p] - b[p]) + absi(a[p + 1] - b[p + 1]) + absi(a[p + 2] - b[p + 2])
			if d > CHANGE:
				@warning_ignore("return_value_discarded")
				out.append(i)
	return out


static func under(px: PackedInt32Array, bar: Dictionary[int, bool]) -> int:
	var n: int = 0
	for i: int in px:
		n += 1 if bar.has(i) else 0
	return n


## Per row of the small picture, the pixels as wide as the bar's paper and crest: any other band
## of that width can be judged from them afterwards.
func bands(px: PackedInt32Array) -> PackedInt32Array:
	var out: PackedInt32Array = PackedInt32Array()
	@warning_ignore("return_value_discarded")
	out.resize(high)
	var from: int = int(wide * (0.5 - BossBar.WIDTH_K * 0.5)) - int(98.0 / STEP)
	var to: int = int(wide * (0.5 + BossBar.WIDTH_K * 0.5)) + int(44.0 / STEP)
	for i: int in px:
		var x: int = i % wide
		if x >= from and x <= to:
			out[int(float(i) / wide)] += 1
	return out
