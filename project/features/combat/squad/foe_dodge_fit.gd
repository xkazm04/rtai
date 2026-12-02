class_name FoeDodgeFit
extends RefCounted
## wk03 CB-14: `--foe-dodge=fit` applies enemies.json `foe_dodge_fit` (weapon id -> fields) to the
## roster's weapons at load: today the warden's pole (the `shove` row, which the shield robot's
## slab never reads: FoeShield has its own FoeShoveZone) gets a drawn half-width, so a Rivet whose
## body is outside the drawn pole is not hit (the legacy +-60 degree cone hit him 5 times in the
## sidestep table). `off` (default) is the rows as written.

const FLAG: String = "--foe-dodge"
const FIELDS: Array[String] = ["hit_half_width_m"]

## Tests and dev trials: &"fit" / &"off" overrides the launch flag; &"" reads it.
static var mode: StringName = &""


static func on() -> bool:
	if mode != &"":
		return mode == &"fit"
	return LaunchArgs.value(FLAG) == "fit"


## Applies the block of table `t` to `roster`'s weapon rows when on.
static func apply(roster: EnemyRoster, t: DataTable) -> void:
	if not on() or not t.raw.has("foe_dodge_fit"):
		return
	var block: Dictionary = t.object(t.raw, "foe_dodge_fit")
	for wid: String in block:
		var w: EnemyRoster.Weapon = roster.weapons.get(StringName(wid))
		var row: Dictionary = t.object(block, wid)
		if w == null:
			continue
		for key: String in FIELDS:
			if row.has(key):
				w.set(key, t.num(row, key))
