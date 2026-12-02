class_name CastCards
extends RefCounted
## Whole-figure art by archetype and camera pitch. The enabled field selects the cast in both LODs.

const TABLE: String = "res://data/tables/cast_cards.json"
const SCHEMA: String = "gtai.cast_cards/1"
static var _library: CastCards

var _by_id: Dictionary[StringName, Dictionary] = {}


class Sheets:
	extends RefCounted
	var archetype: String
	var body_scale: float = 1.0
	## The +- share of the per-actor build variety (table `build_jitter`; absent = the crowd's).
	var build_jitter: float = StreetCrowdCards.SCALE_VAR
	var walk: String
	var run: String
	var attack: String
	var stomp: String
	## wk 05 GA-19: the close strike (04 AI-02), RiotAttackCard's 5 x 4 layout ("" = none).
	var strike: String
	var hit: String
	var fall: String

	## The card's drawn scale for one actor: its row's body_scale times the build variety.
	func scale_of(actor_id: int) -> float:
		return (1.0 + build_jitter * StreetCrowdCards.vary(actor_id, 3)) * body_scale


static func current(id: StringName) -> Sheets:
	var mode: ViewMode = ViewMode.shared()
	return shipped().lookup(id, mode.art) if mode.cards else null


static func shipped() -> CastCards:
	if _library == null:
		_library = from_table(DataTable.open(TABLE, SCHEMA))
	return _library


static func from_table(table: DataTable) -> CastCards:
	var result: CastCards = CastCards.new()
	var entries: Dictionary = table.object(table.raw, "archetypes")
	var jitter: float = StreetCrowdCards.SCALE_VAR
	if table.raw.has("build_jitter"):
		jitter = table.num(table.raw, "build_jitter")
	for key: String in entries:
		var row: Dictionary = table.object(entries, key)
		if table.text(row, "id") != key or not row.get("enabled") is bool:
			Log.error("cast", "invalid cast card row %s" % key)
			return CastCards.new()
		var pitches: Dictionary[String, Sheets] = {}
		for pitch: String in ["p55", "p70"]:
			var paths: Dictionary = table.object(row, pitch)
			pitches[pitch] = _sheets(table, paths, pitch)
			pitches[pitch].archetype = key
			pitches[pitch].build_jitter = jitter
			if row.has("body_scale"):
				pitches[pitch].body_scale = table.num(row, "body_scale")
		if row.enabled:
			result._by_id[StringName(key)] = pitches
	if not table.ok():
		Log.error("cast", "; ".join(table.errors()))
		return CastCards.new()
	return result


func lookup(id: StringName, pitch: String) -> Sheets:
	if not _by_id.has(id):
		return null
	return _by_id[id].get(pitch)


static func _sheets(table: DataTable, row: Dictionary, pitch: String) -> Sheets:
	var out: Sheets = Sheets.new()
	var dir: String = RigHeadCard.ART_DIR + pitch + "/"
	var walk: String = table.text(row, "armed_walk")
	if walk == CastWardenAnchors.FOUR:
		walk = CastWardenAnchors.WALK
	if walk == CastLancerAnchors.FOUR:
		walk = CastLancerAnchors.WALK
	if walk == CastGunnerAnchors.FOUR:
		walk = CastGunnerAnchors.WALK
		out.run = dir + CastGunnerAnchors.RUN_EIGHT
	if walk in [CastThugAnchors.FOUR, CastThugAnchors.EIGHT]:
		walk = CastThugAnchors.WALK
	if walk == CastContractorAnchors.FOUR:
		walk = CastContractorAnchors.WALK
		out.run = dir + CastContractorAnchors.RUN_EIGHT
	out.walk = dir + (StreetMulroneyAnchors.WALK if walk == StreetMulroneyAnchors.FOUR else walk)
	out.attack = dir + table.text(row, "attack")
	out.stomp = dir + table.text(row, "stomp") if row.has("stomp") else ""
	out.strike = dir + table.text(row, "strike") if row.has("strike") else ""
	out.hit = dir + table.text(row, "hit")
	out.fall = dir + table.text(row, "fall")
	return out


static func painted_ink(path: String) -> bool:
	var file: String = path.get_file()
	return file == StreetMulroneyHit.HIT or file.begins_with("appliance_warden_")


static func anchored(path: String) -> bool:
	return CastCardKinds.anchored(path)


static func padded(path: String) -> bool:
	return CastCardKinds.padded(path)
