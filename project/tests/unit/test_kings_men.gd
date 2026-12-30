extends GutTest
## KingMen (n45 --kings-men-n45): the guards the sim puts beside King's car are the men who rode it,
## they land on the sim's tick and place, all look at Rivet, and the decree shows on their bodies.

const RIVET: Vector2 = Vector2(16.0, 7.0)

var _king: KingRigs = null
var _fight: BossFight = null
var _adds: BossAdds = null


func before_each() -> void:
	ViewMode.select("tilt")
	LaunchArgs.parse(PackedStringArray(["--kings-men-n45=on", "--guard-poses-n45=on"]))
	var spec: BossSpec = BossSpec.shipped(&"king")
	_fight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	(_fight.moves as KingMoves).arm(_fight, KingDuel.shipped())
	_fight.start(0)
	_adds = BossAdds.new()
	_king = add_child_autofree(KingRigs.new())
	if _king.men != null:
		_king.men.rivet = RIVET


func after_each() -> void:
	if _king._riders.get_parent() == null:
		_king._riders.free()
	ViewMode.select("top")
	LaunchArgs.parse(PackedStringArray())


## One more tick of the fight as the script here has it, drawn.
func _tick() -> void:
	_fight._tick += 1
	_fight.t += 1
	_king.pose(_fight, _adds, Vector2.ZERO)


## The leap's tell up to its last tick; then the sim's two guards.
func _leap() -> void:
	_fight.attack = _fight.spec.attacks[&"gang_leap"]
	_fight.state = BossFight.State.WINDUP
	_fight.t = 0
	for _i: int in _fight.attack.windup - 1:
		_tick()


func _call_in(n: int) -> void:
	var row: BossSpec = BossSpec.shipped(&"king_gang")
	var dice: RandomNumberGenerator = RngRegistry.new(3).stream(row.rng)
	var spots: Array[Vector2] = KingMen.places(_fight, _adds, n)
	for i: int in n:
		var f: BossFight = BossFight.new(row, dice, _fight.body.pos + spots[i])
		f.body.id = BossAdds.FIRST_ID + _adds.fights.size()
		_adds.fights.append(f)


func _seen() -> int:
	var n: int = 0
	for id: int in _king._rigs:
		n += int(id != _fight.body.id and _king._rigs[id].visible)
	return n


func test_nothing_of_it_with_the_switch_off() -> void:
	LaunchArgs.parse(PackedStringArray(["--kings-men-n45=off"]))
	assert_null(KingMen.enrol())
	LaunchArgs.parse(PackedStringArray(["--kings-men-n45=on"]))
	assert_not_null(KingMen.enrol())
	ViewMode.select("top")
	assert_null(KingMen.enrol(), "straight down there is no height to jump")


func test_two_riders_become_the_two_guards() -> void:
	_tick()
	assert_eq(_seen(), 4)
	_leap()
	assert_eq(_seen(), 4)
	var men: Array[CutRig] = []
	for i: int in KingRigs.RIDERS.size():
		men.append(_king._rigs[KingRigs.RIDER_ID + i])
	_call_in(2)
	_fight.state = BossFight.State.ACTIVE
	_fight.t = 0
	_tick()
	assert_eq(_seen(), 4, "never more men than rode")
	assert_eq(_king.rider_marks().size(), 2, "two places are empty")
	for f: BossFight in _adds.fights:
		var rig: CutRig = _king._rigs[f.body.id]
		assert_true(men.has(rig), "the guard is a man from the car")
		var off: float = rig.position.distance_to(Ink.px(f.body.pos)) / Ink.PX_PER_M
		assert_lt(off, 0.35, "he lands where the sim has him")
	_fight.state = BossFight.State.IDLE
	for _i: int in 60:
		_tick()
	assert_eq(_seen(), 4, "nobody gets back on")


