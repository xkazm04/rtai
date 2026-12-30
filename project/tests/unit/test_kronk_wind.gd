extends GutTest
## n45 kronk-sweep: off nothing is moved; on, the sweep winds the magnet up behind him, the backhand
## lifts the claw, the swing is drawn where the sim hits, and what is over lies on the ground.

const AT: Vector2 = Vector2(4.0, 0.0)

var _fight: BossFight
var _tick: int = 0


func before_each() -> void:
	KronkWind.forced = 1
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_fight.body.facing = Vector2.RIGHT
	_tick = 0


func after_each() -> void:
	KronkWind.forced = -1


func _to(id: StringName, state: BossFight.State, t: int) -> void:
	_fight.begin(_fight.spec.attacks[id], AT)
	while _fight.state != state or _fight.t < t:
		_tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, AT, 0.6)


func _magnet() -> Vector3:
	return KronkPoses.magnet(_fight)


## Where the magnet is round from the aim (rad).
func _round() -> float:
	return _fight.aim.angle_to(Vector2(_magnet().x, _magnet().y) - _fight.body.pos)


func test_the_sweep_winds_the_magnet_up_behind_him() -> void:
	_to(KronkWind.SWEEP, BossFight.State.WINDUP, _fight.spec.attacks[KronkWind.SWEEP].windup / 2)
	assert_gte(_magnet().z, 1.0, "off the ground")
	assert_gt(absf(_round()), deg_to_rad(120.0), "behind him")
	assert_lt(KronkCarriage.of(_fight, Vector2.LEFT).x, -20.0, "his trunk is thrown back too")
	assert_eq(KronkTrunk.pose_of(_fight), &"wind" if BossPoseFlag.on() else &"")


func test_the_swing_starts_and_runs_where_the_sim_hits() -> void:
	var a: BossAttack = _fight.spec.attacks[KronkWind.SWEEP]
	_to(KronkWind.SWEEP, BossFight.State.ACTIVE, 0)
	for i: int in a.active:
		var out: float = Vector2(_magnet().x, _magnet().y).distance_to(_fight.body.pos)
		assert_almost_eq(out + KronkPoses.DISC_M, a.range_m, 0.01, "out to its reach")
		assert_almost_eq(_magnet().z, KronkWind.LOW_M, 0.01, "low")
		assert_lte(absf(_round()), deg_to_rad(a.arc_deg) * 0.5 + 0.01, "inside its fan")
		_tick += 1
		@warning_ignore("return_value_discarded")
		_fight.step(_tick, AT, 0.6)


func test_the_drawn_swing_never_jumps_from_the_last_tick_of_the_tell() -> void:
	var a: BossAttack = _fight.spec.attacks[KronkWind.SWEEP]
	_to(KronkWind.SWEEP, BossFight.State.WINDUP, a.windup - 1)
	var before: Vector3 = _magnet()
	_to(KronkWind.SWEEP, BossFight.State.ACTIVE, 0)
	assert_lt(before.distance_to(_magnet()), 5.0)


func test_after_a_blow_the_magnet_lies_and_he_hangs_over_it() -> void:
	for id: StringName in [KronkWind.SWEEP, &"scrap_hurl"]:
		_to(id, BossFight.State.RECOVER, 20)
		assert_lt(_magnet().z, 1.0, "%s: on the ground" % id)
		assert_gt(KronkCarriage.of(_fight, Vector2.LEFT).z, 25.0, "%s: sunk" % id)
		_fight.state = BossFight.State.IDLE


func test_the_backhand_lifts_the_claw_and_the_magnet_makes_room() -> void:
	var a: BossAttack = _fight.spec.attacks[KronkWind.BACKHAND]
	_to(KronkWind.BACKHAND, BossFight.State.WINDUP, a.windup / 2)
	assert_gt(KronkPoses.claw(_fight).z, 3.0, "up")
	assert_between(_magnet().z, 1.0, KronkPoses.REST_H_M - 1.0, "the magnet makes room for it")
	_to(KronkWind.BACKHAND, BossFight.State.ACTIVE, 0)
	assert_almost_eq(KronkPoses.claw(_fight).z, KronkPoses.CLAW_H_M, 0.01, "it strikes low")


