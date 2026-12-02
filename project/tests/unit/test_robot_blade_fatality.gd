extends GutTest
## n35 deaths D2: katana, plasma sword and chainsaw have robot fatalities (signature_kills.json
## robot variants on thug, gunner, sentry, shield robot): a blade kill on those robots is the cut,
## timed and angled by its row, whatever the blade's damage type; the war machine's (n36 routes
## R2) only with --war-fatality on (the default).

const ROBOTS: Array[StringName] = [
	&"robot_thug", &"robot_gunner", &"sentry_turret", &"shield_robot"
]

var _arena: CombatArena
var _deaths: RobotDeaths
var _rig: CutRig
var _h: Fighter


func before_each() -> void:
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat"))
	_deaths = add_child_autofree(RobotDeaths.new())
	_deaths.bind(_arena)
	_rig = add_child_autofree(CutRig.new())
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	card.texture = ImageTexture.create_from_image(Image.create(40, 80, false, Image.FORMAT_RGBA8))
	card.centered = false
	card.offset = Vector2(-20.0, -80.0)
	_rig.set_meta(&"robot_thug_card", card)
	_h = Fighter.make(Fighter.Kind.GUARD, 31, Vector2(1.0, 1.0), 8.0)
	_h.machine = true
	_h.hp = 0.0
	_arena.hostiles.append(_h)


func _kill(archetype: StringName, weapon: StringName) -> RobotDeathFx:
	_h.archetype = archetype
	_arena.kill_landed.emit(_h, weapon, Vector2.RIGHT, _h.pos, &"shot")
	var type: StringName = _deaths.type_of(_h.id)
	return _deaths.play(_h, _rig, RobotDeathType.kind_of(type, true), Vector2.RIGHT)


func test_every_blade_has_a_bloodless_variant_per_robot() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	for blade: StringName in RobotDeathType.blades():
		for kind: StringName in ROBOTS:
			var row: SignatureKill = RobotDeathType.blade_row(table, blade, kind)
			assert_not_null(row, "%s on %s" % [blade, kind])
			if row != null:
				assert_eq(row.victim, kind)
				assert_eq(row.style, &"split")
				assert_eq(row.spray, 0, "no blood on a machine")
				assert_gt(row.cut_up_m, 0.3)


func test_the_katana_cuts_a_thug_on_its_row() -> void:
	var fx: RobotDeathCut = _kill(&"robot_thug", &"katana") as RobotDeathCut
	assert_not_null(fx)
	assert_eq(fx.row.id, &"katana_split_robot_thug")
	assert_eq(fx.hold, 6, "the katana's hit-stop")
	assert_almost_eq(fx.cut_at.y, -1.0 * SimConst.PX_PER_M, 0.01, "cut_up_m 1.0")
	assert_almost_eq(fx.slide_m, 0.45, 0.001, "the row's part_m")


func test_the_chainsaw_grinds_a_turret_although_its_type_is_rend() -> void:
	var fx: RobotDeathFx = _kill(&"sentry_turret", &"chainsaw")
	assert_true(fx is RobotDeathCut, "the fatality is the cut")
	assert_eq(fx.kind, &"robot_cut")
	assert_eq((fx as RobotDeathCut).hold, 2 + 26, "hit-stop + the robot grind")


func test_the_plasma_sword_cuts_and_the_plasma_rifle_melts() -> void:
	assert_true(_kill(&"shield_robot", &"plasma_sword") is RobotDeathCut)
	var gone: Dictionary[int, bool] = {_h.id: true}
	_deaths.sweep(gone)
	var card: Sprite2D = _rig.get_meta(&"robot_thug_card")
	card.show()  # the card view shows a standing body again
	assert_true(_kill(&"shield_robot", &"plasma_rifle") is RobotDeathHole)


func test_the_war_machine_takes_the_type_death_with_its_fatality_off() -> void:
	LaunchArgs.parse(["--war-fatality=off"])
	var fx: RobotDeathFx = _kill(&"war_machine", &"chainsaw")
	LaunchArgs.parse([])
	assert_true(fx is RobotDeathBurst, "rend: torn open (D3)")
	assert_null(fx.row)


func test_the_war_machine_fatality_is_on_by_default() -> void:
	LaunchArgs.parse([])
	assert_true(RobotDeathType.war_fatality(), "n36 routes R2 DECISION: default on")
	var fx: RobotDeathFx = _kill(&"war_machine", &"katana")
	assert_true(fx is RobotDeathCut)
	assert_eq(fx.row.id, &"katana_split_war_machine")
