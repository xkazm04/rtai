extends GutTest
## n43 halves: an action cell keeps its upper body and the stride he is in draws the legs.

const P70: String = "res://features/characters/art/view/p70/"
const STRIKE: String = P70 + "rivet_strike.png"
## The sheets with rows drawn whole (planted): how many cells are cut.
const SOME_ROWS: Dictionary[String, int] = {"rivet_beat": 5, "rivet_blows": 20, "rivet_grab": 10}

var _was: ViewMode


func before_each() -> void:
	_was = ViewMode._shared
	ViewMode._shared = ViewMode.of("tilt70")
	LaunchArgs.parse(PackedStringArray(["--halves-n43=on"]))


func after_each() -> void:
	ViewMode._shared = _was
	LaunchArgs.parse()


## A drawn Rivet at octant `o` striking `t` seconds into a claw hit, moving at `speed` px/s.
func _rig(o: int, speed: float, t: float = 0.1) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	for n: StringName in [&"head", &"body"]:
		var node: Node2D = Node2D.new()
		rig.add_child(node)
		rig.set(n, node)
	var card: Sprite2D = Sprite2D.new()
	card.centered = false
	rig.head.add_child(card)
	rig.head_card = card
	rig.face_to = o * PI * 0.25
	rig.vel_in = Vector2.from_angle(rig.face_to) * speed
	rig.speed_now = speed
	rig.clips.strike(rig, 0.05, 0.1, 0.2, BodyPlan.L)
	rig.clips.strike_t = t
	RivetFrames.step(rig)
	return rig


## Every cell of every sheet in the table is an outline the game can fill.
func test_every_cut_cell_draws() -> void:
	var t: DataTable = DataTable.open(RivetHips.TABLE, RivetHips.SCHEMA)
	for half: String in [RivetHips.LEGS, RivetHips.UPPER]:
		var sheets: Dictionary = t.object(t.raw, half)
		assert_gt(sheets.size(), 1, half)
		for sheet: String in sheets:
			var row: Dictionary = t.object(sheets, sheet)
			var cells: Dictionary = t.object(row, "cells")
			var all: int = t.integer(row, "cols") * t.integer(row, "rows")
			all = SOME_ROWS.get(sheet.get_file(), all)
			if not sheet.contains("rivet_eq_"):  # a blade's: test_a_blade_swings_on_running_legs
				assert_eq(cells.size(), all, sheet)
			for key: String in cells:
				var frame: int = key.to_int()
				var cut: RivetHips.Cut = RivetHips.cut(
					half, RivetStrips.DIR + sheet + ".png", frame
				)
				assert_not_null(cut, "%s %d" % [sheet, frame])
				if cut != null:
					assert_eq(cut.colors(Color.WHITE).size(), cut.points.size())
					assert_gt(cut.bronze.r, 100.0, "%s %d has its metal measured" % [sheet, frame])
					assert_gt(cut.triangles.size(), 20, "%s %d" % [sheet, frame])


func test_a_running_claw_keeps_his_legs() -> void:
	for o: int in 8:
		var rig: CutRig = _rig(o, 200.0)
		assert_eq(str(rig.head_card.get_meta(RivetFrames.ON)), STRIKE)
		assert_true(RivetHalves.split(rig), "octant %d" % o)
		var legs: Sprite2D = rig.head_card.get_node(RivetHalves.LEGS)
		assert_true(legs.visible)
		assert_eq(legs.texture.resource_path, P70 + "rivet_run8.png")


func test_the_two_halves_share_the_collar() -> void:
	var rig: CutRig = _rig(1, 200.0)
	var card: Sprite2D = rig.head_card
	var legs: Sprite2D = card.get_node(RivetHalves.LEGS)
	var top: RivetHips.Cut = RivetHips.cut(RivetHips.UPPER, STRIKE, card.frame)
	var low: RivetHips.Cut = RivetHips.cut(RivetHips.LEGS, P70 + "rivet_run8.png", legs.frame)
	var gap: Vector2 = card.to_global(card.offset + top.at) - legs.to_global(legs.offset + low.at)
	assert_lt(gap.length(), 3.0, "the strike's lean may shear the card, no more")


func test_his_legs_step_on_under_one_strike_cell() -> void:
	var rig: CutRig = _rig(0, 200.0)
	var legs: Sprite2D = rig.head_card.get_node(RivetHalves.LEGS)
	var seen: Dictionary[int, bool] = {}
	for i: int in 80:
		rig.global_position.x += 4.0
		rig.clips.strike_t = 0.1
		RivetFrames.step(rig)
		seen[legs.frame] = true
	assert_eq(seen.size(), 8, "a whole stride")


func test_standing_or_switched_off_is_the_whole_figure() -> void:
	var stood: CutRig = _rig(0, 0.0)
	assert_false(RivetHalves.split(stood))
	LaunchArgs.parse(PackedStringArray(["--halves-n43=off"]))
	var off: CutRig = _rig(0, 200.0)
	assert_false(RivetHalves.split(off))
	assert_null(off.head_card.get_node_or_null(RivetHalves.LEGS))


