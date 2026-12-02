class_name BossTune
extends RefCounted
## wk03 CB-12: `--boss-tune=on` applies a boss row's `boss_tune` block (bosses.json) over its
## attacks at load: {"attacks": {<attack id>: {<field>: <number>}}}, fields in FIELDS. King's
## charge lane is wider (2 -> 2.6 m: the standing bot is hit 0.58, was 0.25); a dodger clears it.
## `off` (default) is the rows as written.

const FLAG: String = "--boss-tune"
const FIELDS: Array[String] = ["width_m", "radius_m", "leap_m", "arc_deg", "move_mps", "damage"]

## Tests and dev trials: &"on" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	return LaunchArgs.value(FLAG) == "on"


## Applies `row`'s boss_tune block to `spec`'s attacks when on.
static func apply(spec: BossSpec, row: Dictionary) -> void:
	if not on():
		return
	var block: Dictionary = BossAttack.opt_object(
		BossAttack.opt_object(row, "boss_tune"), "attacks"
	)
	for id: String in block:
		var a: BossAttack = spec.attacks.get(StringName(id))
		var fields: Dictionary = BossAttack.opt_object(block, id)
		if a == null:
			continue
		for key: String in FIELDS:
			if fields.has(key):
				a.set(key, BossAttack.opt(fields, key, 0.0))
