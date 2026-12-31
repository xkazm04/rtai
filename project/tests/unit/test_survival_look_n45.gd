extends GutTest
## n45 survival-look: the camera stops at the yard's edge, the mouse aims from where he then
## stands, arrivals stay outside that picture, and a hand of cards has something to look at.

const YARD: Rect2 = Rect2(-22, -22, 44, 44)
const SIZE: Vector2 = Vector2(1280, 720)
const PPM: float = 32.0

var _camera: SurvivalCamera = SurvivalCamera.new()


func test_in_the_middle_the_camera_is_on_rivet() -> void:
	var at: Vector2 = Vector2(1.5, -2.0)
	assert_eq(_camera.centre(at, YARD, SIZE, PPM, 1.0), at)
	assert_eq(SurvivalCamera.on_screen(at, at, SIZE, PPM, 1.0), SIZE * 0.5)


func test_in_a_corner_he_is_in_the_picture_and_clear_of_the_panels() -> void:
	var k: float = sin(deg_to_rad(70.0))
	for corner: Vector2 in [Vector2(-21, -21), Vector2(21, -21), Vector2(-21, 21), Vector2(21, 21)]:
		var eye: Vector2 = _camera.centre(corner, YARD, SIZE, PPM, k)
		var px: Vector2 = SurvivalCamera.on_screen(corner, eye, SIZE, PPM, k)
		assert_between(px.x, SurvivalCamera.SIDE_PX, SIZE.x - SurvivalCamera.SIDE_PX)
		assert_between(px.y, SurvivalCamera.TOP_PX, SIZE.y - SurvivalCamera.BOTTOM_PX)


func test_a_picture_longer_than_the_yard_rests_on_its_middle() -> void:
	var eye: Vector2 = _camera.centre(Vector2(20, 0), YARD, Vector2(3440, 720), PPM, 1.0)
	assert_eq(eye.x, 0.0)


func test_the_picture_moves_without_a_jump() -> void:
	var last: Vector2 = _camera.centre(Vector2(-21, -21), YARD, SIZE, PPM, 1.0)
	for i: int in 420:
		var at: Vector2 = Vector2(-21, -21) + Vector2.ONE * 0.1 * i
		var now: Vector2 = _camera.centre(at, YARD, SIZE, PPM, 1.0)
		assert_lt(now.distance_to(last), 0.15)
		last = now


func test_the_sims_picture_holds_the_windows() -> void:
	var walk_in: SurvivalWalkIn = SurvivalWalkIn.new(YARD)
	var k: float = sin(deg_to_rad(70.0))
	var size: Vector2 = Vector2(1422, 800)
	var half: Vector2 = Vector2(size.x, size.y / k) * 0.5 / PPM
	for x: int in range(-21, 22, 3):
		for y: int in range(-21, 22, 3):
			var rivet: Vector2 = Vector2(x, y)
			var eye: Vector2 = _camera.centre(rivet, YARD, size, PPM, k)
			var window: Rect2 = Rect2(eye - half, half * 2.0).intersection(YARD)
			var sims: Rect2 = Rect2(walk_in.eye(rivet) - walk_in.reach(), walk_in.reach() * 2.0)
			assert_true(sims.encloses(window), "rivet at %s" % rivet)


func test_no_hand_is_three_percentages() -> void:
	var bare: int = 0
	for seed_value: int in 200:
		var plain: GauntletDraw = GauntletDraw.new(RngRegistry.new(seed_value))
		var draw: SurvivalDraw = SurvivalDraw.new(RngRegistry.new(seed_value))
		var before: Array[StringName] = plain.offer(1, [], [])
		var hand: Array[StringName] = draw.offer(1, [], [])
		assert_eq(hand.size(), 3)
		assert_eq(hand, draw.last_offer)
		assert_false(hand.all(_is_stat))
		if before.all(_is_stat):
			bare += 1
			assert_eq(hand.slice(0, 2), before.slice(0, 2))
		else:
			assert_eq(hand, before)
	assert_gt(bare, 0, "the ordinary draw does deal such hands")


func test_the_end_says_who_and_what_in_words() -> void:
	var lines: PackedStringArray = (
		RunEndPage
		. describe(
			{
				"death": {"by": "stomp", "wave": 5},
				"picks": [{"taken": "stat_regen_10"}, {"taken": "weapon_katana"}],
				"stood_s": 96.4,
				"waves": [{"seconds": 40.0}, {"seconds": 35.4}, {}],
			}
		)
	)
	assert_eq(lines[0], "Felled by: War machine, wave 5")
	assert_eq(lines[1], "Stood for 1:36, waves cleared: 2")
	assert_eq(lines[2], "Taken: +10 % Health repair, Katana")
	assert_eq(RunEndPage.killer("patrol_cop"), "Patrol cop")
	assert_eq(RunEndPage.describe({"death": {"by": "unknown", "wave": 2}})[0], "Wave 2")


func test_every_foe_of_the_yard_has_a_name() -> void:
	var roster: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	for row: Dictionary in roster.array(roster.raw, "archetypes"):
		assert_ne(RunEndPage.killer(str(row["id"])), "", str(row["id"]))
	for blast: StringName in RunEndPage.BLASTS:
		assert_ne(RunEndPage.killer(String(blast)), "", String(blast))


func test_again_keeps_the_view_and_changes_the_seed() -> void:
	TestModeLaunch.choose(TestModeLaunch.SURVIVAL, 3)
	TestModeLaunch.next_seed = 4
	var typed: PackedStringArray = ["--seed=3", "--waves=2"]
	var args: ArenaArgs = TestModeLaunch.args_for(TestModeLaunch.SURVIVAL, typed)
	assert_eq(args.text("--seed"), "4", "also over a seed on the command line")
	assert_eq(args.text("--waves"), "2")
	assert_true(args.has("--pick-view"))
	TestModeLaunch.choose(TestModeLaunch.SURVIVAL, 7)
	args = TestModeLaunch.args_for(TestModeLaunch.SURVIVAL, [])
	assert_eq(args.text("--seed"), "7", "a round from the menu starts on its own seed")
	TestModeLaunch.clear()


func _is_stat(id: StringName) -> bool:
	return String(id).begins_with("stat_")
