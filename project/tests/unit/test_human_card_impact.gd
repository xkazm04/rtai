extends GutTest

var _arena: CombatArena
var _cop: Fighter
var _ink: HumanCardImpact
var _host: RigHost


func before_each() -> void:
	var events: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), events, RngRegistry.new(5).stream(&"combat"))
	_cop = Fighter.make(Fighter.Kind.GUARD, 2, Vector2.RIGHT, 8.0)
	_cop.archetype = &"patrol_cop"
	_ink = HumanCardImpact.new()
	_host = autofree(RigHost.new())
	_host.add_child(_host.rigs)
	_ink.bind(_arena, _host)
	_host.react = ReactLink.make(_arena)


func test_round_and_saw_capture_the_actual_contact_and_expire_on_tick_nine() -> void:
	_arena.tick = 100
	_arena.hit_dir = Vector2.DOWN
	_arena.wounded.emit(_cop, &"pistol")
	assert_eq(_ink._marks[_cop].direction, Vector2.DOWN)
	assert_false(_ink._marks[_cop].plate)
	assert_false(_ink._marks[_cop].saw)
	_arena.tick = 104
	_arena.wounded.emit(_cop, &"chainsaw")
	assert_eq(_ink._marks.size(), 1)
	assert_eq(_ink._marks[_cop].tick, 104)
	assert_eq(_ink._marks[_cop].direction, Vector2.RIGHT)
	assert_true(_ink._marks[_cop].saw)
	var view: Node2D = autofree(Node2D.new())
	_arena.tick = 112
	_ink.draw(view)
	assert_true(_ink._marks.has(_cop))
	_arena.tick += 1
	_ink.draw(view)
	assert_false(_ink._marks.has(_cop))


func test_block_uses_plate_ink_and_death_clears_the_contact_immediately() -> void:
	_cop.archetype = &"riot_cop"
	_arena.wounded.emit(_cop, MeleeLethal.BLOCK)
	assert_true(_ink._marks[_cop].plate)
	_cop.hp = 0.0
	var view: Node2D = autofree(Node2D.new())
	_ink.draw(view)
	assert_true(_ink._marks.is_empty())


func test_comparison_keeps_fire_machines_and_prologue_cards_out_of_entry_marks() -> void:
	LaunchArgs.parse(["--hit-answer=off"])
	_arena.wounded.emit(_cop, &"flamethrower")
	_cop.machine = true
	_arena.wounded.emit(_cop, &"pistol")
	_cop.machine = false
	_cop.archetype = &"sergeant_mulroney"
	_arena.wounded.emit(_cop, &"pistol")
	assert_true(_ink._marks.is_empty())
	LaunchArgs.parse()


func test_only_the_enabled_shooters_take_a_hold_and_recovery() -> void:
	LaunchArgs.parse([])
	assert_true(HumanCardFlinch.admits(&"contractor", &"assault-rifle"))
	assert_false(HumanCardFlinch.admits(&"rocket_trooper", &"burn"))
	assert_false(HumanCardFlinch.admits(&"patrol_cop", &"gatling"))
	var f: HumanCardFlinch = HumanCardFlinch.new()
	f.start(&"contractor", 15, Vector2.UP, false)
	assert_eq(f.direction, Vector2.UP)
	assert_eq(f.frame(14, "recover"), "")
	assert_eq(
		f.frame(29, StreetWalkerCards.DIR + "p70/contractor_cast_hit.png"),
		StreetWalkerCards.DIR + "p70/contractor_flinch_hit.png"
	)
	assert_eq(f.frame(30, "recover"), "recover")
	assert_eq(f.frame(35, "recover"), "recover")
	assert_eq(f.frame(36, "recover"), "")
	LaunchArgs.parse(["--human-flinch=off"])
	assert_false(HumanCardFlinch.admits(&"contractor", &"assault-rifle"))
	LaunchArgs.parse()


