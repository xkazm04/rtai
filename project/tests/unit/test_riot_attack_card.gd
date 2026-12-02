extends GutTest
## n35 coverage V1: the riot cop's baton swing keeps his card and draws the attack sheet's rows.


func _cop() -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.plan = HumanPlan.cop()
	return rig


func after_each() -> void:
	RiotAttackCard.on = true
	RiotAttackCard.strikes = false


func test_a_riot_swing_draws_the_attack_sheet_at_both_pitches() -> void:
	var rig: CutRig = _cop()
	rig.strike_arm = 0
	for art: String in ["p70", "p55"]:
		var path: String = StreetCopWalk.strip_of(rig, art, "cop/head_helmet")
		assert_eq(path, StreetWalkerCards.DIR + art + "/cop_riot_attack.png")
		var tex: Texture2D = load(path) as Texture2D
		assert_not_null(tex, path)
		if tex != null:
			assert_eq(tex.get_width(), 240 * RigHeadCard.FRAMES, "%s: five 240 px facings" % path)
			assert_eq(tex.get_height(), 256 * RiotAttackCard.ROWS, "%s: four 256 px rows" % path)
		assert_true(RiotAttackCard.FILLS.has(art + "/cop_riot_attack.png"), "%s has a fill" % art)


func test_the_attack_sheet_steps_as_a_four_row_grid() -> void:
	var path: String = StreetWalkerCards.DIR + "p70/cop_riot_attack.png"
	assert_eq(StreetCopWalk.rows_of(path), RiotAttackCard.ROWS)
	assert_almost_eq(StreetCopWalk.fill_of(path), 1.11 * StreetCopWalk.CELL_RATIO, 1e-6)


func test_only_a_riot_swing_keeps_the_card() -> void:
	var rig: CutRig = _cop()
	assert_eq(RiotAttackCard.strip(rig, "p70", "cop/head_helmet"), "", "no swing: the walk")
	rig.strike_arm = 0
	assert_eq(RiotAttackCard.strip(rig, "p70", "cop/head_cap"), "", "a patrol cop")
	rig.throw_t = 0.1
	assert_eq(RiotAttackCard.strip(rig, "p70", "cop/head_helmet"), "", "a throw")
	rig.throw_t = -1.0
	rig.reload_k = 0.3
	assert_eq(RiotAttackCard.strip(rig, "p70", "cop/head_helmet"), "", "a reload")


func test_off_is_the_before_the_parts_take_the_swing() -> void:
	var rig: CutRig = _cop()
	rig.strike_arm = 0
	RiotAttackCard.on = false
	assert_eq(StreetCopWalk.strip_of(rig, "p70", "cop/head_helmet"), "")


func test_rows_follow_the_strike_phases() -> void:
	# ArenaSquadLooks packs a 33-tick wind-up, 4 active and 12 recovery ticks.
	var ph: Vector3 = Vector3(33, 4, 12) * SimClock.TICK_DT
	assert_eq(RiotAttackCard.row_at(0.0, ph), 0, "cocking")
	assert_eq(RiotAttackCard.row_at(16 * SimClock.TICK_DT, ph), 0, "still cocking")
	assert_eq(RiotAttackCard.row_at(17 * SimClock.TICK_DT, ph), 1, "cocked: the second half")
	assert_eq(RiotAttackCard.row_at(32.5 * SimClock.TICK_DT, ph), 1, "cocked to the release")
	assert_eq(RiotAttackCard.row_at(ph.x, ph), 2, "the blow lands as the wind-up ends")
	assert_eq(RiotAttackCard.row_at(33.5 * SimClock.TICK_DT, ph), 2, "the blow")
	assert_eq(RiotAttackCard.row_at(36.5 * SimClock.TICK_DT, ph), 2, "the blow's last tick")
	assert_eq(RiotAttackCard.row_at(37.5 * SimClock.TICK_DT, ph), 3, "recovery")


func test_a_card_on_another_sheet_keeps_its_row() -> void:
	var rig: CutRig = _cop()
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = load(StreetWalkerCards.DIR + "p70/cop_riot_armed_walk.png")
	rig.clips.strike_t = 0.2
	rig.clips.strike_ph = Vector3(0.55, 0.07, 0.2)
	assert_eq(RiotAttackCard.row(rig, card, 2), 2)
	card.texture = load(StreetWalkerCards.DIR + "p70/cop_riot_attack.png")
	assert_eq(RiotAttackCard.row(rig, card, 2), 0)
	rig.clips.strike_t = -1.0
	assert_eq(RiotAttackCard.row(rig, card, 2), 2, "no strike playing")


