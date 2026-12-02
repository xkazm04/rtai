extends GutTest
## n36 routes R2: a blade kill on the war machine is its fatality (signature_kills.json war_machine
## variants on the three blade rows). Katana and plasma sword cut it on the variant's line after the
## variant's longer hold, then its core blows out of the seam; the chainsaw holds it on the bar for
## hit-stop + grind (the burst's `lead`) and then runs the rend finish. `--war-fatality=off` keeps
## the n35 type deaths.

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
	card.texture = ImageTexture.create_from_image(Image.create(40, 80, false, Image.FORMAT_RGBA8))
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


func _kill(weapon: StringName, flag: String) -> RobotDeathFx:
	LaunchArgs.parse(["--war-fatality=" + flag])
	_arena.kill_landed.emit(_h, weapon, Vector2.RIGHT, _h.pos, &"shot")
	var type: StringName = _deaths.type_of(_h.id)
	return _deaths.play(_h, _rig, RobotDeathType.kind_of(type, true), Vector2.RIGHT)


func test_every_blade_has_a_war_machine_row_only_with_the_flag() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	for blade: StringName in RobotDeathType.blades():
		var row: SignatureKill = RobotDeathType.blade_row(table, blade, &"war_machine", true)
		assert_not_null(row, String(blade))
		if row != null:
			assert_eq(row.victim, &"war_machine")
			assert_eq(row.spray, 0, "no blood on a machine")
		assert_null(RobotDeathType.blade_row(table, blade, &"war_machine", false), "off: n35")


func test_the_katana_fatality_cuts_on_the_war_machine_row() -> void:
	var fx: RobotDeathCut = _kill(&"katana", "on") as RobotDeathCut
	assert_not_null(fx)
	assert_eq(fx.row.id, &"katana_split_war_machine")
	assert_true(fx.war)
	assert_eq(fx.hold, 12, "the boss hold: hitstop 12")
	assert_almost_eq(fx.cut_at.y, -1.3 * SimConst.PX_PER_M, 0.01, "cut_up_m 1.3")
	assert_almost_eq(fx.slide_m, 0.6, 0.001, "the row's part_m")
	assert_almost_eq(fx.topple, deg_to_rad(52.0), 0.0001)
	assert_eq(fx.lead, 0, "a cut holds by its own hold, not the lead")


func test_the_plasma_sword_fatality_is_a_cut_not_the_plasma_hole() -> void:
	var fx: RobotDeathFx = _kill(&"plasma_sword", "on")
	assert_true(fx is RobotDeathCut)
	assert_eq(fx.kind, &"robot_cut")
	assert_eq((fx as RobotDeathCut).hold, 12)


func test_the_chainsaw_fatality_grinds_then_runs_the_rend_finish() -> void:
	var fx: RobotDeathFx = _kill(&"chainsaw", "on")
	assert_true(fx is RobotDeathBurst, "the rend finish draws")
	assert_eq(fx.kind, &"robot_torn")
	assert_eq(fx.row.id, &"chainsaw_grind_war_machine")
	assert_eq(fx.lead, 2 + 18, "hit-stop + the war machine grind")
	assert_eq(fx.age(), -20, "held on the bar until the lead runs out")
	_arena.tick += 20
	assert_eq(fx.age(), 0, "then the finish starts")


func test_off_keeps_the_n35_type_deaths() -> void:
	var saw: RobotDeathFx = _kill(&"chainsaw", "off")
	assert_true(saw is RobotDeathBurst)
	assert_null(saw.row)
	assert_eq(saw.lead, 0)
	assert_eq(saw.age(), 0)


func test_off_the_plasma_sword_melts_the_war_machine() -> void:
	assert_true(_kill(&"plasma_sword", "off") is RobotDeathHole)


func test_a_small_robot_keeps_its_d2_cut_either_way() -> void:
	_h.archetype = &"robot_thug"
	var fx: RobotDeathFx = _kill(&"chainsaw", "off")
	assert_true(fx is RobotDeathCut, "the thug's chainsaw fatality is the cut")
	assert_false(fx.war)
	assert_eq(fx.lead, 0)


func test_the_chainsaw_finish_ends_with_the_core_pop() -> void:
	var fx: RobotDeathBurst = _kill(&"chainsaw", "on") as RobotDeathBurst
	assert_true(fx.pop, "n36 routes2 W1: --war-saw-pop is on by default")
	assert_eq(RobotDeathBurst.POP_AT, 40, "after the five plates, as the head tears off")


func test_a_plain_rend_death_never_pops() -> void:
	assert_false((_kill(&"chainsaw", "off") as RobotDeathBurst).pop)
