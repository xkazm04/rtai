class_name BossTrackRow
extends RefCounted
## boss_track.json. Independent of a boss script's phase swaps and duel row replacements.

const PATH: String = "res://data/tables/boss_track.json"
const SCHEMA: String = "gtai.boss_track/1"

static var _rows: Dictionary[StringName, BossTrackRow] = {}

var turn_dps: float
var lead_s: float
var lock_ticks: int
var check_ticks: int
var cut_s: float
var reset_mps: float


static func shipped(id: StringName) -> BossTrackRow:
	if _rows.is_empty():
		_rows = read(DataTable.open(PATH, SCHEMA))
	return _rows.get(id)


static func read(t: DataTable) -> Dictionary[StringName, BossTrackRow]:
	var result: Dictionary[StringName, BossTrackRow] = {}
	var rows: Dictionary = t.object(t.raw, "bosses")
	for key: String in rows:
		var row: Dictionary = t.object(rows, key)
		var cfg: BossTrackRow = BossTrackRow.new()
		cfg.turn_dps = t.num(row, "turn_dps")
		cfg.lead_s = t.num(row, "lead_s")
		cfg.lock_ticks = BossAttack.ticks(t.num(row, "lock_s"))
		cfg.check_ticks = BossAttack.ticks(t.num(row, "check_s"))
		cfg.cut_s = t.num(row, "cut_s")
		cfg.reset_mps = t.num(row, "reset_mps")
		result[StringName(key)] = cfg
	if not t.ok():
		Log.warn("bosses", "boss_track.json: %s" % ", ".join(t.errors()))
		result.clear()
	return result
