class_name PickBossIntel
extends RefCounted
## wk 02 CL-06: the pick screen's boss intel (`--boss-intel=on`, view only, default off). Before a
## boss wave the caption gains "Next: <boss>" and "Weak to: <front types> / rear: <rear types>",
## and each weapon card a TypeHintPip read against the boss's front (BossIntel.rate).

const FLAG: String = "--boss-intel"
const NO_READ: int = 99

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag


static func on() -> bool:
	return mode == &"on" if mode != &"" else LaunchArgs.value(FLAG) == "on"


## The boss of wave `next` (&"" when it is no boss wave, or the intel is off).
static func boss(waves: GauntletWaves) -> StringName:
	if not on() or waves == null:
		return &""
	return BossIntel.next_boss(waves.composer(), waves.next_wave())


## The two banner lines for `kind`, or "" for none.
static func text(kind: StringName) -> String:
	if kind == &"":
		return ""
	var key: String = String(kind).to_upper()
	if not GauntletBoss.is_boss(kind):
		key = "RANGE__KIND__%s" % key  # a real boss (--gauntlet-boss) is named as its bar names it
	var name: String = TranslationServer.translate(key)
	var lines: PackedStringArray = [
		TranslationServer.translate("GAUNTLET__NEXT_BOSS").format({"boss": name}),
		(
			TranslationServer
			. translate("GAUNTLET__WEAK_TO")
			. format(
				{
					"front": _types(BossIntel.weak_types(kind, BossIntel.FRONT)),
					"rear": _types(BossIntel.weak_types(kind, BossIntel.REAR)),
				}
			)
		),
	]
	return "\n".join(lines)


## The pip read for an offer row against `kind`'s front (NO_READ for none).
static func read(kind: StringName, row: Dictionary) -> int:
	if kind == &"" or str(row.get("kind", "")) != "weapon":
		return NO_READ
	return BossIntel.rate(kind, StringName(str(row["ref"])), BossIntel.FRONT)


static func _types(types: Array[StringName]) -> String:
	var names: PackedStringArray = []
	for t: StringName in types:
		@warning_ignore("return_value_discarded")
		names.append(TranslationServer.translate("RANGE__TYPE__%s" % String(t).to_upper()))
	return ", ".join(names) if not names.is_empty() else "-"
