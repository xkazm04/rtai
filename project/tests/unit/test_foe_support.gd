extends GutTest

const WALK: Array[String] = [
	StreetCopWalk.EIGHT,
	CastContractorAnchors.EIGHT,
	CastThugAnchors.EIGHT,
	CastGunnerAnchors.EIGHT,
	CastRiotAnchors.EIGHT,
	CastSwatAnchors.EIGHT,
	CastLancerAnchors.EIGHT,
	CastDoorAnchors.SHEET
]
const RUN: Array[String] = [
	StreetCopWalk.RUN,
	CastSwatAnchors.RUN_EIGHT,
	CastGunnerAnchors.RUN_EIGHT,
	CastContractorAnchors.RUN_EIGHT
]
const SCALE: Vector2 = Vector2(0.35, 0.35)
const PROFILE: Vector2i = Vector2i(2, 0)

var _guard: TestStateGuard


func before_each() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_each() -> void:
	_guard.restore(get_tree())


func _cast(file: String, pitch: String = "p55") -> FoeSupport:
	var contact: StreetCopWalk.Contact = StreetCopWalk.Contact.new()
	contact.configure(pitch.path_join(file))
	return FoeSupport.new(FoeSupportProfile.cast(contact.path, contact.registered))


func test_every_heading_stays_finite_and_upright_even_when_backpedalling() -> void:
	for pitch: String in ["p55", "p70"]:
		for file: String in WALK + RUN:
			var support: FoeSupport = _cast(file, pitch)
			assert_eq(support.book.marks.size(), support.book.count * 5)
			assert_true(_sweep(support), "%s/%s" % [pitch, file])
	for kind: StringName in NewFoes.KINDS:
		var support := FoeSupport.new(FoeSupportProfile.pair(kind))
		assert_eq(support.book.marks.size(), 15)
		assert_true(_sweep(support), kind)


func _sweep(support: FoeSupport) -> bool:
	var at := Vector2(170, 96)
	for octant: int in 8:
		var direction: Vector2 = Vector2.RIGHT.rotated(octant * TAU / 8.0)
		var facing: Vector2i = RigHeadCard.frame_of(direction.angle())
		for sample: int in 100:
			var motion: Vector2 = direction * (1.55 if sample < 67 else -1.25)
			at += motion
			var xf: Transform2D = support.draw(at, facing, SCALE, motion)
			if not xf.is_finite() or xf.determinant() <= 0.0:
				return false
			if support.row < 0 or support.row >= support.book.count:
				return false
			if absf(xf.y.x) > SCALE.x * 0.251 or absf(xf.y.y - SCALE.y) > SCALE.y * 0.161:
				return false
			var point: Vector4 = support.book.ink(facing, support.row)
			if not support.shoe.is_equal_approx(xf * Vector2(point.x, point.y)):
				return false
	return true


func test_a_registered_support_holds_even_as_the_drawing_changes() -> void:
	var support: FoeSupport = _cast(StreetCopWalk.EIGHT)
	var at := Vector2(92, 40)
	var foot: Vector2
	var changed: int = 0
	var prior: int = -1
	for tick: int in 100:
		at.x += 0.8
		var xf: Transform2D = support.draw(at, PROFILE, SCALE, Vector2.RIGHT * 0.8)
		var p: Vector4 = support.book.marks[16 + support.row]
		var shoe: Vector2 = xf * Vector2(p.x, p.y)
		if prior >= 0 and prior >> 2 == support.row >> 2:
			assert_almost_eq(shoe, foot, Vector2.ONE * 0.002)
			changed += int(prior != support.row)
		prior = support.row
		foot = shoe
	assert_gt(changed, 7)


func test_mirroring_a_diagonal_mirrors_the_entire_trajectory() -> void:
	var a: FoeSupport = _cast(CastSwatAnchors.EIGHT, "p70")
	var b: FoeSupport = _cast(CastSwatAnchors.EIGHT, "p70")
	var mirror := Vector2(-1, 1)
	for i: int in 67:
		var at: Vector2 = Vector2(0.6, -0.75) * i
		var l: Transform2D = a.draw(at, Vector2i(3, 0), SCALE, Vector2.ZERO)
		var r: Transform2D = b.draw(at * mirror, Vector2i(3, 1), SCALE, Vector2.ZERO)
		assert_eq(a.row, b.row)
		assert_almost_eq(l.origin * mirror, r.origin, Vector2.ONE * 0.001)
		assert_almost_eq(l.y * mirror, r.y, Vector2.ONE * 0.001)


