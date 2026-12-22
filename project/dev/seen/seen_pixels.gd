extends RefCounted
## n44 seen: compares two reads of the same still frame (seen_meter.gd).

## A pixel answers the tint when a channel moves this much (of 255).
const STEP: int = 14


static func moved(a: Image, b: Image, box: Rect2i) -> PackedByteArray:
	var pa: PackedByteArray = _bytes(a, box)
	var pb: PackedByteArray = _bytes(b, box)
	var out: PackedByteArray = []
	var n: int = pa.size() / 3
	@warning_ignore("return_value_discarded")
	out.resize(n)
	for i: int in n:
		var k: int = i * 3
		var d: int = maxi(absi(pa[k] - pb[k]), absi(pa[k + 1] - pb[k + 1]))
		out[i] = 1 if maxi(d, absi(pa[k + 2] - pb[k + 2])) >= STEP else 0
	return out


static func _bytes(image: Image, box: Rect2i) -> PackedByteArray:
	var part: Image = image.get_region(box)
	part.convert(Image.FORMAT_RGB8)
	return part.get_data()


static func share(mask: PackedByteArray, seen: PackedByteArray, n: int) -> float:
	var hit: int = 0
	for i: int in mask.size():
		hit += mask[i] & seen[i]
	return snappedf(float(hit) / float(n), 0.001)


static func either(a: PackedByteArray, b: PackedByteArray) -> PackedByteArray:
	var out: PackedByteArray = a.duplicate()
	for i: int in out.size():
		out[i] |= b[i]
	return out
