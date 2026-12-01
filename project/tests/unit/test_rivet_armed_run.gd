extends GutTest
## n35 armedrun: a shot while Rivet moves keeps his armed walk/run grid (RivetArmedRun) and the
## round leaves the muzzle drawn in the grid frame (data/tables/rivet_grid_muzzle.json).

const P70: String = "res://features/characters/art/view/p70/"
const P55: String = "res://features/characters/art/view/p55/"
const PISTOL_RUN: String = P70 + "rivet_run8_eq_pistol.png"


func before_each() -> void:
	RivetArmedRun.enabled = false  # each test turns it on: off is the before


func after_each() -> void:
	RivetArmedRun.enabled = RivetArmedRun.DEFAULT
	HeldMuzzle.reset()


func test_on_by_default() -> void:
	assert_true(RivetArmedRun.DEFAULT, "n35: on after the bar")


func _runner(weapon: StringName, shot: bool) -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.speed_now = 4.0 * CharacterRigs.PX_PER_M  # a run: over RivetWalk.RUN_FROM_MPS
	rig.set_meta(RivetFrames.FIRE, shot)
	rig.set_meta(RivetFrames.WEAPON, String(weapon))
	return rig


func test_the_before_a_shot_leaves_the_run_for_the_fire_cell() -> void:
	var rig: CutRig = _runner(&"pistol", true)
	assert_eq(RivetWalk.path_of(rig, "p70", &"pistol"), "", "--armed-run=off: the latch")
	rig.set_meta(RivetFrames.FIRE, false)
	assert_eq(RivetWalk.path_of(rig, "p70", &"pistol"), PISTOL_RUN, "no shot: the run")


func test_a_shot_keeps_the_run_grid() -> void:
	RivetArmedRun.enabled = true
	assert_eq(RivetWalk.path_of(_runner(&"pistol", true), "p70", &"pistol"), PISTOL_RUN)
	var rifle: String = RivetWalk.path_of(_runner(&"plasma_rifle", true), "p70", &"plasma_rifle")
	assert_eq(rifle, P70 + "rivet_run8_eq_plasma_rifle.png", "a two-handed gun too")


func test_every_arsenal_gun_keeps_its_normal_walk_and_run_at_both_pitches() -> void:
	RivetArmedRun.enabled = true
	var rig: CutRig = _runner(&"pistol", false)
	for id: StringName in ArsenalTable.shipped().weapon_grip:
		rig.set_meta(RivetFrames.WEAPON, id)
		var gun: bool = (
			id not in [&"molotov", &"chainsaw", &"katana", &"electro_baton", &"plasma_sword"]
		)
		for art: String in ["p70", "p55"]:
			for speed: float in [2.4, 4.0]:
				rig.speed_now = speed * CharacterRigs.PX_PER_M
				rig.set_meta(RivetFrames.FIRE, false)
				var path: String = RivetWalk.motion_path(rig, art, id)
				assert_ne(path, "", "%s %s moving at %s" % [art, id, speed])
				rig.set_meta(RivetFrames.FIRE, true)
				assert_eq(RivetWalk.motion_path(rig, art, id), path if gun else "", path)


func test_mini_nuke_muzzles_follow_the_drawn_tube() -> void:
	RivetArmedRun.enabled = true
	var run: String = P70 + "rivet_run8_eq_mini_nuke.png"
	var walk: String = P70 + "rivet_walk_eq_mini_nuke.png"
	assert_eq(RivetArmedRun.point(run, 0), Vector2(151, 120), "toward-camera cap")
	assert_eq(RivetArmedRun.point(run, 4), Vector2(158, 104), "cap above the far boot")
	assert_eq(RivetArmedRun.point(run, 16), Vector2(158, 128), "right profile")
	assert_eq(RivetArmedRun.point(run, 48), Vector2(40, 132), "left profile")
	assert_eq(RivetArmedRun.point(run, 39), Vector2(27, 130), "cap below the ear")
	assert_eq(RivetArmedRun.point(walk, 16), RivetArmedRun.NONE, "back hides the tube")


func test_the_boss_pitch_rear_rows_publish_the_exposed_barrel() -> void:
	RivetArmedRun.enabled = true
	assert_eq(RivetArmedRun.point(P55 + "rivet_run8_eq_pistol.png", 33), Vector2(157, 103))
	assert_eq(RivetArmedRun.point(P55 + "rivet_run8_eq_plasma_rifle.png", 35), Vector2(147, 94))
	assert_eq(RivetArmedRun.point(P55 + "rivet_run8_eq_gatling.png", 39), Vector2(46, 122))
	assert_eq(RivetArmedRun.point(P55 + "rivet_walk_eq_gatling.png", 16), Vector2(23, 88))
	assert_eq(RivetArmedRun.point(P55 + "rivet_run8_eq_flamethrower.png", 32), RivetArmedRun.NONE)


func test_a_borrowed_stride_uses_the_held_sprite_for_its_muzzle() -> void:
	RivetArmedRun.enabled = true
	var rig: CutRig = _runner(&"hand_cannon", true)
	var path: String = RivetWalk.motion_path(rig, "p55", &"hand_cannon")
	assert_eq(path, RivetStrips.DIR + "p55/" + RivetWalk.RUN)
	var card: Sprite2D = autofree(Sprite2D.new())
	card.vframes = RivetWalk.ROWS
	card.set_meta(RivetFrames.ON, path)
	rig.head_card = card
	assert_false(RivetStrips.hides_held(rig), "held sprite stays visible on the run")
	assert_eq(RivetArmedRun.point(path, 0), RivetArmedRun.NONE, "no baked gun on these legs")
	RivetArmedRun.enabled = false
	assert_eq(RivetWalk.motion_path(rig, "p55", &"hand_cannon"), "", "before")


