class_name PlateRun
extends RefCounted
## n34 react 05 (dev only): plate_probe's gauntlet session and its tally helpers.

const BOT_PATH: String = "res://features/gauntlet/bot/gauntlet_bot.gd"
const Entry = preload("res://dev/gauntlet/gauntlet.gd")


## The gauntlet's own street, view and cast (as Entry._open_view builds them), bot-driven.
static func open(host: Node, seed_id: int, profile: StringName) -> Entry:
	RunMemory.restore({})  # what a boss learned in the seed before
	var e: Entry = Entry.new()
	e.run.seed = seed_id
	e.run.profile = profile
	e.pilot = (load(BOT_PATH) as GDScript).new()
	e.session = GauntletSession.open_street(Events, Data, e.run, e.pilot)
	if e.session == null:
		return null
	e.pilot.configure(profile, &"random", seed_id)
	e.pilot.bind(e.run, e.session)
	e.waves = GauntletWaves.attach(e.session, e.run, e.pilot, 0)
	e.waves.manual_picks = false
	ViewMode.select("tilt70")
	host.add_child(e.session.world)
	e.view = GauntletView.new(e.session.street)
	e.view.px_per_m = 32.0
	e.view.bind(e.session.stage, CollectCallWorld.new(e.session.stage), null)
	host.add_child(e.view)
	e.cast = ArenaRigs.new()
	host.add_child(e.cast)
	@warning_ignore("return_value_discarded")
	e.cast.attach(e.session.stage, e.view, e.session.world.context())
	return e


static func close(e: Entry) -> void:
	e.session.close()
	e.session = null
	e.view.free()
	e.cast.free()
	e.free()


## Counts per victim mode: plate hits and those with no `blocked` within `grace` ticks.
static func tally(hits: Array[Dictionary], blocked: Array[Vector2i], grace: int) -> Dictionary:
	var out: Dictionary = {}
	var by_weapon: Dictionary = {}
	for h: Dictionary in hits:
		var mode: String = h["mode"]
		var id: int = h["id"]
		var tick: int = h["tick"]
		var weapon: String = h["weapon"]
		var seen: bool = false
		for b: Vector2i in blocked:
			if b.x == id and b.y >= tick and b.y <= tick + grace:
				seen = true
				break
		_bump(out, mode)
		if not seen:
			_bump(out, mode + "_skipped")
			_bump(by_weapon, "%s/%s" % [mode, weapon])
	out["skipped_by_weapon"] = by_weapon
	return out


static func _bump(d: Dictionary, key: String, by: int = 1) -> void:
	var now: int = d.get(key, 0)
	d[key] = now + by


static func sum(rows: Array[Dictionary]) -> Dictionary:
	var total: Dictionary = {}
	for r: Dictionary in rows:
		for k: String in r:
			if k == "seed" or k == "ticks":
				continue
			var v: Variant = r[k]
			if v is Dictionary:
				var into: Dictionary = total.get(k, {})
				var part: Dictionary = v
				for w: String in part:
					var n: int = part[w]
					_bump(into, w, n)
				total[k] = into
			else:
				var n: int = v
				_bump(total, k, n)
	return total


static func write(path: String, data: Dictionary) -> bool:
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return false
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	return file != null and file.store_string(JSON.stringify(data, "  ", true) + "\n")