func test_teleports_and_repeated_renders_have_no_old_contact() -> void:
	var a: FoeSupport = _cast(CastContractorAnchors.EIGHT)
	var b: FoeSupport = _cast(CastContractorAnchors.EIGHT)
	for i: int in 23:
		var xf: Transform2D = a.draw(Vector2.RIGHT * i, PROFILE, SCALE, Vector2.RIGHT)
		assert_eq(a.draw(Vector2.RIGHT * i, PROFILE, SCALE, Vector2.ZERO), xf)
	var at := Vector2(1100, 2130)
	var shifted: Transform2D = a.draw(at, PROFILE, SCALE, Vector2.LEFT)
	assert_eq(shifted, b.draw(at, PROFILE, SCALE, Vector2.LEFT))
	assert_lt(shifted.origin.distance_to(at), 12.0, "first backward step after a release")


func test_pool_handover_is_neither_a_sprint_nor_a_step() -> void:
	var warp: float = SimConst.PX_PER_M * 2.0 * SimClock.TICK_RATE
	assert_eq(StreetCopWalk.gait(warp, true), 0.0)
	assert_eq(StreetCopWalk.gait(warp, false), warp / SimConst.PX_PER_M)
	assert_eq(StreetCopWalk.gait(5.5 * SimConst.PX_PER_M, true), 5.5)
	var at := Vector2(220, 540)
	var rig: FoeSupport = _cast(StreetCopWalk.EIGHT)
	var rest: FoeSupport = _cast(StreetCopWalk.EIGHT)
	var step: Transform2D = rig.draw(Vector2.ZERO, PROFILE, SCALE, Vector2.RIGHT)
	step = rig.draw(at, PROFILE, SCALE, Vector2.RIGHT * 2.0 * SimConst.PX_PER_M)
	assert_eq(step, rest.draw(at, PROFILE, SCALE, Vector2.ZERO))
	assert_eq(rig.travel, Vector2.ZERO)
	assert_eq(rig.row, 0)


func test_perpendicular_strafing_exchanges_feet_without_a_jerk_at_the_shoulders() -> void:
	var support: FoeSupport = _cast(CastThugAnchors.EIGHT, "p70")
	var facing := Vector2i(3, 1)
	var at := Vector2(200, 320)
	var drift := Vector2(0.6, -0.6)
	var previous: Vector2
	var worst: float = 0.0
	var changes: int = 0
	for sample: int in 120:
		at += drift
		var leg: int = support.row >> 2
		var xf: Transform2D = support.draw(at, facing, SCALE, drift)
		var ink: Vector4 = support.book.ink(facing, support.row)
		var shoulders: Vector2 = xf * Vector2(ink.z, ink.w) - at
		if sample:
			worst = maxf(worst, previous.distance_to(shoulders))
			changes += int(leg != (support.row >> 2))
		previous = shoulders
	assert_gte(changes, 3)
	assert_lt(worst, 8.0)


func test_curving_from_retreat_to_forward_restarts_the_forward_stride() -> void:
	var support: FoeSupport = _cast(CastThugAnchors.EIGHT, "p70")
	var at := Vector2(940, 80)
	var prior: int = -1
	var advances: int = 0
	var retreats: int = 0
	for tick: int in 156:
		var angle: float = PI * clampf((tick - 36.0) / 42.0, 0.0, 1.0)
		var drift: Vector2 = Vector2.LEFT.rotated(angle) * 1.2
		at += drift
		@warning_ignore("return_value_discarded")
		support.draw(at, PROFILE, SCALE, drift)
		if prior >= 0 and prior >> 2 == support.row >> 2 and prior != support.row:
			if tick < 36:
				assert_lt(support.row, prior)
				retreats += 1
			if tick >= 108:
				assert_gt(support.row, prior)
				advances += 1
		prior = support.row
	assert_gte(advances, 4)
	assert_gte(retreats, 3)


func test_the_carrier_loads_before_reversing_except_with_reduced_motion() -> void:
	LaunchArgs.parse(["--reduced-motion"])
	var quiet: float = _brake()
	LaunchArgs.parse([])
	var loaded: float = _brake()
	assert_gt(loaded, quiet + 0.5)
	assert_lt(loaded, quiet + 2.0)


func _brake() -> float:
	var support: FoeSupport = _cast(CastDoorAnchors.SHEET)
	var xf: Transform2D = support.draw(Vector2.ZERO, PROFILE, SCALE, Vector2.RIGHT)
	xf = support.draw(Vector2.RIGHT, PROFILE, SCALE, Vector2.RIGHT)
	xf = support.draw(Vector2.RIGHT * 1.25, PROFILE, SCALE, Vector2.RIGHT * 0.25)
	var p: Vector4 = support.book.ink(PROFILE, support.row)
	return (xf * Vector2(p.z, p.w)).y