func test_who_stays_keeps_his_height() -> void:
	_leap()
	for state: BossFight.State in [BossFight.State.WINDUP, BossFight.State.RECOVER]:
		_fight.state = state
		_king.pose(_fight, _adds, Vector2.ZERO)
		for i: int in KingRigs.RIDERS.size():
			var rig: CutRig = _king._rigs[KingRigs.RIDER_ID + i]
			assert_almost_eq(rig.scale.x, CutRig.SC * rig.plan.size_k, 0.0001, "rider %d" % i)


func test_the_jump_is_in_the_air_and_the_shadow_stays_below() -> void:
	_leap()
	var low: float = 0.0
	for id: int in _king._rigs:
		var lift: float = _king._rigs[id].get_meta(RigCastShadows.CAST_LIFT, 0.0)
		low = maxf(low, lift)
	assert_gt(low, 0.0, "on the way down his feet are still off the street")


func test_a_cut_tell_puts_him_back() -> void:
	_leap()
	_fight.state = BossFight.State.IDLE
	for _i: int in 40:
		_tick()
	assert_eq(_king.rider_marks().size(), 4)
	for i: int in KingRigs.RIDERS.size():
		var rig: CutRig = _king._rigs[KingRigs.RIDER_ID + i]
		var place: Vector2 = Ink.px(_fight.body.pos + KingRigs.ride_m(_fight, i))
		assert_lt(rig.position.distance_to(place), 2.0)


func test_all_four_look_at_rivet() -> void:
	for at: Vector2 in [Vector2(20, 4), Vector2(10, 14), Vector2(0, 4), Vector2(10, -6)]:
		_king.men.rivet = at
		for _i: int in 90:
			_tick()
		for i: int in KingRigs.RIDERS.size():
			var rig: CutRig = _king._rigs[KingRigs.RIDER_ID + i]
			var to: float = (Ink.px(at) - rig.position).angle()
			assert_almost_eq(wrapf(rig.facing - to, -PI, PI), 0.0, 0.25, "rider %d" % i)
			var turned: Vector2i = RigHeadCard.frame_of(rig.head.global_rotation)
			assert_eq(rig.head_card.flip_h, turned.y == 0, "the strip is drawn looking left")


func test_the_shaken_rider_is_thrown_and_lies() -> void:
	_tick()
	var span: float = 1.0 - _fight.spec.phases[1].hp_below
	_fight.body.hp = _fight.spec.hp * (1.0 - span * 0.5)
	for _i: int in 40:
		_tick()
	var rig: CutRig = _king._rigs[KingRigs.RIDER_ID + 2]
	assert_true(rig.visible, "he does not vanish")
	assert_true(rig.dead)
	assert_eq(_king.men.shaken(_fight), 1)
	var head: Vector2 = rig.head_card.global_position - rig.global_position
	assert_gt(absf(head.x), absf(head.y), "his head is beside his feet")


func test_the_decree_burns_on_them_and_goes_out() -> void:
	_call_in(1)
	_tick()
	_adds.buff_until = _fight.now() + 40
	for _i: int in 30:
		_tick()
	var rig: CutRig = _king._rigs[BossAdds.FIRST_ID]
	assert_eq(_king.men.temper.heat, 1.0)
	assert_ne(rig.sides[BodyPlan.L].fore.self_modulate, Color.WHITE)
	for _i: int in 60:
		_tick()
	assert_eq(_king.men.temper.heat, 0.0)
	assert_eq(rig.sides[BodyPlan.L].fore.self_modulate, Color.WHITE)


func test_no_arm_goes_up_with_the_heat() -> void:
	_call_in(1)
	_adds.buff_until = 10000
	for _i: int in 60:
		_tick()
	var rig: CutRig = _king._rigs[BossAdds.FIRST_ID]
	for side: RigLimbs in rig.sides:
		var hand: Vector2 = rig.torso.global_transform * side.j_hand
		var shoulder: Vector2 = rig.torso.global_transform * side.j_shoulder
		assert_gt(hand.y, shoulder.y, "both fists hang low: a raised one is the blow's tell")
