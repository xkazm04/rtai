extends GutTest
## n36 routes2 W1 + W2. W2: an electric kill on the war machine (never shut down) plays its own
## overload, declared as the boss's electric row in robot_deaths.json; `--war-overload=off` keeps
## the power-down. W1: the chainsaw fatality ends with the katana's core pop (`--war-saw-pop`).

var _arena: CombatArena
var _deaths: RobotDeaths
var _rig: CutRig
var _h: Fighter
var _launch: PackedStringArray = PackedStringArray()


func before_each() -> void:
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat"))
	_deaths = add_child_autofree(RobotDeaths.new())
	_deaths.bind(_arena)
	_rig = add_child_autofree(CutRig.new())
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	card.texture = ImageTexture.create_from_image(Image.create(200, 160, false, Image.FORMAT_RGBA8))
	card.hframes = 5
	card.vframes = 2
	card.frame_coords = Vector2i(3, 1)
	card.centered = false
	card.offset = Vector2(-20.0, -80.0)
	_rig.set_meta(&"pile_driver_card", card)
	_h = Fighter.make(Fighter.Kind.GUARD, 41, Vector2(1.0, 1.0), 8.0)
	_h.machine = true
	_h.archetype = &"war_machine"
	_h.hp = 0.0
	_arena.hostiles.append(_h)


func after_each() -> void:
	LaunchArgs.parse(_launch)


func _kill(weapon: StringName, flags: Array[String]) -> RobotDeathFx:
	LaunchArgs.parse(PackedStringArray(flags))
	_arena.kill_landed.emit(_h, weapon, Vector2.RIGHT, _h.pos, &"shot")
	var type: StringName = _deaths.type_of(_h.id)
	return _deaths.play(_h, _rig, RobotDeathType.kind_of(type, true), Vector2.RIGHT)


func _f(m: ShaderMaterial, key: StringName) -> float:
	var v: float = m.get_shader_parameter(key)
	return v


func test_the_boss_row_declares_the_electric_overload() -> void:
	var t: RobotDeathTable = RobotDeathTable.shipped()
	var std: StringName = RobotDeathType.STANDARD
	assert_eq(t.boss_death_of(&"war_machine", DamageTypes.ELECTRIC, std), &"robot_overloaded")
	assert_eq(t.draw_of(&"robot_overloaded"), &"overload")
	assert_eq(t.boss_death_of(&"robot_thug", DamageTypes.ELECTRIC, std), std, "only the boss")
	assert_eq(t.boss_death_of(&"war_machine", DamageTypes.FIRE, &"x"), &"x", "no row: shared")
	assert_eq(t.death_of(DamageTypes.ELECTRIC, std), std, "small robots keep their shutdowns")


func test_boss_kind_needs_live() -> void:
	var e: StringName = DamageTypes.ELECTRIC
	var std: StringName = RobotDeathType.STANDARD
	assert_eq(RobotDeathType.boss_kind(&"war_machine", e, std, true), &"robot_overloaded")
	assert_eq(RobotDeathType.boss_kind(&"war_machine", e, std, false), std)


func test_every_electric_weapon_overloads_the_war_machine() -> void:
	for weapon: StringName in [&"electro_baton", &"electro_gun", DamageTypes.SHOCK_ID]:
		assert_eq(DamageTypes.of_weapon(weapon), DamageTypes.ELECTRIC, String(weapon))
	var fx: RobotDeathFx = _kill(&"electro_baton", ["--war-overload=on"])
	assert_true(fx is RobotDeathOverload)
	assert_eq(fx.kind, &"robot_overloaded")
	assert_true(fx.war)


func test_off_powers_it_down_as_before() -> void:
	assert_null(_kill(&"electro_baton", ["--war-overload=off"]), "the standard power-down")


func test_robot_deaths_off_keeps_the_power_down() -> void:
	assert_null(_kill(&"electro_baton", ["--war-overload=on", "--robot-deaths=off"]))


func test_a_small_robot_is_untouched() -> void:
	_h.archetype = &"robot_thug"
	assert_null(_kill(&"electro_baton", ["--war-overload=on"]))


func test_the_lamps_read_the_drawn_cell() -> void:
	var fx: RobotDeathOverload = (
		_kill(&"electro_baton", ["--war-overload=on"]) as RobotDeathOverload
	)
	assert_eq(fx.lamps.size(), 1)
	var m: ShaderMaterial = fx.lamps[0]
	var cell: Rect2 = m.get_shader_parameter(&"cell")
	assert_eq(cell, Rect2(0.6, 0.5, 0.2, 0.5), "frame (3, 1) of 5 x 2")
	var cell_px: Vector2 = m.get_shader_parameter(&"cell_px")
	assert_eq(cell_px, Vector2(40.0, 80.0))
	assert_eq(_f(m, &"fail_to"), 48.0)


