extends GutTest
## n34 react 03v-b: a riot shield's drawn recoil is weighed by the weapon that struck it.

var _arena: CombatArena
var _link: ReactLink
var _rigs: CharacterRigs
var _cop: Fighter
var _mode: ViewMode
var _launch: PackedStringArray = PackedStringArray()


func before_each() -> void:
	_mode = ViewMode.shared()
	ViewMode.select("tilt70")
	var events: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(9)
	_arena = CombatArena.new(CombatTuning.shipped(), events, rng.stream(&"combat"))
	_cop = Fighter.make(Fighter.Kind.GUARD, 9, Vector2(6.0, 0.0), 8.0)
	_cop.archetype = &"riot_cop"
	_cop.facing = Vector2.UP
	_arena.hostiles.append(_cop)
	_rigs = add_child_autofree(CharacterRigs.new())
	@warning_ignore("return_value_discarded")
	_rigs.feed.put(0, _arena.rivet.id, BodyPlan.Kind.RIVET, Vector2.ZERO, Vector2.ZERO)
	@warning_ignore("return_value_discarded")
	_rigs.feed.put(1, _cop.id, BodyPlan.Kind.COP, _cop.pos * SimConst.PX_PER_M, Vector2.ZERO)
	_rigs.feed.looks[1] = ArenaSquadLooks.RIOT_LOOK
	_rigs.feed.face[1] = _cop.facing.angle()
	var events2: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_rigs.setup(World.build_context(events2, data, 9))
	_rigs.step_ticks(1)
	_link = ReactLink.make(_arena)
	_link.apply(_rigs)
	LaunchArgs.parse([])


func after_each() -> void:
	ViewMode._shared = _mode
	LaunchArgs.parse(_launch)


## The drawn slide (m) the shield family starts with when `weapon` hits the cop from the front.
func _slide(weapon: StringName) -> float:
	var rig: CutRig = _rigs.rig_for(_cop.id)
	HumanReact.on(rig).clear()
	_arena.struck.emit(_cop, Vector2.DOWN, false, weapon)
	_link.apply(_rigs)
	var r: HumanReact = rig.react
	assert_eq(r.kind, &"shield", "%s is a block" % weapon)
	return ShieldBlock.slide_m(r)


func test_the_block_slide_grows_with_the_weapon_weight() -> void:
	var pistol: float = _slide(&"pistol")
	var shotgun: float = _slide(&"shotgun")
	var rocket: float = _slide(&"rocket_launcher")
	assert_almost_eq(pistol, 0.3, 0.001, "a pistol keeps the old 0.3 m")
	assert_gt(shotgun, pistol * 1.5)
	assert_gt(rocket, shotgun)
	assert_gte(rocket / pistol, 2.0, "heavy : light")
	var distinct: Dictionary = {}
	for m: float in [pistol, shotgun, rocket]:
		distinct[snappedf(m, 0.01)] = true
	assert_eq(distinct.size(), 3)


func test_light_guns_slide_less_than_the_pistol_and_the_heavy_ones_more() -> void:
	assert_lt(_slide(&"gatling"), _slide(&"pistol"))
	assert_gt(_slide(&"gloria"), _slide(&"pistol"))
	assert_gt(_slide(&"hand_cannon"), _slide(&"shotgun"))


## A blocked swing reaches the view without its weapon: the held blade names it.
func _block_with(held: StringName) -> float:
	var rivet_rig: CutRig = _rigs.rig_for(_arena.rivet.id)
	assert_not_null(rivet_rig, "Rivet is on a rig")
	rivet_rig.gun_out = true
	rivet_rig.set_meta(RivetFrames.WEAPON, held)
	var rig: CutRig = _rigs.rig_for(_cop.id)
	HumanReact.on(rig).clear()
	_arena.rivet.pos = _cop.pos - Vector2.DOWN * 1.0
	_arena.wounded.emit(_cop, MeleeLethal.BLOCK)
	_link.apply(_rigs)
	assert_eq(rig.react.kind, &"shield")
	return ShieldBlock.slide_m(rig.react)


func test_a_blocked_swing_is_weighed_by_the_blade_in_hand() -> void:
	var claw: float = _block_with(&"")
	var katana: float = _block_with(&"katana")
	assert_gt(katana, claw)
	assert_almost_eq(claw, 0.3 * 1.2, 0.001)
	assert_almost_eq(katana, 0.3 * 1.8, 0.001)


func test_an_unlisted_weapon_takes_the_default_weight() -> void:
	assert_almost_eq(_slide(&"no-such-gun"), _slide(&"pistol"), 0.001)


func test_the_family_stays_about_as_long_whatever_the_weight() -> void:
	var rig: CutRig = _rigs.rig_for(_cop.id)
	@warning_ignore("return_value_discarded")
	_slide(&"pistol")
	var light: float = rig.react.length
	@warning_ignore("return_value_discarded")
	_slide(&"rocket_launcher")
	var heavy: float = rig.react.length
	assert_gt(heavy, light)
	assert_lt(heavy / light, 1.2)


func test_block_weight_off_is_the_fixed_slide_for_every_weapon() -> void:
	LaunchArgs.parse(["--block-weight=off"])
	var pistol: float = _slide(&"pistol")
	assert_almost_eq(_slide(&"shotgun"), pistol, 0.001)
	assert_almost_eq(_slide(&"rocket_launcher"), pistol, 0.001)


func test_the_table_loads_clean_and_names_every_gauntlet_weapon() -> void:
	var table: ReactTable = ReactTable.shipped()
	assert_true(table.ok(), str(table._errors))
	for w: StringName in [&"pistol", &"shotgun", &"hand_cannon", &"rocket_launcher", &"katana"]:
		assert_gt(table.block_k(w), 0.0)
	assert_eq(table.block_k(&"nothing"), 1.0)


func test_the_length_grows_by_five_percent_of_the_extra_weight() -> void:
	var rig: CutRig = _rigs.rig_for(_cop.id)
	@warning_ignore("return_value_discarded")
	_slide(&"pistol")
	var base: float = rig.react.length
	@warning_ignore("return_value_discarded")
	_slide(&"rocket_launcher")
	assert_almost_eq(rig.react.length / base, 1.0 + 0.05 * (3.2 - 1.0), 0.0001)
	@warning_ignore("return_value_discarded")
	_slide(&"gatling")
	assert_almost_eq(rig.react.length / base, 1.0 + 0.05 * (0.7 - 1.0), 0.0001)


func test_weapon_for_needs_a_block_and_a_rig_to_rename_the_weapon() -> void:
	var rivet_rig: CutRig = _rigs.rig_for(_arena.rivet.id)
	rivet_rig.gun_out = true
	rivet_rig.set_meta(RivetFrames.WEAPON, &"katana")
	assert_eq(ShieldBlock.weapon_for(MeleeLethal.BLOCK, _rigs, _arena), &"katana")
	assert_eq(
		ShieldBlock.weapon_for(&"pistol", _rigs, _arena), &"pistol", "only a block is renamed"
	)
	assert_eq(ShieldBlock.weapon_for(MeleeLethal.BLOCK, null, _arena), MeleeLethal.BLOCK)
