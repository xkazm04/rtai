class_name KillOutlines
extends RefCounted
## n40 impact: the settled body's outline without a GPU read. A dropped gun is laid beside the
## body (GroundDropShowcase), measured from the alpha of the body's kill strip cell. Reading a
## 3690 x 2410 strip back from the GPU cost 22-25 ms on the frame of a kill (n39 PF-06b; a
## 1.5-2.7 ms polygon trace even when the pixels were kept). The polygons are baked offline into
## `kill_outlines.json` by `node tools/dev/run.mjs bake_kill_outlines` (KillOutlineCensus names the
## strips), from the same pixels with the same trace (`measure`), so placement is identical; a strip
## the table lacks, or whose size moved, falls back to the read. On by default since d40
## (ImpactN40.warm).

const PATH: String = "res://data/generated/kill_outlines.json"
const SCHEMA: String = "gtai.kill-outlines/1"
## Alpha at or over this is the body (the n39 trace's threshold).
const ALPHA: float = 0.5
const EPSILON: float = 1.0

static var _strips: Dictionary = {}
static var _loaded: bool = false
static var misses: int = 0


## The largest opaque polygon of `frame` in `image` cut into `grid`, in cell pixels from the cell's
## top-left (detached sparks and headgear dropped). [Vector2.ZERO] when the cell is empty.
static func measure(image: Image, grid: Vector2i, frame: Vector2i) -> PackedVector2Array:
	@warning_ignore("integer_division")
	var size: Vector2i = image.get_size() / grid
	var bits: BitMap = BitMap.new()
	bits.create_from_image_alpha(image.get_region(Rect2i(size * frame, size)), ALPHA)
	var largest: PackedVector2Array = [Vector2.ZERO]
	var area: float = 0.0
	for poly: PackedVector2Array in bits.opaque_to_polygons(Rect2i(Vector2i.ZERO, size), EPSILON):
		var twice_area: float = 0.0
		for i: int in poly.size():
			twice_area += poly[i - 1].cross(poly[i])
		if absf(twice_area) > area:
			area = absf(twice_area)
			largest = poly
	return largest


## `poly` (cell pixels) about the cell's centre, as GroundDropShowcase draws it.
static func centred(poly: PackedVector2Array, cell: Vector2i) -> PackedVector2Array:
	return Transform2D(0.0, -Vector2(cell) * 0.5) * poly


## The baked outline of `frame` (centred), or empty: flag off, a strip not in the table, or one
## whose size no longer matches the bake.
static func baked(tex: Texture2D, grid: Vector2i, frame: Vector2i) -> PackedVector2Array:
	if tex == null or tex.resource_path.is_empty() or not ImpactN40.warm():
		return PackedVector2Array()
	var strip: Dictionary = table().get(tex.resource_path, {})
	var size: Array = strip.get("size", [0.0, 0.0])
	var w: float = size[0]
	var h: float = size[1]
	var cells: Dictionary = strip.get("cells", {})
	var raw: String = str(cells.get(cell_key(grid, frame), ""))
	if raw.is_empty() or Vector2i(roundi(w), roundi(h)) != Vector2i(tex.get_size()):
		misses += 1
		return PackedVector2Array()
	@warning_ignore("integer_division")
	return centred(decode(raw), Vector2i(tex.get_size()) / grid)


## "<cols>x<rows>:<x>,<y>".
static func cell_key(grid: Vector2i, frame: Vector2i) -> String:
	return "%dx%d:%d,%d" % [grid.x, grid.y, frame.x, frame.y]


## The polygon's integer corners as base64 little-endian int16 pairs (BitMap traces on pixel
## corners, and a cell is far under 32768 px).
static func encode(poly: PackedVector2Array) -> String:
	var bytes: PackedByteArray = PackedByteArray()
	@warning_ignore("return_value_discarded")
	bytes.resize(poly.size() * 4)
	for i: int in poly.size():
		bytes.encode_s16(i * 4, roundi(poly[i].x))
		bytes.encode_s16(i * 4 + 2, roundi(poly[i].y))
	return Marshalls.raw_to_base64(bytes)


static func decode(raw: String) -> PackedVector2Array:
	var bytes: PackedByteArray = Marshalls.base64_to_raw(raw)
	var out: PackedVector2Array = PackedVector2Array()
	@warning_ignore("return_value_discarded")
	out.resize(bytes.size() >> 2)
	for i: int in out.size():
		out[i] = Vector2(bytes.decode_s16(i * 4), bytes.decode_s16(i * 4 + 2))
	return out


## path -> {md5, size, cells}; parsed once (FightWarm asks at a fight's attach, behind the load).
static func table() -> Dictionary:
	if not _loaded:
		_loaded = true
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
		var d: Dictionary = parsed if parsed is Dictionary else {}
		var strips: Variant = d.get("strips", {})
		_strips = strips if d.get("schema", "") == SCHEMA and strips is Dictionary else {}
	return _strips


## Parses the table now when the pass is on (FightWarm.attach: behind the load, not at a kill).
static func warm() -> void:
	if ImpactN40.warm():
		@warning_ignore("return_value_discarded")
		table()


## Drops the parsed table (tests).
static func reset() -> void:
	_loaded = false
	_strips = {}
	misses = 0
