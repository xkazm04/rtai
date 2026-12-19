extends GutTest
## The incoming sprite can be a region, mirrored, or still in a tell. It must remain
## exactly that through contact. The recoil is a later drawing of the same kind.

var _original: ViewMode
var _table: SignatureKillTable


func before_each() -> void:
	_original = ViewMode.shared()
	ViewMode.select("combo")
	_table = SignatureKillTable.load_table()
	FinaleRegistration.warm()


func after_each() -> void:
	ViewMode._shared = _original


func _cue(actor: StringName, weapon: StringName) -> FinaleCue:
	var e: KillEvent = KillEvent.make(9, Vector2(4, 5), Vector2.LEFT, weapon)
	e.archetype = actor
	e.facing = Vector2.LEFT
	return FinaleCue.capture(e, Vector2.ZERO, 71)


func test_hold_the_visible_crop_then_borrow_the_actual_signature_grid() -> void:
	var cue: FinaleCue = _cue(&"contractor", &"machine_pistol")
	for view: String in ["tilt", "combo"]:
		ViewMode.select(view)
		var art: String = ViewMode.shared().art
		var grid: Sprite2D = Sprite2D.new()
		var old: Texture2D = StreetStrips.get_tex(
			StreetWalkerCards.DIR + art + "/contractor_attack.png"
		)
		grid.texture = old
		grid.region_enabled = true
		grid.region_rect = Rect2(20, 0, 170, 192)
		grid.scale = Vector2.ONE * 0.32
		grid.flip_h = true
		var fall: Sprite2D = Sprite2D.new()
		fall.hframes = 5
		fall.scale = grid.scale
		var lead: FinaleLead = FinaleLead.select_pose(cue, fall, _table)
		lead.dress(fall)
		var reg: FinaleRegistration = FinaleRegistration.bind(cue, fall, grid)
		assert_not_null(reg)
		lead.show_pose(grid, 1, reg)
		assert_eq(grid.texture, old)
		assert_true(grid.region_enabled)
		lead.show_pose(grid, 2, reg)
		assert_eq(grid.texture.resource_path.get_file(), "contractor_smg_stitch.png")
		assert_false(grid.region_enabled)
		assert_eq(grid.frame_coords.y, 0)
		assert_true(grid.flip_h)
		lead.show_pose(grid, 6, reg)
		assert_eq(grid.frame_coords.y, 1)
		assert_true(reg._sheet.lead(grid, Vector2.ZERO).is_equal_approx(reg._standing))
		assert_eq(fall.texture, grid.texture)
		lead.show_fall(fall, 0.0)
		assert_eq(fall.frame_coords.y, 1)
		lead.show_fall(fall, 1.0)
		assert_eq(fall.frame_coords.y, 4)
		fall.free()
		grid.free()


func test_no_mobile_recoil_on_a_bolted_mount() -> void:
	var grid: Sprite2D = Sprite2D.new()
	assert_null(FinaleLead.select_pose(_cue(&"sentry_turret", &"burn"), grid, _table))
	grid.free()


func test_existing_machine_hit_and_delayed_release() -> void:
	var grid: Sprite2D = Sprite2D.new()
	grid.scale = Vector2.ONE * 0.32
	var reg: FinaleRegistration = FinaleRegistration.new()
	reg._sheet = FinaleRegistration._sheets[&"robot_gunner_p70"]
	reg._standing = Vector2.UP * 28
	var lead: FinaleLead = FinaleLead.select_pose(
		_cue(&"robot_gunner", &"plasma_sword"), grid, _table
	)
	lead.show_pose(grid, 15, reg)
	assert_null(grid.texture)
	lead.show_pose(grid, 16, reg)
	assert_eq(grid.texture.resource_path.get_file(), "robot_gunner_hit.png")
	assert_eq(grid.vframes, 1)
	assert_true(grid.scale.is_equal_approx(Vector2.ONE * 0.32))
	assert_eq(grid.frame_coords.x, 2)
	assert_true(grid.flip_h)
	grid.free()


func test_new_machines_use_their_own_stagger_row() -> void:
	var copy: Sprite2D = Sprite2D.new()
	copy.hframes = 5
	copy.vframes = NewFoeCard.ROWS
	copy.texture = StreetStrips.get_tex("res://features/combat/foes/art/winch.png")
	copy.frame_coords = Vector2i(3, 5)
	var reg: FinaleRegistration = FinaleRegistration.new()
	reg._sheet = FinaleRegistration._sheets[&"winch"]
	var lead: FinaleLead = FinaleLead.select_pose(_cue(&"winch", &"claw"), copy, _table)
	lead.show_pose(copy, 2, reg)
	assert_eq(copy.frame_coords, Vector2i(3, NewFoeCard.ROW_HIT))
	copy.free()


