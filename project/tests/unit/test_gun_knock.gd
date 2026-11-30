extends GutTest
## Measure the world displacement the card sees after ReactLink receives a real wound event.

const DT: float = SimClock.TICK_DT
const SHOT: Vector2 = Vector2(0.8, -0.6)
const START: Vector2 = Vector2(59, 83)
var _arena: CombatArena
var _link: ReactLink
var _victim: Fighter
var _rigs: CharacterRigs
var _rig: CutRig


func before_each() -> void:
	var events: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), events, RngRegistry.new(23).stream(&"combat"))
	_victim = _arena.spawn_guard(Vector2(4, 0))
	_link = ReactLink.make(_arena)
	_rigs = autofree(CharacterRigs.new())
	_rig = autofree(CutRig.new())
	_rig.variant = RigVariant.crowd(5)
	_rig.scale = Vector2.ONE * CutRig.SC
	_rigs._by_actor[_victim.id] = _rig


func _hit(weapon: StringName) -> HumanReact:
	_rig.position = START
	_rig.facing = 1.3
	_arena.struck.emit(_victim, SHOT, false, weapon)
	_link.apply(_rigs)
	return _rig.react


func _trace(weapon: StringName, speed: float) -> Vector2:
	var r: HumanReact = _hit(weapon)
	var previous: float = 0.0
	var peak: Vector2 = Vector2.ZERO
	for tick: int in range(1, 38):
		_rig.position += SHOT * speed * DT * SimConst.PX_PER_M
		speed *= 0.88
		_rig.facing += 0.04
		_rig.rotation = _rig.facing
		_rig.aiming = true
		_rig.gun_out = true
		r.pre(_rig, DT)
		var shove: Vector3 = StreetWalkerHit.shove(_rig)
		var drawn: Vector2 = Vector2(shove.x, shove.y)
		var net: float = (_rig.position - START + drawn).dot(SHOT)
		assert_almost_eq(drawn.cross(SHOT), 0.0, 0.001, "stays on original shot axis")
		if tick <= roundi(r.hold_s / DT):
			assert_gte(net + 0.001, previous, "%s reversed on tick %d" % [weapon, tick])
		if tick > 12 and tick <= 25:
			assert_lte(absf(net - previous), 3.0, "%s release step %d" % [weapon, tick])
		var aiming: bool = not r.active() or r.progress() >= 0.7
		assert_eq(_rig.aiming, aiming)
		assert_eq(_rig.gun_out, aiming)
		peak = peak.max(Vector2(drawn.dot(SHOT), absf(shove.z)))
		previous = net
	return peak


func test_the_shove_hands_over_and_the_gun_weighs_both_throw_and_lean() -> void:
	var light: Vector2 = _trace(&"machine_pistol", 1.2)
	var gatling: Vector2 = _trace(&"gatling", 1.4)
	var pistol: Vector2 = _trace(&"pistol", 1.5)
	var rifle: Vector2 = _trace(&"assault-rifle", 0.0)
	var gloria: Vector2 = _trace(&"gloria", 2.4)
	for axis: int in 2:
		assert_lt(light[axis], gatling[axis])
		assert_lt(gatling[axis], pistol[axis])
		assert_lt(pistol[axis], rifle[axis])
		assert_lt(rifle[axis], gloria[axis])
	assert_gte(pistol.x, 8.0)
	assert_gte(gloria.x, 11.0)
	assert_almost_eq(rad_to_deg(gloria.y), 12.0, 0.1)
	assert_almost_eq(_rig.react.hold_s, 18.0 * DT, 0.00001)
	assert_true(_link.scorched.is_empty())


func test_a_stationary_body_holds_until_release_then_eases_out_over_ten_ticks() -> void:
	var r: HumanReact = _hit(&"gloria")
	for tick: int in range(1, 30):
		r.pre(_rig, DT)
		var attack: float = smoothstep(0.0, 2.0, tick)
		var release: float = 1.0 - smoothstep(18.0, 28.0, tick)
		assert_almost_eq(r.off.length(), (112.0 * 1.4) * attack * release, 0.001)


func test_burst_restarts_at_the_next_contact_and_weight_does_not_accumulate() -> void:
	var r: HumanReact = _hit(&"gatling")
	_rig.position += SHOT * 7.5
	r.pre(_rig, DT)
	_arena.struck.emit(_victim, SHOT, false, &"gatling")
	_link.apply(_rigs)
	r.pre(_rig, DT)
	assert_almost_eq(r.off.length(), 112.0 * 0.8 * 0.5, 0.001)


func test_planted_walk_reapplies_the_remaining_shove_at_draw_time() -> void:
	var r: HumanReact = _hit(&"pistol")
	_rig.body = Node2D.new()
	_rig.add_child(_rig.body)
	_rig.head = Node2D.new()
	_rig.body.add_child(_rig.head)
	_rig.head_card = Sprite2D.new()
	_rig.head.add_child(_rig.head_card)
	_rig.head_card.set_meta(StreetWalkerCards.ON, "cop_patrol_planted8_armed_walk.png")
	var pin: StreetCopWalk.RigContact = StreetCopWalk.RigContact.new()
	pin.pinned = true
	_rig.head_card.set_meta(StreetCopWalk.CONTACT, pin)
	_rig.rotation = _rig.facing
	_rig.position += SHOT * 5.0
	r.pre(_rig, 13.0 * DT)
	_rig.head_card.global_position = _rig.position
	r.post(_rig)
	assert_almost_eq((pin.placed.origin - START).dot(SHOT), 11.2, 0.001)
	assert_true(_rig.head_card.global_transform.is_equal_approx(pin.placed))


func test_the_old_length_restores_the_old_offsets_even_with_a_shove() -> void:
	_link.pipe.table._len[&"flinch"] = 0.24
	var r: HumanReact = _hit(&"pistol")
	for tick: int in range(1, 16):
		_rig.position += SHOT * 0.4
		r.pre(_rig, DT)
		var k: float = tick * DT / 0.24
		var e: float = smoothstep(0.0, 0.15, k) if k < 0.15 else 1.0 - smoothstep(0.15, 1.0, k)
		assert_almost_eq(r.off.length(), 80.0 * e, 0.001)


func test_riot_front_and_melee_families_keep_their_own_offsets() -> void:
	_rig.variant = RigVariant.crowd(6)
	_rig.facing = (-SHOT).angle()
	_arena.struck.emit(_victim, SHOT, false, &"gloria")
	_link.apply(_rigs)
	var r: HumanReact = _rig.react
	assert_eq(r.kind, &"shield")
	r.pre(_rig, DT)
	assert_eq(r.off, Vector2.ZERO)
	assert_gt(r.slide.length(), 0.0)
	assert_almost_eq(r.length, 0.4, 0.02, "gloria weighs the block a hair longer, not slower")
	for family: StringName in [&"fold", &"spin", &"stagger", &"stun"]:
		r.play(_rig, family, SHOT, _link.pipe.table)
		GunKnock.apply(r, 1.4)
		assert_eq(r.hold_s, 0.0)
		assert_eq(r.lean_k, 1.0)
		assert_eq(r.travel, _link.pipe.table.travel(family) * HumanReact.PX_M)
		assert_eq(r.snap_px, _link.pipe.table.snap(family) * HumanReact.PX_M)
		assert_eq(r.length, _link.pipe.table.length(family))
