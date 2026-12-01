extends GutTest

var _arena: CombatArena
var _link: ReactLink
var _rigs: CharacterRigs
var _cards: ArenaWaveCards
var _cop: Fighter
var _blood: CombatBlood
var _mode: ViewMode


func before_each() -> void:
	LaunchArgs.parse(["--human-flinch=on"])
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
	_cards = ArenaWaveCards.attach(_rigs, _arena.hostiles)
	@warning_ignore("return_value_discarded")
	_rigs.feed.put(0, _cop.id, BodyPlan.Kind.COP, _cop.pos * SimConst.PX_PER_M, Vector2.ZERO)
	_rigs.feed.looks[0] = ArenaSquadLooks.RIOT_LOOK
	_rigs.feed.face[0] = _cop.facing.angle()
	_cards._process(0.0)
	_blood = autofree(CombatBlood.new())
	GunFxWound.use(_blood)
	_link = ReactLink.make(_arena)
	_link.apply(_rigs)
	ShieldSparks.wire(_link, _arena, func() -> CombatBlood: return _blood)
	watch_signals(_link)


func after_each() -> void:
	LaunchArgs.parse()
	ViewMode._shared = _mode


func _shoot(dir: Vector2) -> void:
	_arena.rivet.pos = _cop.pos - dir * 1.5
	var s: Shot = Shot.fire(_arena.rivet, dir, _arena.tuning.weapon(&"assault-rifle"))
	_arena.shots.append(s)
	while not _arena.shots.is_empty():
		_arena.tick += 1
		ArenaProjectiles.step_shots(_arena)
	_link.apply(_rigs)


func test_front_round_reports_once_and_sparks_on_the_visible_card() -> void:
	assert_null(_rigs.rig_for(_cop.id))
	assert_true(_cards.card_for(_cop.id).is_visible_in_tree())
	_shoot(Vector2.DOWN)
	_link.apply(_rigs)
	assert_lt(_cop.hp, _cop.max_hp, "the real round landed")
	assert_signal_emitted_with_parameters(_link, "blocked", [_cop.id, Vector2.DOWN])
	assert_signal_emit_count(_link, "blocked", 1)
	assert_eq(_link.blocks, 1)
	assert_gt(_blood.oil.drops, 0)
	assert_eq(_blood.blood.drops, 0)
	var ground: Vector2 = ShieldSparks.face_of(_arena, _cop.id, Vector2.DOWN)
	var impact: Vector2 = _blood.oil.ring._pos[0]
	assert_lt(impact.y, ground.y, "the sparks start above the boots on the upright shield")
	assert_eq(impact.x, ground.x)
	assert_false(GunFxWound.admit(_cop.id, _arena.tick, GunFxWound.GAP_TICKS))


func test_visible_card_braces_and_returns_to_its_armed_walk() -> void:
	_shoot(Vector2.DOWN)
	_arena.tick += 17
	_cards._process(0.0)
	var card: Sprite2D = _cards.card_for(_cop.id)
	assert_eq(card.texture.resource_path, StreetWalkerCards.DIR + "p70/cop_riot_block_hit.png")
	assert_eq(card.vframes, 1)
	ViewMode.select("tilt")
	_cards._process(0.0)
	assert_eq(card.texture.resource_path, StreetWalkerCards.DIR + "p55/cop_riot_block_hit.png")
	_arena.tick += 1
	_cards._process(0.0)
	assert_true(card.texture.resource_path.ends_with("_walk.png"))
	assert_gt(card.vframes, 1)


func test_rear_and_side_rounds_keep_the_body_flick() -> void:
	_shoot(Vector2.UP)
	_shoot(Vector2.RIGHT)
	assert_lt(_cop.hp, _cop.max_hp)
	assert_signal_not_emitted(_link, "blocked")
	assert_eq(_blood.oil.drops, 0)
	assert_gt(_blood.blood.drops, 0)


func _promote() -> void:
	var events: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	_rigs.setup(World.build_context(events, data, 9))
	_rigs.step_ticks(1)
	_cards._process(0.0)


