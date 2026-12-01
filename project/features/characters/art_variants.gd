class_name ArtVariants
extends RefCounted
## 05 GA-10: every sheet swap ships with an in-game before. A row of data/tables/art_variants.json
## names variant PNGs for shipped ones; `--art-<id>=on|off` (the row's `default` otherwise) picks
## it. An active row's variants take over the shipped paths in the resource cache before any card
## loads, so load(), load_threaded_request() and every `texture.resource_path` comparison see the
## variant under the shipped name. A preloaded constant keeps the shipped pixels: route a sheet
## through a path load before giving it a variant row. The guard refuses a variant whose size,
## grid or sole rows differ from the shipped sheet (a row with `anchors` names its own marks).

const TABLE: String = "res://data/tables/art_variants.json"
const SCHEMA: String = "gtai.art-variants/1"
const PREFIX: String = "--art-"
const ALPHA_SOLID: float = 0.5

## The resource cache holds no reference: a variant nobody holds would drop out of it at once.
static var _held: Array[Texture2D] = []


static func load_rows(path: String = TABLE) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var t: DataTable = DataTable.open(path, SCHEMA)
	if not t.ok():
		Log.warn("art", "art variants: %s" % ", ".join(t.errors()))
		return rows
	for row: Dictionary in t.raw.get("rows", []):
		rows.append(row)
	return rows


## The flag for a row id: plasma_blade -> --art-plasma-blade.
static func flag_of(id: String) -> String:
	return PREFIX + id.replace("_", "-")


## Which rows are on: each row's default, then `--art-<id>=on|off` from `args`.
static func picks(rows: Array[Dictionary], args: PackedStringArray) -> Dictionary[String, bool]:
	var out: Dictionary[String, bool] = {}
	for row: Dictionary in rows:
		var id: String = row["id"]
		out[id] = row.get("default", "off") == "on"
		for arg: String in args:
			if arg == flag_of(id) + "=on" or arg == flag_of(id):
				out[id] = true
			elif arg == flag_of(id) + "=off":
				out[id] = false
	return out


## Applies every picked row; returns one line per refused file (the shipped sheet then stays).
static func apply(rows: Array[Dictionary], on: Dictionary[String, bool]) -> PackedStringArray:
	var refused: PackedStringArray = []
	for row: Dictionary in rows:
		if not on.get(row["id"], false):
			continue
		var files: Dictionary = row["files"]
		for shipped: String in files:
			var variant: String = files[shipped]
			var why: String = _take(shipped, variant, row)
			if not why.is_empty():
				@warning_ignore("return_value_discarded")
				refused.append("%s %s: %s" % [row["id"], shipped.get_file(), why])
				Log.warn("art", "art variant refused: " + refused[-1])
	return refused


## Gives the shipped sheets back their own pixels: the variants leave the cache, so the next
## load reads the shipped file (tests; a node already holding a variant keeps drawing it).
static func restore() -> void:
	for mine: Texture2D in _held:
		mine.resource_path = ""
	_held.clear()


static func _take(shipped: String, variant: String, row: Dictionary) -> String:
	if not ResourceLoader.exists(shipped) or not ResourceLoader.exists(variant):
		return "missing file"
	var mine: Texture2D = ResourceLoader.load(variant, "", ResourceLoader.CACHE_MODE_IGNORE)
	var own: Texture2D = ResourceLoader.load(shipped, "", ResourceLoader.CACHE_MODE_IGNORE)
	var why: String = check(_image(own), _image(mine), row)
	if why.is_empty():
		mine.take_over_path(shipped)
		_held.append(mine)
	return why


## The guard: "" when `variant` may stand in for `shipped` under `row`.
static func check(shipped: Image, variant: Image, row: Dictionary) -> String:
	if shipped == null or variant == null:
		return "unreadable"
	if row.get("anchors", false):
		return ""
	var grid: Vector2i = _grid(row)
	var pad_v: float = row.get("tall_pad", 0.0)
	var pad: int = roundi(pad_v)
	if variant.get_width() != shipped.get_width():
		return "width %d, shipped %d" % [variant.get_width(), shipped.get_width()]
	if variant.get_height() != shipped.get_height() + pad * grid.y:
		return "height %d, shipped %d + pad %d" % [variant.get_height(), shipped.get_height(), pad]
	for v: int in grid.y:
		for h: int in grid.x:
			var a: int = _sole(shipped, grid, Vector2i(h, v))
			var b: int = _sole(variant, grid, Vector2i(h, v))
			if a != b:
				return "cell %d,%d sole row %d px over the cell foot, shipped %d" % [h, v, b, a]
	return ""


static func _grid(row: Dictionary) -> Vector2i:
	var g: Array = row.get("grid", [1, 1])
	var h: float = g[0]
	var v: float = g[1]
	return Vector2i(roundi(h), roundi(v))


## The lowest solid row of a cell, counted up from the cell's bottom edge (-1 if empty).
static func _sole(img: Image, grid: Vector2i, cell: Vector2i) -> int:
	var w: int = img.get_width() / grid.x
	var h: int = img.get_height() / grid.y
	for up: int in h:
		var y: int = cell.y * h + h - 1 - up
		for x: int in range(cell.x * w, cell.x * w + w):
			if img.get_pixel(x, y).a >= ALPHA_SOLID:
				return up
	return -1


static func _image(tex: Texture2D) -> Image:
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img != null and img.is_compressed():
		@warning_ignore("return_value_discarded")
		img.decompress()
	return img
