extends RefCounted
## n35 types: FoeTtkTrial over every playable gun and every melee weapon (claw + melee_weapons.json)
## x every enemy kind, front and rear, per `--damage-types` arm; median seconds of `seeds` paired
## seeds (an expired trial sorts after every kill; a censored median is null). Writes `gtai.ttk/1`
## (`rows` = the "on" arm, `rows_off` = the before) and a markdown matrix beside it.

var seeds: int = 5
var only_kinds: PackedStringArray = PackedStringArray()
var only_weapons: PackedStringArray = PackedStringArray()
var arms: PackedStringArray = PackedStringArray(["off", "on"])
## n36 soften: "on" / "off" sets DamageResist.floor_mode for every arm; "" = the shipped default.
var floor: String = ""


func run(path: String) -> int:
	var roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	var table: WeaponTable = WeaponTable.shipped()
	if not roster.ok() or not table.ok():
		return 1
	var weapons: Array[StringName] = _weapons(table)
	var kinds: Array[StringName] = _kinds(roster)
	var report: Dictionary = {
		"schema": "gtai.ttk/1",
		"seeds": seeds,
		"first_seed": 1,
		"limit_s": FoeTtkTrial.LIMIT * SimClock.TICK_DT,
		"rows": [],
		"rows_off": [],
	}
	DamageResist.floor_mode = StringName(floor)
	for arm: String in arms:
		DamageResist.mode = StringName(arm)
		var rows: Array = []
		for kind: StringName in kinds:
			for weapon: StringName in weapons:
				for face: String in ["front", "rear"]:
					rows.append(_row(kind, weapon, face, table))
			Log.info("type-ttk", "%s %s" % [arm, kind])
		report["rows" if arm == "on" else "rows_off"] = rows
	DamageResist.mode = &""
	DamageResist.floor_mode = &""
	if DirAccess.make_dir_recursive_absolute(path.get_base_dir()) != OK:
		return 1
	var md: String = TypeTtkBars.markdown(report, weapons, kinds)
	var ok: bool = _write(path, JSON.stringify(report, "  ") + "\n")
	return 0 if ok and _write(path.get_basename() + ".md", md) else 1


func _row(kind: StringName, weapon: StringName, face: String, table: WeaponTable) -> Dictionary:
	var ticks: Array[int] = []
	for seed_id: int in range(1, seeds + 1):
		var rng: RngRegistry = RngRegistry.new(seed_id)
		var trial: Dictionary = FoeTtkTrial.new().measure(kind, weapon, face == "rear", rng, table)
		ticks.append(trial.tick)
	ticks.sort()
	var median: Variant = null
	var mid: int = ticks[seeds / 2] if seeds % 2 == 1 else ticks[seeds / 2 - 1] + ticks[seeds / 2]
	var half: float = 1.0 if seeds % 2 == 1 else 0.5
	if ticks[seeds / 2] <= FoeTtkTrial.LIMIT:
		median = snappedf(mid * half * SimClock.TICK_DT, 0.001)
	return {
		"weapon": String(weapon),
		"type": String(DamageTypes.of_weapon(weapon)),
		"kind": String(kind),
		"face": face,
		"median_s": median,
		"n": seeds,
	}


func _weapons(table: WeaponTable) -> Array[StringName]:
	var out: Array[StringName] = table.playable()
	out.append(MeleeTable.CLAW)
	out.append_array(MeleeTable.weapon_ids())
	var kept: Array[StringName] = []
	for w: StringName in out:
		if _keep(only_weapons, w):
			kept.append(w)
	return kept


func _kinds(roster: EnemyRoster) -> Array[StringName]:
	var rows: Array[EnemyRoster.Archetype] = roster.archetypes.values()
	rows.sort_custom(
		func(a: EnemyRoster.Archetype, b: EnemyRoster.Archetype) -> bool:
			return a.tier < b.tier or (a.tier == b.tier and String(a.id) < String(b.id))
	)
	var out: Array[StringName] = []
	for arch: EnemyRoster.Archetype in rows:
		if _keep(only_kinds, arch.id):
			out.append(arch.id)
	return out


static func _keep(only: PackedStringArray, id: StringName) -> bool:
	return only.is_empty() or only.has(String(id))


func _write(path: String, contents: String) -> bool:
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if file == null or not file.store_string(contents):
		Log.error("type-ttk", "Cannot write %s" % path)
		return false
	return true