func test_promotion_returns_the_shield_test_to_the_full_rig() -> void:
	_promote()
	assert_false(_cards.card_for(_cop.id).is_visible_in_tree())
	assert_true(_link.shield_test(_cop, Vector2.DOWN))
	assert_false(_link.shield_test(_cop, Vector2.UP))
	assert_false(_link.shield_test(null, Vector2.DOWN))
	_shoot(Vector2.DOWN)
	assert_signal_emit_count(_link, "blocked", 1)
	assert_eq(_link.wounds, 1, "the full rig played the wound")
	assert_gt(_blood.oil.drops, 0)
	assert_eq(_blood.blood.drops, 0)
	assert_false(GunFxWound.admit(_cop.id, _arena.tick, GunFxWound.GAP_TICKS))
	_cop.hp = 0.0
	assert_false(_link.shield_test(_cop, Vector2.DOWN))


func test_full_rig_side_and_rear_each_throw_only_blood() -> void:
	_promote()
	for dir: Vector2 in [Vector2.RIGHT, Vector2.UP]:
		var before: int = _blood.blood.drops
		_arena.tick += GunFxWound.GAP_TICKS
		_shoot(dir)
		assert_gt(_blood.blood.drops, before)
		assert_eq(_blood.oil.drops, 0)
	assert_signal_not_emitted(_link, "blocked")


func test_shield_carries_the_drawn_boots_along_the_shot_then_releases() -> void:
	_promote()
	var rig: CutRig = _rigs.rig_for(_cop.id)
	var dir: Vector2 = Vector2(0.4, 1.0).normalized()
	_shoot(dir)
	var r: HumanReact = rig.react
	assert_eq(r.kind, &"shield")
	assert_eq(r.carry, 1.0)
	_rigs.feed.vel[0] = dir * 48.0
	var peak: float = 0.0
	for tick: int in 24:
		_rigs.step_ticks(1)
		peak = maxf(peak, r.last_carry.dot(dir))
		assert_almost_eq(r.last_carry.cross(dir), 0.0, 0.001)
		if tick == 5:
			var card: Sprite2D = rig.head_card
			assert_eq(StreetWalkerHit.grid_of(rig, "cop/head_helmet"), "p70/cop_riot_block_hit.png")
			if card.has_meta(StreetCopWalk.CONTACT):
				var soles: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
				soles.pin()
			assert_true(card.global_position.is_equal_approx(rig.global_position))
			assert_gt(card.global_rotation, 0.0, "the raised slab tilts with the blow")
	assert_gte(peak, 6.0, "drawn pixels at 32 px/m")
	assert_almost_eq(r.last_carry.length(), 0.0, 0.001)


func test_only_a_visible_riot_card_blocks_a_surviving_round() -> void:
	_cards.hide()
	_shoot(Vector2.DOWN)
	_cards.show()
	_cop.archetype = &"patrol_cop"
	_shoot(Vector2.DOWN)
	_cop.archetype = &"riot_cop"
	_arena.struck.emit(_cop, Vector2.DOWN, false, &"flamethrower")
	_cop.hp = 0.01
	_shoot(Vector2.DOWN)
	assert_false(_cop.alive())
	assert_signal_not_emitted(_link, "blocked")
	assert_eq(_link.blocks, 0)


func test_a_blocked_swing_on_a_visible_card_throws_the_slab_sparks() -> void:
	assert_null(_rigs.rig_for(_cop.id))
	_arena.rivet.pos = _cop.pos + Vector2.UP * 1.0
	MeleeContact.blocks(_arena).landed.emit(_cop, &"katana")
	_link.apply(_rigs)
	assert_signal_emit_count(_link, "blocked", 1)
	assert_signal_emitted_with_parameters(_link, "blocked", [_cop.id, Vector2.DOWN])
	assert_eq(_link.blocks, 1)
	assert_gt(_blood.oil.drops, 0, "metal sparks, not blood")


func test_a_swing_blocked_from_behind_or_on_another_cop_is_no_block() -> void:
	_arena.rivet.pos = _cop.pos + Vector2.DOWN * 1.0
	MeleeContact.blocks(_arena).landed.emit(_cop, &"katana")
	_cop.archetype = &"patrol_cop"
	_arena.rivet.pos = _cop.pos + Vector2.UP * 1.0
	MeleeContact.blocks(_arena).landed.emit(_cop, &"katana")
	_link.apply(_rigs)
	assert_signal_not_emitted(_link, "blocked")