func test_the_hit_is_named_only_while_it_plays() -> void:
	var rig: CutRig = _rig(0, 200.0)
	RivetHalves.tell_hit(rig, 3)
	assert_eq(RivetHalves.hit_index(rig), 3)
	rig.clips.strike_t = -1.0
	assert_eq(RivetHalves.hit_index(rig), 0)


func test_a_reload_plays_on_running_legs() -> void:
	var rig: CutRig = _rig(1, 200.0)
	rig.clips.strike_t = -1.0
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, "pistol")
	rig.reload_k = 0.5
	RivetFrames.step(rig)
	assert_true(RivetReload.shows(rig.head_card))
	assert_true(RivetHalves.split(rig))
	LaunchArgs.parse(PackedStringArray(["--halves-n43=off"]))
	RivetFrames.step(rig)
	assert_false(RivetReload.shows(rig.head_card), "off: the armed grid wins, as before")


## A heavy hit's own cell (PlayerGuardPose) loses its legs on the move, and is whole again after.
func test_a_heavy_hit_rides_his_running_legs() -> void:
	var rig: CutRig = _rig(0, 200.0)
	rig.clips.strike_t = -1.0
	rig.clips.hit_t = 0.18
	RivetFrames.step(rig)
	assert_eq(str(rig.head_card.get_meta(RivetFrames.ON)), P70 + "rivet_run8.png", "a light hit")
	PlayerGuardPose.apply(rig.head_card, "p70", PlayerGuardPose.Phase.HIT, 0)
	RivetHalves.ride(rig)
	var pose: Sprite2D = rig.head_card.get_node(RivetHalves.POSE)
	var legs: Sprite2D = rig.head_card.get_node(RivetHalves.LEGS)
	assert_true(RivetHalfSheet.on(pose) and legs.visible)
	assert_eq(legs.self_modulate.a, 1.0, "the card under the pose is clear, his legs are not")
	var top: RivetHips.Cut = RivetHips.cut(RivetHips.UPPER, pose.texture.resource_path, pose.frame)
	var low: RivetHips.Cut = RivetHips.cut(RivetHips.LEGS, P70 + "rivet_run8.png", legs.frame)
	var gap: Vector2 = pose.to_global(pose.offset + top.at) - legs.to_global(legs.offset + low.at)
	assert_lt(gap.length(), 1.0)
	RivetHalves.ride(rig)
	assert_lt(
		(pose.to_global(pose.offset + top.at) - legs.to_global(legs.offset + low.at)).length(), 1.0
	)
	rig.vel_in = Vector2.ZERO
	rig.speed_now = 0.0
	rig.t_alive += 1.0  # past the reversal's grace (RivetWalk.moving)
	RivetHalves.ride(rig)
	assert_false(RivetHalfSheet.on(pose), "standing: the whole drawn hit")


## Both halves end in one metal, the running grid's: nothing flashes when he acts.
func test_the_halves_share_their_metal() -> void:
	var low: RivetHips.Cut = RivetHips.cut(RivetHips.LEGS, P70 + "rivet_run8.png", 16)
	var top: RivetHips.Cut = RivetHips.cut(RivetHips.UPPER, STRIKE, 6)
	assert_eq(low.tone(low.bronze), Color.WHITE, "his running legs are drawn as they are")
	var tint: Color = top.tone(low.head)
	assert_almost_eq(top.bronze.r * tint.r, low.head.r, 0.1)
	assert_almost_eq(top.bronze.g * tint.g, low.head.g, 0.1)
	assert_almost_eq(top.bronze.b * tint.b, low.head.b, 0.1)


func test_a_blade_swings_on_running_legs() -> void:
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for weapon: StringName in [&"katana", &"plasma_sword", &"chainsaw", &"electro_baton"]:
			for o: int in 8:
				_assert_swings(weapon, o)


## The wind-up, the strike and the recovery each on running legs.
func _assert_swings(weapon: StringName, o: int) -> void:
	var rig: CutRig = _rig(o, 200.0)
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, String(weapon))
	for t: float in [0.02, 0.1, 0.3]:
		rig.clips.strike_t = t
		RivetFrames.step(rig)
		var card: Sprite2D = rig.head_card
		var on: String = str(card.get_meta(RivetFrames.ON)).trim_prefix(RivetStrips.DIR)
		assert_true(RivetHalves.split(rig), "%s %d t %.2f octant %d" % [on, card.frame, t, o])


## The course films need a window: a script error in it is found here first.
func test_the_course_loads() -> void:
	for file: String in ["halves_course", "halves_run", "halves_rival"]:
		var script: GDScript = load("res://dev/rivet_motion/%s.gd" % file)
		assert_true(script != null and script.can_instantiate(), file)