func test_hand_view_connects_before_the_cast_installs_the_react_link() -> void:
	LaunchArgs.parse(["--human-flinch=on", "--blood=ink"])
	var layer: PlasmaScorchView = PlasmaScorchView.new()
	layer.arena = _arena
	layer.host = autofree(RigHost.new())
	layer.host.add_child(layer.host.rigs)
	add_child_autofree(layer)
	layer.host.react = _host.react
	_arena.wounded.emit(_cop, &"pistol")
	assert_true(layer._impact._marks.has(_cop))
	assert_false(layer._impact._bleeds)
	LaunchArgs.parse()


func test_only_an_ordinary_cop_card_can_use_the_heavy_street_sheet() -> void:
	var rig: CutRig = autofree(CutRig.new())
	LaunchArgs.parse(["--human-flinch=on"])
	assert_false(HumanCardFlinch.cop_sheet(rig))
	rig.plan = BodyPlan.new()
	rig.plan.art_dir = "ped"
	assert_false(HumanCardFlinch.cop_sheet(rig))
	rig.plan.art_dir = "cop"
	assert_true(HumanCardFlinch.cop_sheet(rig))
	rig.head_card = autofree(Sprite2D.new())
	var pose: CastCardPose = CastCardPose.new()
	pose.actor_id = rig.actor_id
	assert_true(pose.bind(rig))
	assert_false(HumanCardFlinch.cop_sheet(rig))
	LaunchArgs.parse()


func test_comparison_flash_tracks_only_the_struck_surviving_human_for_two_ticks() -> void:
	LaunchArgs.parse(["--hit-answer=off"])
	var blast: HumanCardImpact.BlastView = autofree(HumanCardImpact.BlastView.new())
	blast.impacts = _ink
	_arena.tick = 20
	_arena.wounded.emit(_cop, &"rocket_launcher")
	assert_eq(_ink._blasts[_cop], 20)
	assert_true(_ink._marks.is_empty())
	_arena.tick = 21
	blast._draw()
	assert_true(_ink._blasts.has(_cop))
	_arena.tick = 22
	blast._draw()
	assert_true(_ink._blasts.is_empty())
	_cop.machine = true
	_arena.wounded.emit(_cop, &"rocket_launcher")
	assert_true(_ink._blasts.is_empty())
	_cop.machine = false
	_arena.wounded.emit(_cop, &"rocket_launcher")
	_cop.hp = 0.0
	blast._draw()
	assert_true(_ink._blasts.is_empty())
	LaunchArgs.parse()


func test_trooper_cannon_mark_finds_painted_coat_on_both_facings_and_releases_when_down() -> void:
	var card: Sprite2D = autofree(Sprite2D.new())
	card.texture = load("res://features/characters/art/view/p70/rocket_trooper_fall.png")
	card.centered = false
	card.hframes = 5
	card.vframes = 3
	card.frame_coords = Vector2i(2, 0)
	for mirrored: bool in [true, false]:
		card.flip_h = mirrored
		var point: Vector2 = HumanCardImpact.entry_of(card)
		assert_true(card.is_pixel_opaque(point))
		assert_lt(point.y, card.get_rect().get_center().y)
	card.frame_coords = Vector2i(2, 2)
	assert_false(HumanCardImpact.entry_of(card).is_finite())


func test_extended_view_marks_both_prologue_humans_and_reprints_a_robot_through_blast() -> void:
	LaunchArgs.parse(["--hit-answer=on"])
	for kind: StringName in [&"sergeant_mulroney", &"appliance_warden"]:
		_cop.archetype = kind
		_arena.wounded.emit(_cop, &"pistol")
		assert_true(_ink._marks.has(_cop))
		_ink._marks.clear()
	_cop.machine = true
	_arena.wounded.emit(_cop, &"pistol")
	assert_true(_ink._marks.is_empty())
	_arena.wounded.emit(_cop, &"rocket_launcher")
	assert_eq(_ink._blasts[_cop], _arena.tick)
	LaunchArgs.parse()
