extends GutTest
## n39 bossart (--boss-poses): each of the King's blows on foot has its own wind-up (and the slam,
## the sweep and the decree their own strike) on the blows sheet; off, the n38 poses as before.


func after_each() -> void:
	BossPoseFlag.forced = -1


func _fight() -> BossFight:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(9).stream(spec.rng), Vector2(10, 4))
	(f.moves as KingMoves).arm(f, KingDuel.shipped())
	f.start(1)
	return f


func _row(f: BossFight, id: StringName, state: BossFight.State, t: int = 0) -> int:
	f.attack = f.spec.attacks[id]
	f.state = state
	f.t = t
	return KingBlowPoses.row_of(f, false)


func test_the_sheet_is_five_facings_by_one_row_per_pose() -> void:
	var tex: Texture2D = KingBlowPoses.sheet(55)
	assert_not_null(tex, "art/p55/king_bust_blows.png")
	assert_eq(tex.get_width() % KingBlowPoses.COLS, 0)
	assert_eq(tex.get_height() % KingBlowPoses.SHEET_ROWS, 0)
	var cell: Vector2 = Vector2(
		tex.get_width() / float(KingBlowPoses.COLS),
		tex.get_height() / float(KingBlowPoses.SHEET_ROWS)
	)
	var last: int = KingBlowPoses.ROWS.size() - 1
	var more: Texture2D = KingBlowPoses.sheet(55, last)
	assert_not_null(more, "art/p55/king_bust_blows_b.png: round 2's rows")
	assert_eq(more.get_height() / float(KingBlowPoses.lines_of(last)), cell.y, "the same cells")
	assert_eq(KingBlowPoses.line_of(last), KingBlowPoses.lines_of(last) - 1)
	assert_lte(maxi(tex.get_height(), more.get_height()), 4096, "AST-05: no side over 4096 px")
	assert_lt(KingBlowPoses.ANCHOR.x, cell.x, "the hem anchor is inside a cell")
	assert_lt(KingBlowPoses.ANCHOR.y, cell.y)
	assert_null(KingBlowPoses.sheet(90), "straight down there is no card, so no poses")


func test_off_every_blow_keeps_the_n38_pose() -> void:
	BossPoseFlag.forced = 0
	var f: BossFight = _fight()
	for id: StringName in KingBlowPoses.STYLE:
		if f.spec.attacks.has(id):
			assert_eq(_row(f, id, BossFight.State.WINDUP), -1, String(id))


func test_on_each_family_winds_up_in_its_own_row() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var seen: Dictionary[int, StringName] = {}
	for id: StringName in [
		&"duel_slam", &"turn_sweep", &"royal_charge", &"press_crush", &"coin_toss"
	]:
		var row: int = _row(f, id, BossFight.State.WINDUP)
		assert_gte(row, 0, "%s has a wind-up row" % id)
		assert_false(seen.has(row), "%s shares a row with %s" % [id, seen.get(row, &"")])
		seen[row] = id
	var left: int = _row(f, &"press_jab", BossFight.State.WINDUP)
	var right: int = _row(f, &"press_jab_b", BossFight.State.WINDUP)
	assert_eq(
		left, KingBlowPoses.ROWS.find("jab_b/windup"), "his left plate: away from the megaphone"
	)
	assert_eq(
		right, KingBlowPoses.ROWS.find("jab_a/windup"), "his right plate: the megaphone's side"
	)
	assert_eq(_row(f, &"press_jab", BossFight.State.ACTIVE), -1, "the plate itself is the strike")


func test_a_perfect_parry_and_the_counter_strike_have_their_own_rows() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"brain"))
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(f.spec.id)
	f.brain.defence = BossDefence.new(cfg, f.body.id)
	f.brain.defence.earned = f.now()
	var thrown: int = _row(f, &"duel_slam", BossFight.State.RECOVER, 1)
	assert_eq(thrown, KingBlowPoses.ROWS.find("hurt/recoil"), "thrown back off the perfect parry")
	f.brain.defence.earned = f.now() - 3
	assert_eq(KingBlowPoses.row_of(f, false), thrown, "open, not yet struck: still the recoil")
	f.body.hurt_tick = f.now()
	var struck: int = KingBlowPoses.row_of(f, false)
	assert_eq(struck, KingBlowPoses.ROWS.find("hurt/struck"), "the counter-strike folds him")
	assert_eq(KingBlowPoses.row_of(f, true), struck, "on the throne he is folded in his seat too")


