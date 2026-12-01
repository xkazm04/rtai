extends GutTest
## n35 deaths D1-D3: RobotDeaths stands a type death in place of the robot's card (copied as last
## drawn, live card and rig hidden) and each type moves the copy its own way on the arena tick.

const MACHINE_CARDS: Dictionary[StringName, StringName] = {
	&"robot_thug": &"robot_thug_card",
	&"robot_gunner": &"robot_gunner_card",
	&"sentry_turret": &"sentry_turret_card",
	&"shield_robot": &"door_carrier_card",
	&"war_machine": &"pile_driver_card",
}
var _arena: CombatArena
var _deaths: RobotDeaths
var _rig: CutRig
var _card: Sprite2D
var _h: Fighter


func before_each() -> void:
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat"))
	_deaths = add_child_autofree(RobotDeaths.new())
	_deaths.bind(_arena)
	_rig = add_child_autofree(CutRig.new())
	_card = Sprite2D.new()
	_card.texture = ImageTexture.create_from_image(Image.create(40, 80, false, Image.FORMAT_RGBA8))
	_card.centered = false
	_card.offset = Vector2(-20.0, -80.0)
	_card.position = Vector2(64.0, 96.0)
	add_child_autofree(_card)
	_rig.set_meta(&"robot_thug_card", _card)
	_h = Fighter.make(Fighter.Kind.GUARD, 21, Vector2(2.0, 3.0), 8.0)
	_h.machine = true
	_h.archetype = &"robot_thug"
	_h.hp = 0.0
	_arena.hostiles.append(_h)


func _play(kind: StringName, weapon: StringName = &"pistol") -> RobotDeathFx:
	_arena.kill_landed.emit(_h, weapon, Vector2.RIGHT, _h.pos, &"shot")
	return _deaths.play(_h, _rig, kind, Vector2.RIGHT)


func _at(fx: RobotDeathFx, tick: int) -> void:
	_arena.tick = fx.born + tick
	fx.step()


func test_the_standard_death_draws_nothing() -> void:
	assert_null(_deaths.play(_h, _rig, RobotDeathType.STANDARD, Vector2.RIGHT))
	assert_false(_deaths.taken.has(_h.id))
	assert_true(_card.visible)


func test_a_type_death_takes_the_card_and_measures_it() -> void:
	var fx: RobotDeathFx = _play(&"robot_riddled")
	assert_true(fx is RobotDeathFall)
	assert_false(_card.visible, "the live card hides")
	assert_false(_rig.visible, "the rig hides")
	assert_true(_deaths.taken.has(_h.id))
	assert_almost_eq(fx.height_px, 80.0, 0.01, "the copy's drawn height")
	assert_almost_eq(fx.width_px, 40.0, 0.01)
	assert_eq(fx.position, Vector2(64.0, 96.0), "on the ground point")
	assert_eq(fx.weapon, &"pistol", "the killing weapon heard from kill_landed")
	assert_null(_deaths.play(_h, _rig, &"robot_cut", Vector2.RIGHT), "one death per body")


func test_the_classes_by_kind() -> void:
	assert_true(autofree(RobotDeaths.make(&"robot_cut")) is RobotDeathCut)
	assert_true(autofree(RobotDeaths.make(&"robot_melted")) is RobotDeathHole)
	assert_true(autofree(RobotDeaths.make(&"robot_torn")) is RobotDeathBurst)
	assert_true(autofree(RobotDeaths.make(&"robot_blown")) is RobotDeathBurst)
	assert_true(autofree(RobotDeaths.make(&"robot_burnt")) is RobotDeathFall)
	assert_true(autofree(RobotDeaths.make(&"robot_crumpled")) is RobotDeathFall)


func test_riddled_stands_through_the_rounds_then_lies_away_from_rivet() -> void:
	var fx: RobotDeathFx = _play(&"robot_riddled")
	_at(fx, RobotDeathFall.TOPPLE.x - 1)
	assert_lt(absf(fx.pivot.rotation), 0.2, "still up while the rounds land")
	_at(fx, RobotDeathFall.TOPPLE.y + 30)
	assert_almost_eq(fx.pivot.rotation, RobotDeathFall.LIE_RAD, 0.01, "down, toward the blow")


func test_crumpled_squashes_on_the_blow() -> void:
	var fx: RobotDeathFx = _play(&"robot_crumpled", &"bat")
	_at(fx, 1)
	assert_gt(fx.pivot.scale.x, 1.1, "spread by the blow")
	_at(fx, RobotDeathFall.BUCKLE.y)
	assert_lt(fx.pivot.scale.y, 0.75, "buckled")


func _equip_machine(kind: StringName) -> void:
	_rig.remove_meta(&"robot_thug_card")
	_h.archetype = kind
	_rig.set_meta(MACHINE_CARDS[kind], _card)
	_card.texture = load(CastCards.shipped().lookup(kind, "p70").walk) as Texture2D
	_card.hframes = 5
	_card.frame = 2


func test_burnt_blackens_then_slumps(
	kind: StringName = use_parameters(MACHINE_CARDS.keys())
) -> void:
	_equip_machine(kind)
	var fx: RobotDeathFx = _play(&"robot_burnt", &"flamethrower")
	var standing: Sprite2D = fx.body.get_child(0) as Sprite2D
	assert_eq(standing.texture, _card.texture)
	assert_eq(standing.frame, 2)
	_at(fx, RobotDeathFall.BURN.y)
	assert_lt(fx.body.modulate.r, 0.3, "charred")
	assert_almost_eq(fx.pivot.scale.y, 1.0, 0.01, "still standing")
	_at(fx, RobotDeathFall.SLUMP.y)
	assert_almost_eq(fx.pivot.scale.y, 0.5, 0.01, "collapsed")


