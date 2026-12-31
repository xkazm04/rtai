extends GutTest
## n45 shell-shadow (--shell-shadow-n45): what a shell of Krump's throws up reaches as far as it
## hits and no farther, without an even edge, and Rivet staggers away from the shell that hit him.

const REACH: float = 3.6

var _f: BossFight
var _s: KrumpStrikes


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"krump")
	_f = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), Vector2.ZERO)
	_s = (_f.moves as KrumpMoves).strikes
	KrumpCall.forced = 0
	KrumpShellFall.forced = 1


func after_each() -> void:
	KrumpCall.forced = -1
	KrumpShellFall.forced = -1


func _rivet(at: Vector2) -> Fighter:
	return Fighter.make(Fighter.Kind.RIVET, 1, at, 100.0)


func test_off_leaves_the_shells_as_they_were() -> void:
	KrumpShellFall.forced = 0
	var floor_node: Node2D = autofree(Node2D.new())
	assert_null(KrumpTells.new().big)
	assert_null(KrumpShellBurst.make(floor_node, null))


func test_the_earth_reaches_what_is_hit_and_has_no_even_edge() -> void:
	for at: Vector2 in [Vector2.ZERO, Vector2(12.3, -4.1), Vector2(-7.0, 9.9)] as Array[Vector2]:
		var tips: PackedFloat32Array = []
		var pts: PackedVector2Array = KrumpShellFall.earth(at, REACH, 3.0)
		for i: int in range(0, pts.size(), 2):
			tips.append_array([pts[i].length()])
		tips.sort()
		assert_lte(tips[-1], REACH + 0.001, "never past the hit")
		assert_gt(tips[-1], REACH * 0.95)
		assert_gt(tips[-1] - tips[0], REACH * 0.08, "not a ring")


func test_the_first_picture_of_the_burst_is_nearly_the_whole_of_it() -> void:
	var first: PackedVector2Array = KrumpShellFall.earth(Vector2.ZERO, REACH, 0.0)
	var full: PackedVector2Array = KrumpShellFall.earth(Vector2.ZERO, REACH, 5.0)
	for i: int in first.size():
		assert_gt(first[i].length(), full[i].length() * 0.85)


func test_the_grit_runs_as_far_as_the_shell_hits_and_no_farther() -> void:
	for i: int in KrumpShellFall.GRITS:
		var run: float = KrumpShellFall.grit(Vector2(3.0, 8.0), i, REACH).length()
		assert_between(run, REACH * KrumpShellFall.LEAST_K - 0.001, REACH + 0.001)


func test_rivet_staggers_away_from_a_later_shell() -> void:
	var r: Fighter = _rivet(Vector2(2.0, 0.0))
	r.hurt_dir = Vector2.UP
	_s.burst.append(Vector2.ZERO)
	_f.late_hit = _s.table.strike_damage
	var big: KrumpShellFall = KrumpShellFall.new()
	big._fight = _f
	big._struck(r, 5.0, &"boss_krump", r.pos, 1.0)
	assert_almost_eq(r.hurt_dir, Vector2.RIGHT, Vector2.ONE * 0.001)


func test_rivet_staggers_away_from_the_first_shell() -> void:
	var r: Fighter = _rivet(Vector2(0.0, 3.0))
	_f.attack = _f.spec.attacks[KrumpMoves.AIRSTRIKE]
	_f.state = BossFight.State.ACTIVE
	_f.origin = Vector2.ZERO
	_f.landed = true
	assert_eq(KrumpShellFall.shell_on(_f, r), Vector2.ZERO)


func test_another_blow_and_another_body_are_left_alone() -> void:
	var r: Fighter = _rivet(Vector2(2.0, 0.0))
	r.hurt_dir = Vector2.UP
	var big: KrumpShellFall = KrumpShellFall.new()
	big._fight = _f
	big._struck(r, 5.0, &"boss_stomp", r.pos, 1.0)
	assert_eq(r.hurt_dir, Vector2.UP, "no shell landed")
	_s.burst.append(Vector2.ZERO)
	_f.late_hit = 16.0
	var other: Fighter = Fighter.make(Fighter.Kind.GUARD, 2, Vector2(1.0, 0.0), 10.0)
	big._struck(other, 5.0, &"boss_krump", other.pos, 1.0)
	assert_eq(other.hurt_dir, Vector2.ZERO)