func test_off_every_pose_is_the_old_one() -> void:
	KronkWind.forced = 0
	var a: BossAttack = _fight.spec.attacks[KronkWind.SWEEP]
	_to(KronkWind.SWEEP, BossFight.State.WINDUP, a.windup - 1)
	assert_lt(_magnet().z, 1.0, "the old tell: down on the ground")
	assert_almost_eq(KronkPoses.claw(_fight).z, KronkPoses.CLAW_H_M, 0.001)
	assert_false(KronkWind.rigid(_fight))
	assert_eq(KronkWind.lit(_fight, 0.3, false), 0.3)
	assert_eq(KronkWind.fallen(_fight), Vector2.ZERO)
	assert_eq(KronkPoses.bend(_fight), Vector2.ZERO)


## A cultist who strikes behind him thins the giant out; one who only walks there does not.
func test_he_is_drawn_thin_over_a_striking_cultist() -> void:
	var view: KronkBodyView = autofree(KronkBodyView.new())
	var spec: BossSpec = BossSpec.shipped(&"kronk_cultist")
	var man: BossFight = BossFight.new(
		spec, RngRegistry.new(3).stream(spec.rng), Vector2(0.0, -3.0)
	)
	man.attack = spec.attacks[&"swipe"]
	var cult: KronkCult = autofree(KronkCult.new())
	cult.view = view
	view.fight = _fight
	view.adds = BossAdds.new()
	view.adds.fights.append(man)
	view._cult = cult
	cult.step(30)
	assert_eq(KronkCult.veil(view), 0.0, "he only walks")
	man.state = BossFight.State.ACTIVE
	cult.step(30)
	assert_almost_eq(KronkCult.veil(view), KronkCult.THIN, 0.01)
	assert_almost_eq(KronkCarriage.shade(_fight, KronkCult.veil(view)).a, 0.5, 0.01)


func test_a_magnet_about_to_strike_is_lit_and_a_spent_one_is_not() -> void:
	_to(KronkWind.SWEEP, BossFight.State.WINDUP, _fight.spec.attacks[KronkWind.SWEEP].windup / 4)
	assert_gt(KronkWind.lit(_fight, 0.0, false), 0.9)
	assert_eq(KronkWind.lit(_fight, 0.0, true), 0.0, "a jammed magnet stays dark")
	_to(KronkWind.SWEEP, BossFight.State.RECOVER, 20)
	assert_eq(KronkWind.lit(_fight, 0.0, false), 0.0)
	assert_lt(Vector2(_magnet().x, _magnet().y).distance_to(_fight.body.pos), 3.5, "at his feet")


## Whichever way he faces, the wound arm stands out beside him, away from Rivet, on the screen.
func test_from_every_side_the_wound_arm_is_clear_of_his_body() -> void:
	for i: int in 16:
		var way: Vector2 = Vector2.from_angle(TAU * i / 16.0)
		for id: StringName in KronkWind.SWING_ROWS:
			_fight.attack = _fight.spec.attacks[id]
			_fight.state = BossFight.State.WINDUP
			_fight.t = _fight.attack.windup / 2
			_fight.aim = way
			_fight.body.facing = way
			var at: Vector3 = _magnet() if id == KronkWind.SWEEP else KronkPoses.claw(_fight)
			var up: float = at.z - (at.y - _fight.body.pos.y)
			var sweeps: bool = id == KronkWind.SWEEP
			var out: float = absf(at.x - _fight.body.pos.x)
			assert_gte(out, 4.3 if sweeps else 2.5, "%s side %d: beside him" % [id, i])
			assert_between(up, 4.5, 8.1, "%s side %d: shoulder high" % [id, i])
			if not sweeps:
				assert_gt(KronkPoses.bend(_fight).y, 0.9, "side %d: the arm is cocked" % i)
				assert_eq(KronkPoses.bend(_fight).x, signf(at.x - _fight.body.pos.x))
			if absf(way.x) > 0.3:
				assert_lt((at.x - _fight.body.pos.x) * way.x, 0.0, "%s side %d: away" % [id, i])
