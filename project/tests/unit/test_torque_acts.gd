extends GutTest
## n39 bossart round 2 (--boss-poses): Torque's acts sheet (TorqueActs): a recoil, the spin's
## live kick, the wall-kick coming down and a struck cell, in the attack sheet's own grid.

var _f: BossFight
var _m: TorqueMoves


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var rng: RngRegistry = RngRegistry.new(11)
	_f = BossFight.new(spec, rng.stream(spec.rng), Vector2.ZERO)
	_f.brain = BossBrain.new(_f, rng.stream(&"pose"))
	_f.start()
	_m = _f.moves as TorqueMoves
	BossPoseFlag.forced = 1


func after_each() -> void:
	BossPoseFlag.forced = -1


func _in(id: StringName, state: BossFight.State, t: int = 1) -> TorqueActs.Act:
	_f.begin(_f.spec.attacks[id], Vector2(2, 0))
	_f.state = state
	_f.t = t
	return TorqueActs.act_of(_f, _m)


func test_the_sheet_is_the_attack_sheets_grid() -> void:
	var acts: Texture2D = TorqueActs.sheet()
	assert_not_null(acts, TorqueActs.SHEET)
	var path: String = TorqueWardrobe.ART_DIR + "p70/robot_thug_attack.png"
	var attack: Texture2D = load(path) as Texture2D
	assert_eq(acts.get_width(), attack.get_width(), "the attack sheet's five facing columns")
	assert_gte(acts.get_height(), attack.get_height(), "headroom over his head, never less")
	assert_eq(acts.get_height() % TorqueActs.ROWS, 0)
	assert_eq(TorqueActs.Act.size() - 1, TorqueActs.ROWS, "a row per pose")


func test_the_kicks_show_a_leg() -> void:
	assert_eq(_in(TorqueMoves.SPIN, BossFight.State.ACTIVE), TorqueActs.Act.SPIN_KICK)
	assert_eq(_in(TorqueMoves.SPIN, BossFight.State.WINDUP), TorqueActs.Act.SPIN_WIND, "a crane")
	assert_eq(_in(TorqueMoves.WALL_KICK, BossFight.State.ACTIVE), TorqueActs.Act.DIVE_KICK)
	assert_eq(
		_in(&"jab", BossFight.State.ACTIVE), TorqueActs.Act.NONE, "a punch is the sheet's own"
	)


func test_a_perfect_parry_throws_him_and_the_counter_folds_him() -> void:
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(_f.spec.id)
	_f.brain.defence = BossDefence.new(cfg, _f.body.id)
	_f.brain.defence.earned = _f.now()
	assert_eq(_in(&"jab", BossFight.State.RECOVER), TorqueActs.Act.RECOIL)
	_f.brain.defence.earned = _f.now() - 3
	_f.body.hurt_tick = _f.now()
	assert_eq(TorqueActs.act_of(_f, _m), TorqueActs.Act.STRUCK)
	BossPoseFlag.forced = 0
	assert_eq(TorqueActs.act_of(_f, _m), TorqueActs.Act.NONE, "flag off: the n38 cells")


## Round 4: after the recoil's beat a perfect answer that still holds him open is a reel of two
## beats, keyed on the duel's state (BossDuelState.opened), so a longer reel shows to its end.
func test_an_opened_boss_reels_for_as_long_as_the_duel_holds_him() -> void:
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(_f.spec.id)
	_f.brain.defence = BossDefence.new(cfg, _f.body.id)
	var d: BossDefence = _f.brain.defence
	d.riposte = true  # opened: the shared opening (the stack's own reel reads the same)
	d.earned = _f.now() - TorqueActs.RECOIL_TICKS - 1
	assert_eq(_in(&"jab", BossFight.State.RECOVER), TorqueActs.Act.REEL_A, "back on one leg")
	d.earned -= TorqueActs.REEL_BEAT
	assert_eq(TorqueActs.act_of(_f, _m), TorqueActs.Act.REEL_B, "then sagging")
	d.earned = _f.now() - 4 * BossHurt.PARRY_TICKS
	assert_ne(TorqueActs.act_of(_f, _m), TorqueActs.Act.NONE, "a reel past 0.6 s still shows")
	d.riposte = false
	assert_eq(TorqueActs.act_of(_f, _m), TorqueActs.Act.NONE, "no longer open: no reel")


func test_a_plain_parry_is_a_stumble_and_no_hurt_hides_a_tell() -> void:
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(_f.spec.id)
	_f.brain.defence = BossDefence.new(cfg, _f.body.id)
	_f.brain.defence.turned = _f.now()
	assert_eq(_in(&"jab", BossFight.State.RECOVER), TorqueActs.Act.STUMBLE)
	_f.brain.defence.earned = _f.now() - 3
	_f.body.hurt_tick = _f.now()
	assert_eq(TorqueActs.act_of(_f, _m), TorqueActs.Act.STRUCK)
	_f.state = BossFight.State.WINDUP
	assert_eq(TorqueActs.act_of(_f, _m), TorqueActs.Act.NONE, "his next tell is the sheet's own")
	assert_eq(TorqueActs.hurt_row(_f, 1), 1, "and its row stands")


func test_a_cell_is_only_dressed_over_his_own_attack_sheet() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	var path: String = TorqueWardrobe.ART_DIR + "p70/robot_thug_attack.png"
	card.texture = load(path) as Texture2D
	card.hframes = 5
	card.vframes = 4
	card.frame_coords = Vector2i(2, 1)
	card.offset = Vector2(-190.0, -200.0)
	TorqueActs.dress(card, path, TorqueActs.Act.NONE)
	assert_eq(card.texture.resource_path, path, "no act: the attack cell stands")
	TorqueActs.dress(card, "res://some/other.png", TorqueActs.Act.STRUCK)
	assert_eq(card.texture.resource_path, path, "not showing the attack sheet: untouched")
	TorqueActs.dress(card, path, TorqueActs.Act.STRUCK)
	assert_eq(card.texture, TorqueActs.sheet())
	assert_eq(card.frame_coords, Vector2i(2, int(TorqueActs.Act.STRUCK)), "the same facing column")
	var room: float = TorqueActs.sheet().get_height() / float(TorqueActs.ROWS) - 256.0
	assert_eq(card.offset, Vector2(-190.0, -200.0 - room), "the feet stay on the foot point")


## Round 2: his flinch redrawn in the attack sheet's look stands in under the flag only.
func test_the_redrawn_hit_sheet_is_worn_under_the_flag_only() -> void:
	var base: CastCards.Sheets = CastCards.shipped().lookup(TorqueCard.ID, "p55")
	var on: CastCards.Sheets = TorqueWardrobe.dressed(base)
	assert_true(on.hit.contains("/" + TorqueWardrobe.N39_DIR), "flag on: %s" % on.hit)
	assert_eq(on.hit.get_file(), base.hit.get_file(), "the file name is kept: the cast's anchors")
	var redrawn: Texture2D = load(on.hit) as Texture2D
	BossPoseFlag.forced = 0
	var off: CastCards.Sheets = TorqueWardrobe.dressed(base)
	assert_false(off.hit.contains("/" + TorqueWardrobe.N39_DIR), "flag off: the shipped sheet")
	assert_eq(redrawn.get_size(), (load(off.hit) as Texture2D).get_size(), "the same grid")
	assert_eq(on.attack, off.attack, "only the hit sheet was redrawn")
