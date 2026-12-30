class_name FightWarm
extends Node
## PF-06b: no first-use strip decode on the frame of a kill. Every deterministic worst frame found
## so far was a drawn strip loaded on the main thread the first time a body needed it (perf-city's
## held guns, n12's Rivet strips; on int-week a contractor's pistol snap, 35 ms at tick 1037). From
## data only, the strips a foe kind can show (signature_kills.json rows for that victim,
## cast_cards.json sheets, its living sheets by file name) are asked of a worker through
## StreetStrips when the kind first stands in the fight (a scan of the arena's hostiles every
## SCAN_FRAMES frames), so the death finds them decoded. Rivet's strike and gait strips warm at the
## attach. Only WHEN a decode runs moves, never a pixel. On by default (n39 verdict);
## `-- --warm-kills=off` is the before; `--strip-prefetch=off` turns every prefetch off.

const SCAN_FRAMES: int = 20
## How often (frames) the next wave's kinds are asked of BossIntel.next_kinds (no RNG drawn).
const NEXT_EVERY: int = 120
const KILLS: String = "res://data/tables/signature_kills.json"
const ENEMIES: String = "res://data/tables/enemies.json"
const CARDS: String = "res://data/tables/cast_cards.json"
const PITCHES: PackedStringArray = ["p55", "p70"]
## A street kind's file prefix where it is not its id (StreetWalkerCards rows).
const PREFIX: Dictionary[String, String] = {
	"patrol_cop": "cop_patrol_",
	"riot_cop": "cop_riot_",
}
## The sheets of a kind, by file name: walks and runs, hits, flinches and char cells, attacks,
## falls, gib grids (GibCardPieces, KillCharCells name theirs the same way).
const SHEETS: PackedStringArray = ["_walk", "_run", "_hit", "_attack", "_fall", "_gib"]
const RIVET: PackedStringArray = [RivetStrike.STRIP, RivetWalk.STRIP, RivetWalk.RUN]

static var _tables: Dictionary = {}
## Pitch -> the art folder's file names.
static var _listed: Dictionary[String, PackedStringArray] = {}

var arena: CombatArena = null
var view_art: String = ""
## A street or yard entry's GauntletWaves (its `waves`), and 02's BossIntel script once it is in the
## tree: between waves the NEXT wave's kinds warm before they spawn (their first walk and run sheets
## were the cold decodes left, four in one frame on street wave 3).
var waves: Object = null
var _warmed: Dictionary[StringName, bool] = {}
## Every enemies.json kind's strip list, worked out behind the load (attach): on street wave 3 the
## lists of three new kinds built in one frame cost a 187 ms frame (PF-06 counts run, warm on).
var _lists: Dictionary[StringName, PackedStringArray] = {}
var _frame: int = 0
var _intel: Script = null


static func enabled() -> bool:
	return LaunchArgs.on("--warm-kills")


## The fight entries' hook (FightFrames.attach): warms Rivet now and each foe kind as it first
## stands in the arena the entry keeps at `session.stage.arena` (arena, gauntlet, survival, range).
static func attach(parent: Node, given: CombatArena = null) -> void:  # n40: an arena given
	var found: Object = parent.get_indexed(^"session:stage:arena") if given == null else given
	var on: CombatArena = found as CombatArena
	if on == null or not enabled():
		return
	var w: FightWarm = FightWarm.new()
	w.name = "FightWarm"
	w.arena = on
	w.view_art = ViewMode.shared().art
	for row: Dictionary in _table(ENEMIES).get("archetypes", []):
		var kind: StringName = StringName(str(row.get("id", "")))
		w._lists[kind] = paths(kind, w.view_art)
	w.waves = parent.get("waves")
	w._intel = intel_script()
	parent.add_child(w)
	for path: String in WarmArts.rivet_paths(RIVET):  # d40: and at the boss pitch's art
		StreetStrips.prefetch(path)
	FirstKillWarm.attach(w)  # n40 impact: outlines parsed, cold files asked, shaders built


func _process(_delta: float) -> void:
	_frame += 1
	if _frame % SCAN_FRAMES != 1 or arena == null:
		return
	for h: Fighter in arena.hostiles:  # one new kind a scan: the requests spread over frames
		if h.archetype != &"" and not _warmed.has(h.archetype):
			_warm(h.archetype)
			return
	if waves != null and _frame % NEXT_EVERY == 1:
		for kind: StringName in next_kinds(_intel, waves):
			if not _warmed.has(kind):
				_warm(kind)
				return