func test_the_walker_card_row_reads_the_strike_through_cast_card_pose() -> void:
	var rig: CutRig = _cop()
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = load(StreetWalkerCards.DIR + "p55/cop_riot_attack.png")
	rig.head_card = card
	rig.clips.strike_t = 0.6
	rig.clips.strike_ph = Vector3(0.55, 0.07, 0.2)
	assert_eq(CastCardPose.row(rig, 1), 2, "the blow, not the stride's 1")


func test_wk05_strike_rows_wait_for_their_switch_and_their_sheet() -> void:
	var rig: CutRig = _cop()
	rig.strike_arm = 0
	assert_eq(RiotAttackCard.strip(rig, "p70", "cop/head_cap"), "", "off: the parts take the whip")
	RiotAttackCard.strikes = true
	var patrol: String = StreetWalkerCards.DIR + "p70/cop_patrol_strike.png"
	var want: String = patrol if ResourceLoader.exists(patrol) else ""
	assert_eq(RiotAttackCard.strip(rig, "p70", "cop/head_cap"), want, "on: the sheet once shipped")
	assert_eq(RiotAttackCard.strip(rig, "p70", "cop/head_none"), "", "a row with no strike sheet")
	RiotAttackCard.on = false
	var riot: String = RiotAttackCard.strip(rig, "p70", "cop/head_helmet")
	assert_eq(riot, "", "the riot rows keep their own --riot-tell")


func test_wk05_every_strike_sheet_steps_and_fills_like_the_riot_one() -> void:
	for file: String in RiotAttackCard.SHEETS.values():
		var path: String = StreetWalkerCards.DIR + "p70/" + file
		assert_true(RiotAttackCard.is_sheet(path), file)
		assert_true(RiotAttackCard.FILLS.has("p70/" + file), file)
		assert_true(RiotAttackCard.FILLS.has("p55/" + file), file)
	assert_false(RiotAttackCard.is_sheet(StreetWalkerCards.DIR + "p70/cop_patrol_armed_walk.png"))
	var riot: String = StreetWalkerCards.DIR + "p55/cop_riot_attack.png"
	var fill: float = 1.08 * StreetCopWalk.CELL_RATIO
	assert_almost_eq(StreetCopWalk.fill_of(riot), fill, 1e-6, "riot fill as before")


func test_wk05_the_contractor_card_draws_its_strike_sheet_only_while_on_and_swinging() -> void:
	var sheets: CastCards.Sheets = CastCards.shipped().lookup(&"contractor", "p70")
	assert_true(sheets.strike.ends_with("p70/contractor_strike.png"), sheets.strike)
	assert_true(ResourceLoader.exists(sheets.strike), "shipped at p70")
	assert_true(ResourceLoader.exists(sheets.strike.replace("p70", "p55")), "shipped at p55")
	var pose: CastCardPose = CastCardPose.new()
	pose.sheets = sheets
	var rig: CutRig = _cop()
	rig.strike_arm = 0
	assert_ne(pose.path_for(rig), sheets.strike, "--strike-cards off: the before")
	RiotAttackCard.strikes = true
	assert_eq(pose.path_for(rig), sheets.strike, "on and swinging: the strike sheet")
	rig.strike_arm = -1
	assert_ne(pose.path_for(rig), sheets.strike, "no swing: the walk or attack")
	assert_true(RiotAttackCard.is_sheet(sheets.strike))
	assert_true(CastCards.padded(sheets.strike), "seated like contractor_attack.png")


func test_wk05_a_far_contractor_card_draws_the_wind_up_from_the_fighter() -> void:
	var sheets: CastCards.Sheets = CastCards.shipped().lookup(&"contractor", "p70")
	var pose: CastCardPose = CastCardPose.new()
	pose.sheets = sheets
	pose.attack = 2
	var h: Fighter = Fighter.new()
	h.swing_left = 15
	assert_eq(RiotAttackCard.far_row(sheets.strike, h), -1, "off: the before")
	assert_eq(RiotAttackCard.far_path(pose, h), sheets.attack)
	RiotAttackCard.strikes = true
	assert_eq(RiotAttackCard.far_row(sheets.strike, h), 0, "the first half: cocking")
	h.swing_left = 6
	assert_eq(RiotAttackCard.far_attack_row(pose, h), 1, "the second half: cocked")
	assert_eq(RiotAttackCard.far_path(pose, h), sheets.strike)
	h.swing_left = 0
	assert_eq(RiotAttackCard.far_attack_row(pose, h), 2, "no wind-up: the shot row as before")
