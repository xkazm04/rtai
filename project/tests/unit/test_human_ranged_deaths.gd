extends GutTest


func _kills(seed_value: int) -> SignatureKills:
	return SignatureKills.new(
		SignatureKillTable.load_table(), RngRegistry.new(seed_value).stream(&"brutality")
	)


func test_launch_default_and_switch_select_the_rifle_fall() -> void:
	var saved: PackedStringArray = ReplayFlags._cli(true)
	for flag: String in ["", "--human-ranged=on", "--human-ranged=off"]:
		LaunchArgs.parse(PackedStringArray() if flag.is_empty() else PackedStringArray([flag]))
		var table: SignatureKillTable = SignatureKillTable.load_table()
		var row: SignatureKill = table.for_human(&"assault-rifle", &"patrol_cop")
		assert_eq(row != null, flag != "--human-ranged=off")
	LaunchArgs.parse(saved)


func test_timing_only_variant_keeps_the_gear_that_belongs_to_its_grid() -> void:
	var cells: Dictionary = {
		"at": [0, 8], "grids": {"p70": {"*": "snap.png"}}, "loose": {"p70": {"*": "cap.png"}}
	}
	var row: Dictionary = SignatureKillTable.variant_data(
		{"id": "snap", "cells": cells}, "patrol_cop", {"cells": {"at": [0, 4]}}
	)
	assert_eq(row.cells.at, [0, 4])
	assert_eq(row.cells.grids, cells.grids)
	assert_eq(row.cells.loose, cells.loose)


func test_rifle_burst_moves_one_body_back_one_step_on_five_humans() -> void:
	for id: StringName in [&"patrol_cop", &"riot_cop", &"swat", &"contractor", &"rocket_trooper"]:
		var k: SignatureKills = _kills(18)
		var e: KillEvent = KillEvent.make(9, Vector2.ZERO, Vector2.LEFT, &"assault-rifle")
		e.archetype = id
		k.table.human_ranged = false
		assert_false(k.on_kill(e))
		k.table.human_ranged = true
		assert_true(k.on_kill(e))
		assert_eq(k.table.for_human(e.weapon, id).id, StringName("rifle_burst_" + id))
		assert_eq(k.gibs.piece[0], SignatureKill.BODY)
		for tick: int in 3:
			k.step(tick)
			assert_eq(k.gibs.pos[0], Vector2.ZERO, "the first drawing plants its boot")
		for tick: int in range(3, 90):
			k.step(tick)
		assert_between(-k.gibs.pos[0].x, 0.45, 0.90)
		assert_lt(absf(k.gibs.pos[0].y), 0.03)
		assert_true(k.gibs.at_rest(0))


func test_rifle_leaves_unregistered_reduced_and_machine_victims_on_their_usual_path() -> void:
	var k: SignatureKills = _kills(9)
	k.table.human_ranged = true
	var e: KillEvent = KillEvent.make(1, Vector2.ZERO, Vector2.RIGHT, &"assault-rifle")
	assert_false(k.on_kill(e))
	e.archetype = &"future_kind"
	assert_false(k.on_kill(e))
	e.archetype = &"patrol_cop"
	e.human = false
	assert_false(k.on_kill(e))
	e.human = true
	k.table.gore_full = false
	assert_false(k.on_kill(e))


func test_equipped_wave_humans_draw_their_weapon_strip_at_both_pitches() -> void:
	var previous: ViewMode = ViewMode.shared()
	var table: SignatureKillTable = SignatureKillTable.load_table()
	var styles: Dictionary[StringName, String] = {
		&"pistol": "pistol_snap",
		&"machine_pistol": "smg_stitch",
		&"gatling": "gatling_shred",
		&"hand_cannon": "cannon_blowback",
		&"assault-rifle": "rifle_burst",
	}
	for pitch: String in ["p55", "p70"]:
		ViewMode.select("tilt" if pitch == "p55" else "tilt70")
		for id: StringName in [&"contractor", &"rocket_trooper"]:
			var rig: CutRig = _equipped(id, pitch)
			for weapon: StringName in styles:
				table.human_ranged = false
				var old: SignatureKill = table.for_human(weapon, id)
				if weapon == &"assault-rifle":
					assert_null(old)
				else:
					assert_eq(old, table.for_weapon(weapon))
				_check_strip(table, rig, weapon, id, styles[weapon])
	ViewMode._shared = previous


func _equipped(id: StringName, pitch: String) -> CutRig:
	var pool: RigPool = autofree(RigPool.new())
	add_child(pool)
	@warning_ignore("return_value_discarded")
	pool.prewarm(BodyPlan.Kind.COP, 1)
	var rig: CutRig = pool.acquire(
		BodyPlan.Kind.COP, RigVariant.crowd(RigVariant.SWAT), Vector2.ZERO, 0.0
	)
	rig.drive(SimClock.TICK_DT)
	var pose: CastCardPose = CastCardPose.new()
	pose.actor_id = rig.actor_id
	pose.sheets = CastCards.shipped().lookup(id, pitch)
	assert_true(pose.bind(rig))
	return rig


func _check_strip(
	table: SignatureKillTable, rig: CutRig, weapon: StringName, id: StringName, style: String
) -> void:
	var pitch: String = ViewMode.shared().art
	var pose: CastCardPose = CastCardPose.of(rig)
	table.human_ranged = true
	var row: SignatureKill = table.for_human(weapon, id)
	var extra: KillTrackRows.Extra = KillTrackRows.of(row.id)
	assert_true(extra.loose.is_empty())
	assert_true(extra.scraps.is_empty())
	var body: Node2D = autofree(Node2D.new())
	var cells: Sprite2D = KillFallCells.attach(rig, body, Vector2.RIGHT, extra)
	var path: String = "%s%s/%s_%s.png" % [RigHeadCard.ART_DIR, pitch, id, style]
	assert_eq(cells.texture.resource_path, path)
	assert_true(KillDeathCells.owns(cells))
	assert_eq(cells.hframes, 5)
	assert_eq(cells.vframes, extra.cells_at.size())
	var h: float = StreetWalkerCards.HEIGHT_BY_ART.get(pitch, StreetWalkerCards.HEIGHT_M)
	var scale_k: float = (
		h * CharacterRigs.PX_PER_M * pose.sheets.scale_of(rig.actor_id) / StreetWalkerFall.STILL_PX
	)
	assert_almost_eq(cells.scale.x, scale_k, 1e-5)