## The held boot goes from his card to the legs under a strike and back, with and without a gun.
func test_the_boot_stays_planted_through_a_strike() -> void:
	LaunchArgs.parse(PackedStringArray(["--halves-n43=on", RivetPlant.FLAG + "=on"]))
	for gun: String in ["", "katana"]:
		var rig: CutRig = _rig(0, 200.0)
		rig.gun_out = gun != ""
		rig.set_meta(RivetFrames.WEAPON, gun)
		var held: int = 0
		for i: int in 60:
			rig.clips.strike_t = 0.1 if i % 20 < 10 else -1.0
			rig.t_alive += SimClock.TICK_DT
			rig.global_position.x += 4.0
			RivetFrames.step(rig)
			held += int(RivetHalves.split(rig) and RivetPlant.bend(rig) != null)
		assert_gt(held, 12, "of 30 struck ticks, with '%s'" % gun)


## A round on the run rocks helmet and gun back as one piece; his boots do not move.
func test_a_round_on_the_run_rocks_him_whole() -> void:
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for o: int in 8:
			var rig: CutRig = _rig(o, 200.0, -1.0)
			rig.gun_out = true
			rig.set_meta(RivetFrames.WEAPON, "pistol")
			RivetFrames.step(rig)
			rig.clips.shoot(1.0)
			rig.clips.sample(rig, SimClock.TICK_DT)
			var warp: RivetRecoilDraw.Warp = RivetRecoilDraw.warp_of(rig, rig.head_card)
			assert_not_null(warp, "%s %d" % [view, o])
			if warp == null:
				continue
			var crown: Vector2 = Vector2(warp.cell_px.z * 0.5, warp.waist.x - 60.0)
			var stretch: Vector2 = crown + warp.moved(crown) - warp.muzzle - warp.moved(warp.muzzle)
			assert_almost_eq(stretch.length(), crown.distance_to(warp.muzzle), 0.5, view)
			assert_gt(warp.moved(warp.muzzle).length(), 3.0, "the gun kicks")
			assert_eq(warp.moved(Vector2(crown.x, warp.waist.y + 5.0)), Vector2.ZERO)


## A strike, a blade and a heavy hit are drawn at the size he runs at: helmet against helmet.
func test_an_action_is_his_running_size() -> void:
	for view: String in ["tilt70", "tilt"]:
		ViewMode._shared = ViewMode.of(view)
		for o: int in 8:
			for speed: float in [0.0, 200.0]:
				var rig: CutRig = _rig(o, speed)
				var card: Sprite2D = rig.head_card
				var path: String = str(card.get_meta(RivetFrames.ON))
				var s: float = RivetFrames.scale_of(ViewMode.shared().art) / RivetWalk.RES
				var size: float = RivetHips.size(path, card.frame)
				assert_between(size, 0.95, 1.35, "%s %d" % [path, card.frame])
				assert_almost_eq(card.global_scale.x * size, s, 0.001, "%s %d" % [view, o])
				RivetFrames.step(rig)
				assert_almost_eq(card.global_scale.x * size, s, 0.001, "and does not creep")


## His own standing card is his size already: the boss pitch's strip fit stays on it.
func test_a_standing_card_keeps_its_size() -> void:
	ViewMode._shared = ViewMode.of("tilt")
	var sizes: PackedFloat32Array = []
	for on: String in ["on", "off"]:
		LaunchArgs.parse(PackedStringArray(["--rivet-feel=on", "--halves-n43=" + on]))
		var rig: CutRig = _rig(0, 0.0, -1.0)
		RivetFrames.step(rig)
		@warning_ignore("return_value_discarded")
		sizes.append(rig.head_card.global_scale.x)
	assert_eq(sizes[0], sizes[1])


## Running right, an arm hides both passing legs in the bare run: they come from a sibling grid.
func test_a_hidden_step_is_borrowed_whole() -> void:
	var path: String = RivetStrips.DIR + "p70/rivet_run8.png"
	for frame: int in [17, 21]:
		var cut: RivetHips.Cut = RivetHips.cut(RivetHips.LEGS, path, frame)
		assert_not_null(cut.sheet)
		var own: RivetHips.Cut = RivetHips.cut(RivetHips.LEGS, path, frame - 1)
		assert_null(own.sheet)
		assert_lt(cut.at.distance_to(own.at), 16.0, "the collar bobs, it does not jump")
		var foot: float = 0.0
		for p: Vector2 in cut.points:
			foot = maxf(foot, p.y)
		assert_almost_eq(foot, 195.0, 2.5, "his boot stands on the cell's lower edge")


func test_a_dash_ghost_has_both_halves() -> void:
	var rig: CutRig = _rig(0, 200.0)
	var ghost: Sprite2D = Sprite2D.new()
	add_child_autofree(ghost)
	ghost.texture = rig.head_card.texture
	ghost.hframes = rig.head_card.hframes
	ghost.vframes = rig.head_card.vframes
	RivetHalfSheet.echo(rig.head_card, ghost)
	var low: Sprite2D = ghost.get_node(RivetHalves.LEGS)
	assert_true(RivetHalfSheet.on(ghost) and RivetHalfSheet.on(low) and low.visible)
	rig = _rig(0, 0.0)
	RivetHalfSheet.echo(rig.head_card, ghost)
	assert_false(RivetHalfSheet.on(ghost) or low.visible, "a whole figure, a whole ghost")
