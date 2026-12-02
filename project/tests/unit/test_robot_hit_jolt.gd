extends GutTest
## wk03 CB-04: --robot-jolt reads the hit's whole factor (the `damaged` k) and robot_jolt.json:
## an effective hit kicks at least 2x a resisted one on the same face (1.5x a plain one on the thug
## and gunner), a held Gatling never passes the cap or restarts its blow, off is the n36 answer.

var arena: CombatArena
var squad: ArenaSquad
var jolt: RobotHitJolt


func before_each() -> void:
	DamageResist.mode = &"on"
	DamageResist.floor_mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(4).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	jolt = RobotHitJolt.shipped()


func after_each() -> void:
	DamageResist.mode = &""
	DamageResist.floor_mode = &""
	RobotHitJolt.mode = &""


## The kick of `weapon` into `kind`'s front, its factor read as the game does.
func _front_kick(kind: StringName, weapon: StringName) -> float:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.facing = Vector2.LEFT
	var k: float = DamageReadout.read(f, weapon, Vector2.RIGHT, squad).k
	return jolt.kick(kind, weapon, k)


func test_effective_is_at_least_twice_resisted_on_the_armoured_fronts() -> void:
	var pairs: Array[Array] = [
		[&"sentry_turret", &"chainsaw", &"pistol"],
		[&"shield_robot", &"plasma_sword", &"pistol"],
		[&"war_machine", &"chainsaw", &"flamethrower"],
	]
	for p: Array in pairs:
		var kind: StringName = p[0]
		var good: StringName = p[1]
		var poor: StringName = p[2]
		var hit: float = _front_kick(kind, good)
		var resisted: float = _front_kick(kind, poor)
		assert_gte(hit, 2.0 * resisted, "%s %s %.3f vs %s %.3f" % [kind, good, hit, poor, resisted])


func test_effective_is_at_least_one_and_a_half_plain_on_thug_and_gunner() -> void:
	for kind: StringName in [&"robot_thug", &"robot_gunner"]:
		var hit: float = _front_kick(kind, &"chainsaw")
		var plain: float = _front_kick(kind, &"pistol")
		assert_gte(hit, 1.5 * plain, "%s %.3f vs %.3f" % [kind, hit, plain])


func test_the_kick_rises_with_the_factor_and_stops_at_the_cap() -> void:
	var last: float = 0.0
	for k: float in [0.1, 0.5, 0.9, 1.4, 1.6, 3.0]:
		var kick: float = jolt.kick(&"robot_thug", &"gatling", k)
		assert_gte(kick, last, "k %s" % k)
		last = kick
	assert_eq(jolt.read(0.5), RobotHitJolt.RESISTED)
	assert_eq(jolt.read(1.0), RobotHitJolt.PLAIN)
	assert_eq(jolt.read(1.5), RobotHitJolt.EFFECTIVE)
	assert_lte(jolt.kick(&"robot_thug", &"rocket_launcher", 4.0), jolt.cap_extent)


func test_hits_inside_the_window_add_toward_the_cap_and_outside_start_over() -> void:
	var b: float = 0.1
	for i: int in 40:
		b = jolt.add(b, 0.1, 1)
		assert_lte(b, jolt.cap_extent)
	assert_eq(b, jolt.cap_extent)
	assert_eq(jolt.add(b, 0.05, jolt.cap_window_ticks), 0.05)


func test_a_held_gatling_keeps_one_blow_and_never_passes_the_cap() -> void:
	RobotHitJolt.mode = &"on"
	var host: ArenaRobotRigs = autofree(ArenaRobotRigs.new())
	host.add_child(host.deaths)
	host.arena = arena
	var answer: RobotHitAnswer = RobotHitAnswer.new()
	answer.bind(host)
	host.add_child(answer)
	var thug: Fighter = squad.spawn_member(arena, Vector2.ZERO, &"robot_thug")
	thug.hp = 1000.0
	arena.hit_dir = Vector2.RIGHT
	var first: int = -1
	for t: int in range(1, 6):
		arena.tick = t
		arena.damage(thug, 0.01, arena.rivet.id, &"gatling")
		var b: RobotHitAnswer.Blow = answer._blows[thug]
		first = b.tick if first < 0 else first
		assert_eq(b.tick, first, "the blow's clock is kept")
		assert_lte(b.kick, jolt.cap_extent)
		assert_gt(b.kick, 0.0)