func test_the_slam_strikes_and_stays_stuck_in_the_floor() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	var strike: int = KingBlowPoses.ROWS.find("slam/strike")
	assert_eq(_row(f, &"duel_slam", BossFight.State.ACTIVE), strike)
	var a: BossAttack = f.spec.attacks[&"duel_slam"]
	var stuck: int = roundi(float(a.recovery) * KingBlowPoses.SLAM_STUCK_K)
	assert_eq(_row(f, &"duel_slam", BossFight.State.RECOVER, stuck), strike, "the opening")
	assert_eq(_row(f, &"duel_slam", BossFight.State.RECOVER, stuck + 1), -1, "then he sags")
	var clap: int = KingBlowPoses.ROWS.find("crush/strike")
	assert_eq(_row(f, &"press_crush", BossFight.State.ACTIVE), clap, "the crush claps (round 2)")
	var comet: int = KingBlowPoses.ROWS.find("ram/strike")
	assert_eq(_row(f, &"royal_charge", BossFight.State.ACTIVE), comet, "the charge is a comet")
	var release: int = KingBlowPoses.ROWS.find("toss/strike")
	assert_eq(_row(f, &"coin_toss", BossFight.State.ACTIVE), release, "the javelin's release")
	assert_gt(mini(clap, mini(comet, release)), 0, "all three are rows of the sheet")


func test_riding_and_reeling_never_take_a_blow_row() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	f.attack = f.spec.attacks[&"duel_slam"]
	f.state = BossFight.State.WINDUP
	assert_eq(KingBlowPoses.row_of(f, true), -1, "a blow of his feet is not thrown from the throne")
	f.state = BossFight.State.DOWN
	assert_eq(KingBlowPoses.row_of(f, false), -1, "a broken stance reels")
	assert_eq(KingBlowPoses.row_of(null, false), -1)


func test_the_shrug_coils_as_before_then_throws_both_arms_wide() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	if not f.spec.attacks.has(&"royal_shrug"):
		pass_test("no shrug row in this duel table")
		return
	assert_eq(_row(f, &"royal_shrug", BossFight.State.WINDUP), -1, "the n38 coil")
	var wide: int = KingBlowPoses.ROWS.find("crush/windup")
	assert_eq(_row(f, &"royal_shrug", BossFight.State.ACTIVE), wide)
	assert_eq(_row(f, &"royal_shrug", BossFight.State.RECOVER, 2), wide, "the follow-through")
	var late: int = KingPoseCard.FOLLOW_TICKS + 1
	assert_eq(_row(f, &"royal_shrug", BossFight.State.RECOVER, late), -1)


func test_on_the_throne_each_car_blow_has_his_gesture() -> void:
	BossPoseFlag.forced = 1
	var f: BossFight = _fight()
	f.state = BossFight.State.WINDUP
	var seen: Dictionary[int, StringName] = {}
	for id: StringName in KingBlowPoses.RIDE_STYLE:
		if not f.spec.attacks.has(id):
			continue
		f.attack = f.spec.attacks[id]
		var row: int = KingBlowPoses.row_of(f, true)
		var family: StringName = KingBlowPoses.RIDE_STYLE[id]
		assert_gte(row, 0, "%s has a gesture" % id)
		var was: StringName = seen.get(row, family)
		assert_eq(was, family, "%s: a gesture belongs to one family" % id)
		seen[row] = family
		assert_eq(KingBlowPoses.row_of(f, false), -1, "%s is the car's, not his feet's" % id)
	assert_eq(seen.size(), 7, "a shot, the volley, the ram, the shunt, the spin, swat, leap")
	f.attack = f.spec.attacks[&"coin_volley"]
	var volley: int = KingBlowPoses.row_of(f, true)
	f.attack = f.spec.attacks[&"coin_shot"]
	var shot: int = KingBlowPoses.row_of(f, true)
	assert_ne(volley, shot, "the wide volley is not a single shot")
	f.attack = f.spec.attacks[&"gang_leap"]
	var leap: int = KingBlowPoses.row_of(f, true)
	assert_ne(leap, shot, "round 4: the leap is not a shot")
	f.attack = f.spec.attacks[&"board_swat"]
	assert_ne(leap, KingBlowPoses.row_of(f, true), "nor the swat's bellow")
	f.attack = f.spec.attacks[&"car_spin"]
	f.state = BossFight.State.RECOVER
	f.t = 1
	assert_eq(KingBlowPoses.row_of(f, true), -1, "on the throne he sits back at once")


func test_on_the_throne_he_rises_into_his_gesture() -> void:
	assert_eq(KingBlowPoses.grow_of(2, false), KingBlowPoses.K, "on foot: as drawn")
	assert_eq(KingBlowPoses.grow_of(-1, true), KingBlowPoses.K, "no row: the n38 pose's scale")
	assert_gt(KingBlowPoses.grow_of(2, true), KingBlowPoses.K, "a throne gesture is drawn bigger")
