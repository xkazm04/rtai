extends SceneTree
## w07 VC-12 city arena audit (dev tool, dev/ is not exported): generates every chunk in memory
## (CityGen.from_tables, no bake, no cache) and measures each 64 m street period window and each
## zone as a fight space (CityAuditCore, CityAuditSpaces): walkable m2 by kind, solid cover pieces
## per 100 m2 walkable and per 10 m of sidewalk, parked cars per 100 m of kerb, straight open
## sight lines over walk cells, enclosed spaces with their entrances and dead ends. Writes
## <out>.json (gtai.city-audit/1) and <out>.png (cover per 100 m2 per window, 8 px each, zone
## borders white). Every measure is clipped to its 64 m window (CityAuditCore).
## Usage: godot --headless --path project -s res://dev/sim/city_audit.gd -- --out=<abs path
## without extension> [--zone=<zone id>] [--district=<a district json, a dry run of new keys>]
## [--openings=off (w07 VC-13 A/B: no alley or court anywhere)]

const KNOWN_FLAGS: Array[String] = ["--out", "--zone", "--district", "--openings"]
const DISTRICT: String = "res://data/tables/city_district.json"
const TEXTURES: String = "res://data/tables/city_textures.json"
const PX: int = 8
## Cover pieces per 100 m2: COVER_LOW and below draws dark blue, COVER_TOP and above full yellow
## (the v35 windows run 1.2 to 3.7).
const COVER_LOW: float = 1.0
const COVER_TOP: float = 4.0


func _initialize() -> void:
	var opts: Dictionary = _args()
	if opts.is_empty() or not opts.has("--out"):
		printerr("city_audit: --out=<path without extension> is required")
		quit(2)
		return
	CityOpenings.off = str(opts.get("--openings", "on")) == "off"  # VC-13 A/B: the v35 layout
	var g: CityGen = CityGen.from_tables(str(opts.get("--district", DISTRICT)), TEXTURES)
	var m: CityAuditMap = CityAuditMap.from_gen(g)
	var only: StringName = StringName(str(opts.get("--zone", "")))
	var blocks: Array[Dictionary] = []
	var per: int = SimConst.CITY_CHUNKS * 2
	var period_m: int = CityGen.PERIOD * int(SimConst.TILE_M)
	for by: int in per:
		for bx: int in per:
			var zone: StringName = m.zone_at(bx * period_m + 44, by * period_m + 44)
			if only != &"" and zone != only:
				continue
			var r: Rect2i = Rect2i(bx * period_m, by * period_m, period_m, period_m)
			var d: Dictionary = CityAuditCore.region(m, r)
			d["bx"] = bx
			d["by"] = by
			d["zone"] = str(zone)
			blocks.append(d)
	var out: String = str(opts["--out"])
	var doc: Dictionary = {
		"schema": "gtai.city-audit/1",
		"generator_version": CityGen.GENERATOR_VERSION,
		"zone_filter": str(only),
		"zones": CityAuditSummary.zones(blocks),
		"blocks": blocks,
	}
	var f: FileAccess = FileAccess.open(out + ".json", FileAccess.WRITE)
	var stored: bool = f != null and f.store_string(JSON.stringify(doc, "", true) + "\n")
	if f != null:
		f.close()
	var err: Error = _heat(blocks, per).save_png(out + ".png")
	printerr("city_audit: %d windows, wrote %s.json and .png (png %d)" % [blocks.size(), out, err])
	quit(0 if stored and err == OK else 1)


func _heat(blocks: Array[Dictionary], per: int) -> Image:
	var img: Image = Image.create_empty(per * PX, per * PX, false, Image.FORMAT_RGB8)
	img.fill(Color(0.02, 0.02, 0.02))
	var zone_of: Dictionary[Vector2i, String] = {}
	for d: Dictionary in blocks:
		var bx: int = d["bx"]
		var by: int = d["by"]
		var walk: int = d["walk_total_m2"]
		var cover: int = d["cover"]
		zone_of[Vector2i(bx, by)] = d["zone"]
		var k: float = inverse_lerp(COVER_LOW, COVER_TOP, cover * 100.0 / maxf(walk, 1.0))
		k = clampf(k, 0.0, 1.0)
		var c: Color = Color(0.08, 0.1, 0.2).lerp(Color(1.0, 0.85, 0.2), k)
		img.fill_rect(Rect2i(bx * PX, by * PX, PX, PX), c)
	for at: Vector2i in zone_of:
		for step: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
			var o: Vector2i = at + step
			if zone_of.has(o) and zone_of[o] != zone_of[at]:
				var line: Rect2i = (
					Rect2i(o.x * PX, o.y * PX, 1, PX)
					if step == Vector2i.RIGHT
					else Rect2i(o.x * PX, o.y * PX, PX, 1)
				)
				img.fill_rect(line, Color.WHITE)
	return img


## The args after `--` through ArenaArgs; {} on an unknown flag or a flag without a value.
func _args() -> Dictionary:
	var a: ArenaArgs = ArenaArgs.parse()
	var opts: Dictionary = {}
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag) or a.text(flag) == "":
			printerr("city_audit: unknown arg %s" % flag)
			return {}
		opts[flag] = a.text(flag)
	return opts