func _warm(kind: StringName) -> void:
	_warmed[kind] = true
	RobotRigSpares.want(kind)  # d40: a robot kind's rig is built before it arrives
	for path: String in _lists[kind] if _lists.has(kind) else paths(kind, view_art):
		StreetStrips.prefetch(path)


## 02's BossIntel script when the tree has one with `next_kinds` (null until wk 02's commit lands).
static func intel_script() -> Script:
	for c: Dictionary in ProjectSettings.get_global_class_list():
		if str(c.get("class", "")) == "BossIntel":
			var s: Script = load(str(c["path"])) as Script
			for m: Dictionary in s.get_script_method_list() if s != null else []:
				if str(m.get("name", "")) == "next_kinds":
					return s
	return null


## The distinct kinds of the wave `waves` fights next (BossIntel.next_kinds), or none.
static func next_kinds(intel: Script, on: Object) -> Array[StringName]:
	var out: Array[StringName] = []
	if intel == null or on == null:
		return out
	var got: Variant = intel.call("next_kinds", on)
	if got is Array:
		for k: Variant in got:
			out.append(StringName(str(k)))
	return out


## Every strip `kind` can show under `art` (res:// paths that exist), in a fixed order.
static func paths(kind: StringName, art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	if art.is_empty():
		return out
	var files: PackedStringArray = kill_files(kind, art)
	files.append_array(card_files(kind, art))
	files.append_array(sheet_files(kind, art))
	for file: String in files:
		var path: String = StreetWalkerCards.DIR + art + "/" + file
		if not out.has(path) and ResourceLoader.exists(path):
			@warning_ignore("return_value_discarded")
			out.append(path)
	return out


## The .png files a signature kill names for victim `kind` (its variant, and the row's own files
## that carry the kind's prefix), for `art` where the row keys them by pitch.
static func kill_files(kind: StringName, art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var kills: Dictionary = _table(KILLS)
	var prefix: String = prefix_of(kind)
	for row: Dictionary in kills.get("kills", []):
		var variants: Dictionary = row.get("variants", {})
		_collect(variants.get(String(kind), {}), art, "", out)
		var own: PackedStringArray = PackedStringArray()
		var base: Dictionary = row.duplicate()
		@warning_ignore("return_value_discarded")
		base.erase("variants")
		_collect(base, art, prefix, own)
		out.append_array(own)
	return out


## The cast card sheets cast_cards.json names for `kind` under `art`.
static func card_files(kind: StringName, art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var cards: Dictionary = _table(CARDS).get("archetypes", {})
	var row: Dictionary = cards.get(String(kind), {})
	_collect(row.get(art, {}), art, "", out)
	return out


## The kind's living sheets in the art folder, found by name.
static func sheet_files(kind: StringName, art: String) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var prefix: String = prefix_of(kind)
	if not _listed.has(art):  # once a pitch, not once a kind
		_listed[art] = ResourceLoader.list_directory(StreetWalkerCards.DIR + art)
	for file: String in _listed[art]:
		if file.begins_with(prefix) and file.ends_with(".png"):
			for token: String in SHEETS:
				if file.contains(token):
					@warning_ignore("return_value_discarded")
					out.append(file)
					break
	return out


static func prefix_of(kind: StringName) -> String:
	return PREFIX.get(String(kind), String(kind) + "_")


## Appends every .png string under `node` whose name starts with `prefix` ("" = any); a branch
## keyed by a pitch other than `art` is skipped.
static func _collect(node: Variant, art: String, prefix: String, out: PackedStringArray) -> void:
	if node is String:
		var s: String = node
		if s.ends_with(".png") and s.get_file().begins_with(prefix):
			@warning_ignore("return_value_discarded")
			out.append(s.get_file())
	elif node is Dictionary:
		var d: Dictionary = node
		for key: Variant in d:
			if not (str(key) in PITCHES and str(key) != art):
				_collect(d[key], art, prefix, out)
	elif node is Array:
		for v: Variant in node:
			_collect(v, art, prefix, out)


static func _table(path: String) -> Dictionary:
	if not _tables.has(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		_tables[path] = parsed if parsed is Dictionary else {}
	return _tables[path]