func test_inset_edge_of_a_grid_preserves_the_original_support_on_either_side() -> void:
	var sheet: FinaleRegistration.Sheet = FinaleRegistration._sheets[&"contractor_p55"]
	var grid: Sprite2D = Sprite2D.new()
	grid.texture = StreetStrips.get_tex(StreetWalkerCards.DIR + "p55/contractor_attack.png")
	grid.centered = false
	grid.hframes = 5
	grid.vframes = 4
	for col: int in [2, 3, 4]:
		grid.frame_coords = Vector2i(col, 2)
		for flip: bool in [true, false]:
			grid.region_enabled = false
			grid.flip_h = flip
			grid.offset = Vector2(-110, -170)
			var expected: Vector2 = sheet.lead(grid, Vector2.INF)
			var size: Vector2 = grid.texture.get_size() - Vector2(100, 0)
			grid.region_rect = Rect2(Vector2(20 * (col + 1), 0), size)
			grid.region_enabled = true
			if not flip:
				grid.offset.x += 20
			assert_eq(sheet.lead(grid, Vector2.INF), expected)
	grid.free()


func test_interrupted_machine_keeps_its_own_shader_pose_then_releases() -> void:
	var live: Sprite2D = Sprite2D.new()
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = RobotHitAnswer.METAL
	live.name = "Recoil"
	live.material = mat
	var kick: Vector2 = Vector2(-0.2, 0.13)
	live.set_instance_shader_parameter(&"grid", Vector2(5, 8))
	live.set_instance_shader_parameter(&"mount", 0.9)
	live.set_instance_shader_parameter(&"kick", kick)
	live.set_instance_shader_parameter(&"stamp", 0.45)
	var copy: Sprite2D = GibCut._copy(live)
	var plate: FinaleLead.Plate = FinaleLead.Plate.capture(live, copy)
	for key: StringName in [&"grid", &"mount", &"kick", &"stamp"]:
		var same: bool = (
			copy.get_instance_shader_parameter(key) == live.get_instance_shader_parameter(key)
		)
		assert_true(same, key)
	assert_true(plate.unwind(copy, 3))
	var residual: Vector2 = copy.get_instance_shader_parameter(&"kick")
	assert_eq(residual, kick * 0.5)
	assert_false(plate.unwind(copy, 6))
	residual = copy.get_instance_shader_parameter(&"kick")
	assert_eq(residual, Vector2.ZERO)
	residual = live.get_instance_shader_parameter(&"kick")
	assert_eq(residual, kick)
	copy.free()
	live.free()


func test_marks_follow_the_existing_clock_and_end_before_the_owner() -> void:
	var cue: FinaleCue = _cue(&"robot_gunner", &"hand_cannon")
	assert_null(FinaleMarks.make(cue, false))
	var mark: FinaleMarks = FinaleMarks.make(cue, true)
	var drop: FinaleMotion = FinaleMotion.sample(cue, 12)
	mark.set_frame(drop, 12, Vector2.UP * 12)
	assert_eq(drop.lift, 0.0)
	assert_eq(mark._impact, 12)
	assert_true(mark.visible)
	mark.set_frame(drop, FinaleMarks.END, Vector2.ZERO)
	assert_false(mark.visible)
	mark.free()


func test_no_new_sparks_on_the_human_signature() -> void:
	for weapon: StringName in [&"pistol", &"plasma_rifle", &"katana"]:
		assert_null(FinaleMarks.make(_cue(&"contractor", weapon), true))


func test_wide_signature_ends_in_the_actual_clearance_box() -> void:
	var cue: FinaleCue = _cue(&"riot_cop", &"machine_pistol")
	for view: String in ["tilt", "combo"]:
		ViewMode.select(view)
		var fall: Sprite2D = Sprite2D.new()
		fall.hframes = 5
		fall.scale = Vector2.ONE * 0.32
		var lead: FinaleLead = FinaleLead.select_pose(cue, fall, _table)
		lead.dress(fall)
		var reg: FinaleRegistration = FinaleRegistration.bind(cue, fall, fall)
		for face: Vector2i in [Vector2i(1, 0), Vector2i(1, 1)]:
			fall.flip_h = face.y == 1
			fall.frame_coords = Vector2i(face.x, 0)
			reg.orient(face)
			lead.show_fall(fall, 1.0)
			reg.register_pose(fall, 1.0)
			var centre: Vector2 = reg._sheet.lead(fall, Vector2.INF)
			assert_almost_eq(centre, reg._end, Vector2.ONE * 0.01)
			assert_lte(centre.length(), 22.001)
			assert_true(reg.rest(face).has_point(centre))
		fall.free()
