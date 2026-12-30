extends GutTest
## n45 boss-krump (--krump-look-n45): the medal is on his fist, the side he shows does not flicker,
## he walks out of a blow; with the switch off each of them is what it was.

var _f: BossFight
var _look: KrumpLook
var _sheet: KrumpSuitSheet


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_f = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	_look = KrumpLook.new()
	_sheet = KrumpSuitSheet.new()
	KrumpLook.forced = 1
	BossPoseFlag.forced = 1


func after_each() -> void:
	KrumpLook.forced = -1
	BossPoseFlag.forced = -1


## How many times the drawing changes while he sways `sway` rad about the edge of two views.
func _changes(sway: float) -> int:
	var edge: float = PI * 0.5 - TAU / 16.0
	var n: int = 0
	var was: Vector2 = Vector2.ZERO
	for i: int in 40:
		_f.body.facing = Vector2.from_angle(edge + (sway if i % 2 == 0 else -sway))
		_look.step(_f, 0.0)
		var now: Vector2 = Vector2(KrumpBodyView.column(_look.facing), signf(_look.facing.x))
		n += int(i > 0 and now != was)
		was = now
	return n


func test_a_sway_on_the_edge_of_two_views_keeps_one() -> void:
	assert_eq(_changes(0.05), 0)
	KrumpLook.forced = 0
	assert_eq(_changes(0.05), 39, "off: every tick another drawing")


func test_a_blow_begins_in_the_view_nearest_to_it() -> void:
	_f.body.facing = Vector2.RIGHT
	_look.step(_f, 0.0)
	_f.body.facing = Vector2.from_angle(TAU / 16.0 + 0.1)
	_look.step(_f, 0.0)
	assert_eq(KrumpBodyView.column(_look.facing), 2, "walking he keeps the side view")
	_f.state = BossFight.State.WINDUP
	_f.t = 1
	_look.step(_f, 0.0)
	assert_eq(KrumpBodyView.column(_look.facing), 1)


func test_he_still_turns_all_the_way_round() -> void:
	var seen: Dictionary[int, bool] = {}
	for i: int in 80:
		_f.body.facing = Vector2.from_angle(TAU * i / 80.0)
		_look.step(_f, 0.0)
		seen[KrumpBodyView.column(_look.facing)] = true
		var off: float = absf(_look.facing.angle_to(_f.body.facing))
		assert_lt(off, TAU / 16.0 + KrumpLook.KEEP_RAD + 0.02)
	assert_eq(seen.size(), KrumpSuitSheet.COLS)


func test_a_front_view_is_not_mirrored_under_him() -> void:
	for x: float in [0.1, -0.1, 0.1, -0.1]:
		_f.body.facing = Vector2(x, 1.0).normalized()
		_look.step(_f, 0.0)
		assert_gt(_look.facing.x, 0.0)


func test_out_of_a_blow_he_walks_once_he_goes() -> void:
	_f.attack = _f.spec.attacks[&"fist_jab"]
	_f.state = BossFight.State.RECOVER
	_f.t = KrumpSuitSheet.HOLD_TICKS + 1
	_look.step(_f, 0.0)
	assert_eq(_cell(), Vector2i(KrumpSuitSheet.Sheet.TELLS, KrumpSuitSheet.Tell.SPENT))
	_look.step(_f, 2.6)
	assert_eq(_cell(), Vector2i(KrumpSuitSheet.Sheet.WALK, 1))
	_look.step(_f, 0.1)
	assert_true(_look.going, "he does not drop back into it")
	_f.state = BossFight.State.IDLE
	_look.step(_f, 2.6)
	assert_false(_look.going)
	KrumpLook.forced = 0
	_f.state = BossFight.State.RECOVER
	_look.step(_f, 2.6)
	assert_false(_look.going, "off: as it was")


func _cell() -> Vector2i:
	return KrumpSuitSheet.cell(_f, 1, false, _look.going)


## The furthest the medal is from his left fist (m), over the walk's cells in every view.
func _furthest() -> float:
	var arm: KrumpMedalArm = KrumpMedalArm.new()
	var worst: float = 0.0
	for i: int in KrumpLook.VIEWS:
		var to: Vector2 = Vector2.from_angle(TAU * i / KrumpLook.VIEWS)
		_f.body.facing = to
		arm.hold(_f.body, to, 0, true, false)
		for row: int in 4:
			var cell: Vector2i = Vector2i(KrumpSuitSheet.Sheet.WALK, row)
			var fist: Vector2 = _sheet.mark(_f.body.pos, to, cell, KrumpMedalArm.FIST)
			var strap: Vector2 = KrumpMedalArm.strap(_sheet, _f.body.pos, to, cell)
			var d: Vector3 = arm.disc(_f.body, true, strap)
			worst = maxf(worst, Vector2(d.x, d.y).distance_to(fist) / KrumpDraw.PX)
	return worst


func test_the_medal_is_on_his_fist() -> void:
	assert_lt(_furthest(), 1.0)
	KrumpLook.forced = 0
	assert_gt(_furthest(), 1.5, "off: it hangs in the air before him")


func test_the_medal_drops_and_rises_and_never_changes_size() -> void:
	var arm: KrumpMedalArm = KrumpMedalArm.new()
	arm.hold(_f.body, Vector2.DOWN, 0, true, false)
	var size: float = arm.disc(_f.body, true, Vector2.ZERO).z
	arm.hold(_f.body, Vector2.DOWN, 1, false, false)
	assert_between(arm.raised, 0.7, 0.95)
	assert_eq(arm.disc(_f.body, false, Vector2.ZERO).z, size)
	arm.hold(_f.body, Vector2.DOWN, 9, false, false)
	assert_eq(arm.raised, 0.0)


func test_the_general_struck_stays_a_man() -> void:
	var hard: Transform2D = Transform2D(Vector2(1.08, 0.0), Vector2(-0.27, 0.8), Vector2.ZERO)
	assert_almost_eq(KrumpLook.bend(hard).y.x, -0.09, 0.03)
	KrumpLook.forced = 0
	assert_eq(KrumpLook.bend(hard), hard)
