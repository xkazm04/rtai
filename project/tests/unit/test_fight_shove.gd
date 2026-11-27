extends GutTest

var arena: CombatArena
var table: WeaponTable
var victim: Fighter
var axis: Vector2 = Vector2(0.6, -0.8)


func before_each() -> void:
	LaunchArgs.parse([])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(1).stream(&"combat"))
	arena.areas = FightAreas.new()
	table = WeaponTable.shipped()
	victim = Fighter.make(Fighter.Kind.GUARD, 1, Vector2.ZERO, 100)
	victim.archetype = &"patrol_cop"
	arena.hostiles.append(victim)


func after_each() -> void:
	LaunchArgs.parse()
	GunFxWound.use(null)


func _round(id: StringName) -> void:
	var shot: Shot = Shot.new()
	shot.spec = table.weapon(id)
	shot.vel = axis * shot.spec.speed_mps
	shot.damage = 0.5
	arena.areas.land(arena, shot, victim, victim.pos)


func _step() -> void:
	arena.areas.step(arena)
	arena.tick += 1


func test_pistol_pushes_patrol_cop_along_hit_and_interrupts_its_burst() -> void:
	victim.burst_left = 2
	_round(&"pistol")
	_step()
	var fx: FighterFx = arena.areas.effect(victim)
	assert_eq(fx.stun_ticks, 6)
	var first: float = victim.pos.dot(axis)
	assert_almost_eq(first, 1.5 * SimClock.TICK_DT, 0.00001)
	for i: int in 6:
		arena._step_hostile(victim)
		assert_true(arena.shots.is_empty())
		assert_eq(victim.burst_left, 0)
		var before: Vector2 = victim.pos
		_step()
		assert_almost_eq((victim.pos - before).dot(axis), first * pow(0.88, i + 1), 0.00001)
	assert_false(fx.holds())
	for i: int in 40:
		_step()
	assert_between(victim.pos.length(), 0.15, 0.25)
	assert_almost_eq(victim.pos.normalized().dot(axis), 1.0, 0.00001)
	assert_false(arena.areas.shove.moving(victim.id))


func test_fire_into_a_war_machine_caps_the_whole_burst_then_recovers() -> void:
	victim.archetype = &"war_machine"
	for i: int in 60:
		if i % 4 == 0:
			_round(&"gatling")
		_step()
	assert_between(victim.pos.length(), 0.06, 0.10)
	for i: int in 60:
		_step()
	var rested: Vector2 = victim.pos
	_round(&"gatling")
	_step()
	assert_gt((victim.pos - rested).dot(axis), 0.0)


func test_two_recoils_with_different_directions_have_different_digest_bytes() -> void:
	_round(&"pistol")
	var a: StreamPeerBuffer = StreamPeerBuffer.new()
	arena.areas.shove.write_state(a)
	assert_gt(a.data_array.size(), 0)
	arena.areas.shove.forget(victim.id)
	axis = -axis
	_round(&"pistol")
	var b: StreamPeerBuffer = StreamPeerBuffer.new()
	arena.areas.shove.write_state(b)
	assert_ne(a.data_array, b.data_array)


func test_disabled_and_lethal_hits_do_not_start_a_shove_or_hold() -> void:
	LaunchArgs.parse(["--hit-shove=off"])
	_round(&"pistol")
	_step()
	assert_eq(victim.pos, Vector2.ZERO)
	assert_false(arena.areas.effect(victim).holds())
	LaunchArgs.parse([])
	victim.hp = 0.1
	_round(&"pistol")
	assert_false(victim.alive())
	assert_false(arena.areas.shove.moving(victim.id))
	assert_false(arena.areas.effect(victim).holds())


func test_robot_plasma_contact_throws_sparks_and_no_blood() -> void:
	var blood: CombatBlood = autofree(CombatBlood.new())
	var link: ReactLink = ReactLink.make(arena)
	ShieldSparks.wire(link, arena, func() -> CombatBlood: return blood)
	GunFxWound.use(blood)
	victim.machine = true
	victim.archetype = &"robot_gunner"
	_round(&"plasma_rifle")
	assert_gt(blood.oil.drops, 0)
	assert_eq(blood.blood.drops, 0)


func test_flame_recoils_once_while_later_puffs_refresh_the_burn() -> void:
	_round(&"flamethrower")
	_step()
	var first: float = victim.pos.dot(axis)
	assert_gt(first, 0.0)
	var fx: FighterFx = arena.areas.effect(victim)
	var hold: int = fx.stun_ticks
	var before: Vector2 = victim.pos
	_round(&"flamethrower")
	_step()
	assert_almost_eq((victim.pos - before).dot(axis), first * 0.88, 0.00001)
	assert_eq(fx.stun_ticks, hold - 1)
	assert_eq(fx.burn_ticks, table.weapon(&"flamethrower").dot_ticks - 1)


func test_human_body_wound_uses_blood_even_when_the_riot_shield_pose_plays() -> void:
	var blood: CombatBlood = autofree(CombatBlood.new())
	var link: ReactLink = ReactLink.make(arena)
	ShieldSparks.wire(link, arena, func() -> CombatBlood: return blood)
	GunFxWound.use(blood)
	victim.archetype = &"riot_cop"
	_round(&"pistol")
	link.blocked.emit(victim.id, axis)
	assert_gt(blood.blood.drops, 0)
	assert_eq(blood.oil.drops, 0)


func test_sentry_turret_takes_pistol_damage_without_travel_or_a_stagger_hold() -> void:
	victim.archetype = &"sentry_turret"
	victim.machine = true
	var link: HitLink = HitLink.make(arena, HitFeel.shipped(), table)
	var hp: float = victim.hp
	_round(&"pistol")
	assert_lt(victim.hp, hp)
	assert_false(arena.areas.shove.moving(victim.id))
	assert_false(arena.areas.effect(victim).holds())
	for i: int in 45:
		_step()
		link.step()
	assert_eq(victim.pos, Vector2.ZERO)


func test_robot_travel_scales_with_mass_for_the_same_pistol_round() -> void:
	var link: HitLink = HitLink.make(arena, HitFeel.shipped(), table)
	var cop: Fighter = victim
	var scales: Dictionary[StringName, float] = {
		&"robot_thug": 0.65, &"robot_gunner": 0.65, &"shield_robot": 0.45
	}
	_round(&"pistol")
	for kind: StringName in scales:
		victim = Fighter.make(Fighter.Kind.GUARD, arena.hostiles.size() + 1, Vector2.ZERO, 100)
		victim.machine = true
		victim.archetype = kind
		arena.hostiles.append(victim)
		_round(&"pistol")
	for i: int in 45:
		_step()
		link.step()
	assert_gt(cop.pos.length(), 0.0)
	for robot: Fighter in arena.hostiles:
		if robot != cop:
			assert_almost_eq(
				robot.pos.dot(axis), cop.pos.dot(axis) * scales[robot.archetype], 0.00001
			)
			assert_false(arena.areas.shove.moving(robot.id))
