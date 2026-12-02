class_name BossCounter
extends RefCounted
## wk 02 CL-07: a guaranteed counter card before a boss. gauntlet.json `boss_counter`
## {enabled, face, ignore_min_wave, lookahead}; `--boss-counter=on|off` overrides `enabled`.
## When the next wave (run.wave + 1, within lookahead) is a boss wave, GauntletDraw.offer gets a
## reserve and fills one slot from the weapons BossIntel rates EFFECTIVE against it, unless a
## held weapon already is. Off = today's draw, byte for byte (no extra ticket is drawn).

const FLAG: String = "--boss-counter"
const TABLE: String = "res://data/tables/gauntlet.json"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides flag and table


## The table block with `enabled` resolved; {} when off.
static func config() -> Dictionary:
	var rules: DataTable = DataTable.open(TABLE, GauntletStreet.SCHEMA)
	var row: Dictionary = rules.raw.get("boss_counter", {})
	var on: bool = row.get("enabled", false)
	var flag: String = LaunchArgs.value(FLAG)
	if mode != &"":
		on = mode == &"on"
	elif flag != "":
		on = flag == "on"
	return row.duplicate() if on else {}


## The reserve for an offer made at `pick_wave` when Rivet fights `next` next; {} for none.
static func reserve(
	cfg: Dictionary, composer: GauntletComposer, next: int, pick_wave: int
) -> Dictionary:
	if cfg.is_empty():
		return {}
	var lookahead: int = cfg.get("lookahead", 1)
	var boss: StringName = BossIntel.next_boss(composer, next, lookahead)
	if boss == &"":
		return {}
	var face: String = cfg.get("face", "front")
	return {
		"boss": boss,
		"boss_wave": BossIntel.boss_wave(composer, next, lookahead),
		"face": StringName(face) if face != "any" else BossIntel.ANY,
		"ignore_min_wave": cfg.get("ignore_min_wave", true),
		"wave": pick_wave,
	}