func test_the_surge_flares_then_it_sags_and_dims() -> void:
	var fx: RobotDeathOverload = (
		_kill(&"electro_baton", ["--war-overload=on"]) as RobotDeathOverload
	)
	var m: ShaderMaterial = fx.lamps[0]
	_arena.tick += RobotDeathOverload.SURGE - 1
	fx.step()
	assert_eq(_f(m, &"flare"), 0.0)
	assert_eq(_f(m, &"age"), 55.0)
	_arena.tick += 1
	fx.step()
	assert_eq(_f(m, &"flare"), 1.0, "the last surge lights every lamp")
	assert_almost_eq(fx.pivot.scale.y, 1.04, 0.0001, "the jolt")
	_arena.tick += RobotDeathOverload.FLARE_TICKS
	fx.step()
	assert_eq(_f(m, &"flare"), 0.0)
	_arena.tick = RobotDeathOverload.SAG.y + 10
	fx.step()
	assert_almost_eq(fx.pivot.scale.y, 0.8, 0.0001, "sagged on its legs")
	assert_almost_eq(fx.pivot.rotation, -0.1, 0.0001, "leaning toward Rivet")
	assert_almost_eq(_f(m, &"dim"), 0.28, 0.0001)


func test_the_arcs_crawl_on_the_body() -> void:
	var fx: RobotDeathOverload = (
		_kill(&"electro_baton", ["--war-overload=on"]) as RobotDeathOverload
	)
	var a: PackedVector2Array = fx.crawl(0, 0)
	var b: PackedVector2Array = fx.crawl(0, 20)
	assert_eq(a.size(), 3)
	assert_ne(a[0], b[0], "the ends wander")
	for p: Vector2 in a + b:
		assert_true(p.y <= -0.09 * fx.height_px and p.y >= -0.86 * fx.height_px, str(p))


func test_the_chainsaw_finish_off_has_no_pop() -> void:
	assert_false((_kill(&"chainsaw", ["--war-saw-pop=off"]) as RobotDeathBurst).pop)


func test_both_ship_on_by_default() -> void:
	assert_true(_kill(&"electro_baton", []) is RobotDeathOverload, "the overload with no flag")
	assert_true(RobotDeathType.war_saw_pop())


func test_the_surge_timeline() -> void:
	var fx: RobotDeathOverload = (
		_kill(&"electro_baton", ["--war-overload=on"]) as RobotDeathOverload
	)
	var s: int = RobotDeathOverload.SURGE
	assert_eq(fx.shudder(s), 0.0, "no shudder once it surged")
	assert_ne(fx.shudder(5), 0.0, "it shudders while the current crawls")
	for a: int in s:
		assert_true(absf(fx.shudder(a)) <= 0.018 * fx.ppm + 0.0001, str(a))
	assert_almost_eq(
		fx.shudder(5), sin(5 * 2.9) * 0.018 * fx.ppm * (0.5 + 0.5 * 5.0 / 56.0), 0.0001
	)
	assert_false(fx.leaping(s - 1))
	assert_true(fx.leaping(s))
	assert_true(fx.leaping(s + 9))
	assert_false(fx.leaping(s + 10))
	assert_eq(fx.scorch_px(s - 1), 0.0)
	assert_almost_eq(fx.scorch_px(s + 4), 0.6 * fx.ppm, 0.001)
	assert_almost_eq(fx.scorch_px(s + 40), 1.2 * fx.ppm, 0.001)
	assert_eq(fx.ember_age(s - 1), -1)
	assert_eq(fx.ember_age(s + 30), 1)
	assert_eq(fx.ember_age(RobotDeathOverload.EMBERS_UNTIL), -1)


func test_reduced_motion_holds_still() -> void:
	var fx: RobotDeathOverload = (
		_kill(&"electro_baton", ["--war-overload=on"]) as RobotDeathOverload
	)
	fx.still = true
	assert_eq(fx.shudder(5), 0.0)


func test_the_arcs_span_the_body() -> void:
	var fx: RobotDeathOverload = (
		_kill(&"electro_baton", ["--war-overload=on"]) as RobotDeathOverload
	)
	var h: float = fx.height_px
	var half_w: float = fx.width_px * 0.5
	for i: int in RobotDeathOverload.ARCS:
		for a: int in range(0, 56, 7):
			var p: PackedVector2Array = fx.crawl(i, a)
			assert_true(p[0].y <= -0.25 * h + 0.01 and p[0].y >= -0.85 * h - 0.01, "from %s" % p[0])
			assert_true(absf(p[0].x) <= 0.8 * half_w + 0.01, "across %s" % p[0])
			assert_true(p[2].y > p[0].y, "the arc runs down the body")
			assert_true(p[2].y <= -0.1 * h + 0.01, "never under the feet")
			assert_almost_eq(p[1].y, (p[0].y + p[2].y) * 0.5, 0.01, "the kink between")
			assert_true(absf(p[1].x - (p[0].x + p[2].x) * 0.5) <= 0.06 * fx.ppm + 0.01)