func test_cut_parts_the_halves_after_the_hold() -> void:
	var fx: RobotDeathCut = _play(&"robot_cut", &"claw") as RobotDeathCut
	assert_eq(fx.hold, 3, "no blade row: a short hold")
	_at(fx, 2)
	assert_eq(fx.upper.position, Vector2.ZERO, "together during the hold")
	_at(fx, 40)
	assert_gt(fx.upper.position.distance_to(fx.lower.position), 4.0, "the halves parted")
	assert_almost_eq(absf(fx.upper.rotation), deg_to_rad(RobotDeathCut.TOPPLE_DEG), 0.01)


func test_blown_throws_six_regions_of_each_machine_card(
	kind: StringName = use_parameters(MACHINE_CARDS.keys())
) -> void:
	_equip_machine(kind)
	var blown: RobotDeathBurst = _play(&"robot_blown", &"rocket_launcher") as RobotDeathBurst
	assert_eq(blown.bits.size(), 6)
	for holder: Node2D in blown.bits:
		var piece: Sprite2D = holder.get_child(0) as Sprite2D
		assert_eq(piece.texture, _card.texture)
		assert_true(piece.region_enabled)
	var blow: int = RobotDeathBurst.WAR_BLOW if kind == &"war_machine" else 0
	assert_eq(Array(blown.launch).count(blow), 6, "all leave at the blow")
	var start: Vector2 = blown.bits[1].position
	_at(blown, blow + 30)
	assert_gt(blown.bits[1].position.distance_to(start), 0.5 * SimConst.PX_PER_M, "flung")


func test_torn_tears_head_and_arms_one_by_one() -> void:
	var torn: RobotDeathBurst = _play(&"robot_torn", &"ripper") as RobotDeathBurst
	var t: PackedInt32Array = torn.launch
	assert_eq(t[0], 4, "the head first")
	assert_eq(t[3], 4 + RobotDeathBurst.TEAR_GAP)
	assert_eq(t[2], 4 + 2 * RobotDeathBurst.TEAR_GAP)
	assert_eq(t[1], -1, "the trunk stays")


func test_the_war_machine_blows_late_and_bigger() -> void:
	_h.archetype = &"war_machine"
	var fx: RobotDeathBurst = _play(&"robot_blown", &"rocket_launcher") as RobotDeathBurst
	assert_true(fx.war)
	assert_eq(fx.launch[0], RobotDeathBurst.WAR_BLOW, "the pops come first")


func test_sweep_frees_a_decayed_or_revived_body() -> void:
	var fx: RobotDeathFx = _play(&"robot_melted", &"plasma_rifle")
	var gone: Dictionary[int, bool] = {}
	_deaths.sweep(gone)
	assert_true(_deaths.taken.has(_h.id), "kept while it lies there")
	gone[_h.id] = true
	_deaths.sweep(gone)
	assert_false(_deaths.taken.has(_h.id))
	assert_true(fx.is_queued_for_deletion())


func test_a_revived_or_departed_body_is_swept_and_forgotten() -> void:
	var fx: RobotDeathFx = _play(&"robot_riddled")
	var none: Dictionary[int, bool] = {}
	_h.hp = 8.0  # stood up again
	_deaths.sweep(none)
	assert_true(fx.is_queued_for_deletion())
	assert_null(_deaths.fx_of(_h.id), "forgotten")
	_h.hp = 0.0
	_card.show()
	var again: RobotDeathFx = _play(&"robot_blown")
	_arena.hostiles.clear()  # pruned by the corpse decay
	_deaths.sweep(none)
	assert_true(again.is_queued_for_deletion())


func test_binding_keeps_its_arena() -> void:
	_deaths.bind(null)
	assert_eq(_deaths.arena, _arena, "null never unbinds")
	_deaths.bind(_arena)
	assert_eq(_arena.kill_landed.get_connections().size(), 1, "one listener")


func test_a_reused_id_has_no_previous_weapon_burn_or_body_age() -> void:
	_deaths.clock = RobotDeathDecay.new()
	_deaths.clock.local = true
	_deaths.clock.decay = CorpseDecay.shipped()
	_arena.kill_landed.emit(_h, &"flamethrower", Vector2.RIGHT, _h.pos, &"burned")
	assert_eq(_deaths.type_of(_h.id), DamageTypes.FIRE)
	assert_true(_deaths.clock.decay.bodies.has(_h.id))
	_deaths.forget(_h.id)
	assert_eq(_deaths.weapon_of(_h.id), &"")
	assert_eq(_deaths.type_of(_h.id), DamageTypes.NONE)
	assert_false(_deaths.clock.decay.bodies.has(_h.id))


func test_only_a_live_sprite_is_a_card_and_hidden_extras_stay_behind() -> void:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.set_meta(&"robot_thug_card", autofree(Node2D.new()))
	assert_null(RobotDeaths.card_of(rig), "not a sprite")
	var shown: Sprite2D = Sprite2D.new()
	shown.texture = _card.texture
	_card.add_child(shown)
	var hidden: Sprite2D = Sprite2D.new()
	hidden.texture = _card.texture
	hidden.hide()
	_card.add_child(hidden)
	_card.add_child(Sprite2D.new())  # visible, nothing drawn
	var copy: Node2D = autofree(RobotDeaths.copy_card(_card, _card.position))
	assert_eq(copy.get_child(0).get_child_count(), 1, "only the visible extra")
	assert_eq((copy.get_child(0) as Node2D).position, Vector2.ZERO, "on its ground point")