func test_standing_still_keeps_the_fire_cell() -> void:
	RivetArmedRun.enabled = true
	var rig: CutRig = _runner(&"pistol", true)
	rig.speed_now = 0.0
	assert_eq(RivetWalk.path_of(rig, "p70", &"pistol"), "")


func test_the_measured_muzzle_of_a_run_frame() -> void:
	assert_eq(RivetArmedRun.point(PISTOL_RUN, 16), RivetArmedRun.NONE, "off: no point")
	RivetArmedRun.enabled = true
	assert_eq(RivetArmedRun.point(PISTOL_RUN, 16), Vector2(150, 129), "row 2 (right), frame 0")
	assert_eq(RivetArmedRun.point(PISTOL_RUN, 48), Vector2(36, 121), "row 6 (left), frame 0")
	assert_eq(RivetArmedRun.point(PISTOL_RUN, 64), RivetArmedRun.NONE, "past the grid")
	var gatling: String = P70 + "rivet_run8_eq_gatling.png"
	assert_eq(RivetArmedRun.point(gatling, 32), RivetArmedRun.NONE, "away: the back hides it")


func test_consecutive_drawn_frames_reuse_the_loaded_muzzle_map() -> void:
	RivetArmedRun.enabled = true
	var frames: Dictionary = RivetArmedRun._table()[PISTOL_RUN]
	assert_eq(RivetArmedRun.point(PISTOL_RUN, 16), Vector2(150, 129))
	assert_true(is_same(frames, RivetArmedRun._table()[PISTOL_RUN]), "reuse the parsed frame map")


func test_every_point_lies_on_its_side_of_the_figure_inside_its_cell() -> void:
	RivetArmedRun.enabled = true
	var left: PackedInt32Array = [5, 6, 7]  # rows facing left: the muzzle left of the centre
	var right: PackedInt32Array = [2, 3]
	# The library's one-hand walks draw the right facing's gun foreshortened at his left hip.
	var toward: PackedStringArray = ["rivet_walk_eq_pistol.png/2", "rivet_walk_eq_gloria.png/2"]
	for path: String in RivetArmedRun._table():
		var tex: Texture2D = load(path) as Texture2D
		var cols: int = RivetWalk.cols_of(path)
		assert_gt(cols, 0, path)
		var w: float = tex.get_width() / float(cols)
		var h: float = tex.get_height() / float(RivetWalk.ROWS)
		for f: int in RivetArmedRun._table()[path]:
			var p: Vector2 = RivetArmedRun.point(path, f)
			var row: int = f / cols
			assert_between(p.y, h * 0.2, h * 0.85, "%s %d: the arm's height" % [path, f])
			if row in left:
				assert_lt(p.x, w * 0.5, "%s %d: left of the body" % [path, f])
			elif row in right and not toward.has("%s/%d" % [path.get_file(), row]):
				assert_gt(p.x, w * 0.5, "%s %d: right of the body" % [path, f])


func test_a_grid_frame_publishes_its_drawn_muzzle() -> void:
	RivetArmedRun.enabled = true
	var rig: CutRig = _runner(&"pistol", true)
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	rig.head_card = card
	card.texture = load(PISTOL_RUN) as Texture2D
	card.hframes = 8
	card.vframes = RivetWalk.ROWS
	card.frame = 16
	card.offset = Vector2(-97.0, -190.0)
	card.set_meta(RivetFrames.ON, PISTOL_RUN)
	RivetMuzzle.publish(rig)
	assert_true(HeldMuzzle.fresh(), "published")
	var at: Vector2 = HeldMuzzle.at_m(card, Vector2.ZERO) * Ink.PX_PER_M
	assert_almost_eq(at, card.offset + Vector2(150, 129), Vector2(0.01, 0.01))
	HeldMuzzle.reset()
	RivetArmedRun.enabled = false
	RivetMuzzle.publish(rig)
	assert_false(HeldMuzzle.fresh(), "--armed-run=off: a grid frame publishes nothing (the before)")


func test_the_flag_reaches_its_switch() -> void:
	CastFlags._read = false
	CastFlags.apply(PackedStringArray(["--armed-run=on"]))
	assert_true(RivetArmedRun.enabled)
	CastFlags._read = false
	CastFlags.apply(PackedStringArray(["--armed-run=off"]))
	assert_false(RivetArmedRun.enabled)
	CastFlags._read = true


func test_a_kept_shot_draws_the_aims_own_row_not_the_strides_twist() -> void:
	var rig: CutRig = _runner(&"plasma_rifle", true)
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	rig.head_card = card
	card.vframes = RivetWalk.ROWS
	card.set_meta(RivetFrames.ON, P70 + "rivet_run8_eq_plasma_rifle.png")
	rig.set_meta(RivetStride.META_ROW, 3)  # the stride twisted the row one octant off aim 2
	assert_eq(RivetArmedRun.row(rig, 2), 3, "off: the stride's row")
	RivetArmedRun.enabled = true
	assert_eq(RivetArmedRun.row(rig, 2), 2, "a kept shot: the aim's row")
	rig.set_meta(RivetFrames.FIRE, false)
	assert_eq(RivetArmedRun.row(rig, 2), 3, "no shot: the stride's row")