func test_off_keeps_the_n36_answer() -> void:
	RobotHitJolt.mode = &"off"
	var host: ArenaRobotRigs = autofree(ArenaRobotRigs.new())
	host.add_child(host.deaths)
	host.arena = arena
	var answer: RobotHitAnswer = RobotHitAnswer.new()
	answer.bind(host)
	host.add_child(answer)
	var thug: Fighter = squad.spawn_member(arena, Vector2.ZERO, &"robot_thug")
	thug.hp = 1000.0
	arena.damage(thug, 0.01, arena.rivet.id, &"gatling")
	assert_eq(answer._blows[thug].kick, 0.0)
	assert_eq(answer._blows[thug].read, TypeStagger.read(thug, &"gatling"))


## Peak screen px (64 px/m) the card's top (1.6 m up) moves under MachineJolt.jolted_gain for one
## hit of `weapon` into `kind`'s front: the far card's half of the on-screen answer.
func _peak_px(kind: StringName, weapon: StringName) -> float:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.facing = Vector2.LEFT
	var k: float = DamageReadout.read(f, weapon, Vector2.RIGHT, squad).k
	var gain: float = jolt.kick(kind, weapon, k) / jolt.extent
	var top: Vector2 = Vector2(0.0, -1.6 * 64.0)
	var peak: float = 0.0
	for age: int in MachineJolt.TICKS:
		var t: Transform2D = MachineJolt.jolted_gain(
			Transform2D.IDENTITY, Vector2.ZERO, gain, Vector2.RIGHT, age, 64.0
		)
		peak = maxf(peak, (t * top).distance_to(top))
	return peak


func test_the_card_moves_at_least_twice_as_far_for_an_effective_hit() -> void:
	var pairs: Array[Array] = [
		[&"sentry_turret", &"chainsaw", &"pistol", 2.0],
		[&"shield_robot", &"plasma_sword", &"pistol", 2.0],
		[&"war_machine", &"chainsaw", &"flamethrower", 2.0],
		[&"robot_thug", &"chainsaw", &"pistol", 1.5],
		[&"robot_gunner", &"chainsaw", &"pistol", 1.5],
	]
	for p: Array in pairs:
		var kind: StringName = p[0]
		var good: StringName = p[1]
		var poor: StringName = p[2]
		var ratio: float = p[3]
		var a: float = _peak_px(kind, good)
		var b: float = _peak_px(kind, poor)
		gut.p("%s: %s %.1f px, %s %.1f px" % [kind, good, a, poor, b])
		assert_gte(a, ratio * b, "%s %.1f vs %.1f px" % [kind, a, b])


func test_a_card_blow_keeps_its_clock_inside_the_window() -> void:
	var thug: Fighter = squad.spawn_member(arena, Vector2.ZERO, &"robot_thug")
	var blow: MachineJoltBlow = MachineJoltBlow.new()
	assert_eq(blow.watch(thug, 0, &"", 1.0, -1), -1)
	for t: int in range(10, 15):
		thug.hurt_tick = t
		assert_eq(blow.watch(thug, t, &"gatling", 1.0, t), t - 10)
		assert_lte(blow.gain * jolt.extent, jolt.cap_extent + 1e-6)
	thug.hurt_tick = 40
	assert_eq(blow.watch(thug, 40, &"gatling", 1.0, 40), 0, "outside the window: a new blow")


func test_table_reads_mounts_classes_and_the_add_rule() -> void:
	assert_almost_eq(jolt.mount_of(&"sentry_turret"), 0.72, 1e-6)
	assert_almost_eq(jolt.mount_of(&"robot_thug"), 0.9, 1e-6, "the default row")
	assert_eq(jolt.class_of(&"pistol"), &"light")
	assert_eq(jolt.class_of(&"katana"), &"blade")
	assert_eq(jolt.class_of(&"electro_baton"), &"blunt")
	assert_eq(jolt.class_of(&"no_such_gun"), &"medium")
	assert_almost_eq(jolt.add(0.1, 0.1, 1), 0.15, 1e-6, "the larger plus half the smaller")
	assert_almost_eq(jolt.add(0.1, 0.04, 1), 0.12, 1e-6)
	assert_almost_eq(jolt.add(0.2, 0.05, -1), 0.05, 1e-6, "no blow yet: the hit alone")
	assert_almost_eq(jolt.kick(&"robot_thug", &"gatling", 1.0), 0.15 * 1.0 * 0.85, 1e-6)
	assert_almost_eq(jolt.kick(&"war_machine", &"gatling", 1.0), 0.15 * 0.85 / 1.5, 1e-6)
	assert_almost_eq(jolt.kick(&"robot_thug", &"pistol", 0.5), 0.15 * 0.8 * 0.55, 1e-6)
	assert_eq(jolt.cap_window_ticks, 6)
	assert_almost_eq(jolt.machine_tilt_deg, 10.0, 1e-6)
