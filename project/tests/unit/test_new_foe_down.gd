extends GutTest
## n40 foes: the flag, the broken bodies drawn from each kind's down card, and the finisher kill.

var arena: CombatArena
var foe: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--foes-n40=on"])
	_open(NewFoes.POUNCER)


func after_each() -> void:
	LaunchArgs.parse()


func _open(kind: StringName) -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false)
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	foe = arena.squad_ai.spawn_member(arena, Vector2.ZERO, kind)
	arena.rivet.pos = Vector2(6, 0)


func _break() -> void:
	var row: StanceTable.Foe = StanceBreak.row_of(foe)
	assert_not_null(row, "the kind has a stance row")
	assert_true(StanceBreak.take(arena, foe, row.size), "a full stance's hit breaks it")


func test_the_flag_is_off_by_default_on_under_the_umbrella_and_its_own_off_wins() -> void:
	LaunchArgs.parse([])
	assert_false(NewFoesN40.on())
	LaunchArgs.parse(["--n40=on"])
	assert_true(NewFoesN40.on())
	LaunchArgs.parse(["--n40=on", "--foes-n40=off"])
	assert_false(NewFoesN40.on())


func test_every_kind_has_a_down_card_of_five_facings_by_four_poses() -> void:
	for kind: StringName in NewFoes.KINDS:
		var tex: Texture2D = NewFoeDown.texture(kind)
		assert_not_null(tex, "%s has a down card" % kind)
		var cell: Vector2 = NewFoeCard.CELL
		assert_eq(tex.get_size(), Vector2(cell.x * 5.0, cell.y * NewFoeDown.ROWS), "%s" % kind)


func test_broken_only_while_the_stance_is_down_and_the_flag_is_on() -> void:
	assert_false(NewFoesN40.broken(arena, foe))
	_break()
	assert_true(NewFoesN40.broken(arena, foe))
	LaunchArgs.parse([])
	assert_false(NewFoesN40.broken(arena, foe), "flag off: as n39 drew it")


func test_a_broken_kind_is_drawn_from_its_down_card_and_rocks_between_two_sways() -> void:
	var card: NewFoeCard = autofree(NewFoeCard.new())
	card.setup(NewFoes.WINCH)
	_open(NewFoes.WINCH)
	card.update_fighter(foe, arena)
	assert_eq(card.vframes, NewFoeCard.ROWS, "standing: its card")
	_break()
	card.update_fighter(foe, arena)
	assert_eq(card.texture, NewFoeDown.texture(NewFoes.WINCH))
	assert_eq(card.vframes, NewFoeDown.ROWS)
	var rows: Dictionary[int, bool] = {}
	for t: int in NewFoeDown.SWAY_TICKS * 2:
		rows[NewFoeDown.broken_row(foe.id, t)] = true
	assert_eq(rows.keys().size(), 2, "both sways")
	while arena.duel.stance.down_left(foe.id) > NewFoeDown.RISE_TICKS:
		arena.duel.stance.step()
	card.update_fighter(foe, arena)
	assert_eq(card.vframes, NewFoeCard.ROWS, "getting up: its card's recoil drawing")
	assert_eq(card.frame_coords.y, NewFoeCard.ROW_HIT)
	arena.duel.stance.restore(foe.id)
	card.update_fighter(foe, arena)
	assert_eq(card.vframes, NewFoeCard.ROWS, "standing again: its card again")


func test_with_the_flag_off_a_broken_kind_keeps_its_card() -> void:
	LaunchArgs.parse([])
	var card: NewFoeCard = autofree(NewFoeCard.new())
	card.setup(NewFoes.POUNCER)
	_break()
	card.update_fighter(foe, arena)
	assert_eq(card.vframes, NewFoeCard.ROWS)


func test_the_finisher_claims_only_a_kind_killed_on_the_finishers_tick() -> void:
	foe.hurt_tick = 40
	arena.duel.stance.tally.finish_tick = 39
	assert_false(NewFoeFinishFx.claims(arena, foe))
	arena.duel.stance.tally.finish_tick = 40
	assert_true(NewFoeFinishFx.claims(arena, foe))
	LaunchArgs.parse([])
	assert_false(NewFoeFinishFx.claims(arena, foe), "flag off: the type death")


func test_the_finisher_throws_the_dying_drawing_then_lays_the_wreck() -> void:
	var source: Sprite2D = Sprite2D.new()
	source.texture = load(NewFoeCard.ART % NewFoes.SNAPPER)
	source.hframes = 5
	source.vframes = NewFoeCard.ROWS
	source.frame_coords = Vector2i(2, 3)
	var body: Node2D = Node2D.new()
	body.add_child(source)
	var fx: NewFoeFinishFx = autofree(NewFoeFinishFx.new())
	fx.archetype = NewFoes.SNAPPER
	@warning_ignore("return_value_discarded")
	fx.mount(body, Vector2.RIGHT, arena)
	assert_eq(source.texture, NewFoeDown.texture(NewFoes.SNAPPER))
	assert_eq(source.frame_coords, Vector2i(2, NewFoeDown.DYING), "its facing, dying")
	arena.tick += NewFoeFinishFx.FLY_TICKS + 2
	fx.step()
	assert_eq(source.frame_coords.y, NewFoeDown.WRECK)
	assert_gt(fx.rest().x, 0.0, "thrown along the blow")
	var made: RobotDeathFx = autofree(NewFoeFinishFx.own(NewFoes.SNAPPER, NewFoeFinishFx.KIND))
	assert_true(made is NewFoeFinishFx, "the deaths make it for its kind")


func test_a_gunned_kind_lands_in_its_wreck_and_a_cut_one_keeps_the_machines_death() -> void:
	assert_true(NewFoeFallFx.takes(NewFoes.LOBBER, &"robot_riddled"))
	assert_false(NewFoeFallFx.takes(NewFoes.LOBBER, &"robot_cut"), "a cut is the blade's")
	assert_false(NewFoeFallFx.takes(&"robot_thug", &"robot_riddled"), "only the four")
	assert_null(NewFoeFinishFx.own(NewFoes.LOBBER, &"robot_blown"))
	var source: Sprite2D = Sprite2D.new()
	source.texture = load(NewFoeCard.ART % NewFoes.LOBBER)
	source.hframes = 5
	source.vframes = NewFoeCard.ROWS
	source.frame_coords = Vector2i(1, 0)
	var body: Node2D = Node2D.new()
	body.add_child(source)
	var fx: NewFoeFallFx = autofree(NewFoeFinishFx.own(NewFoes.LOBBER, &"robot_riddled"))
	fx.kind = &"robot_riddled"
	fx.archetype = NewFoes.LOBBER
	@warning_ignore("return_value_discarded")
	fx.mount(body, Vector2.RIGHT, arena)
	assert_eq(source.texture.resource_path, load(NewFoeCard.ART % NewFoes.LOBBER).resource_path)
	arena.tick += NewFoeFallFx.LAND[&"robot_riddled"] + 1
	fx.step()
	assert_eq(source.frame_coords, Vector2i(1, NewFoeDown.WRECK), "its facing, its wreck")
	assert_eq(fx.pivot.rotation, 0.0, "the drawing lies; the card is not tipped")
	LaunchArgs.parse([])
	assert_false(NewFoeFallFx.takes(NewFoes.LOBBER, &"robot_riddled"), "flag off: tipped card")


func test_a_hit_jolts_the_card_along_the_blow_only_with_the_flag() -> void:
	MachineJolt.forced = 1
	for flag_on: bool in [true, false]:
		LaunchArgs.parse(["--foes-n40=on"] if flag_on else [])
		var card: NewFoeCard = autofree(NewFoeCard.new())
		card.setup(NewFoes.WINCH)
		_open(NewFoes.WINCH)
		foe.hurt_dir = Vector2.RIGHT
		foe.hurt_tick = arena.tick
		card.update_fighter(foe, arena)
		var placed: Transform2D = card.transform
		card.settle_jolt()
		assert_eq(card.transform != placed, flag_on, "jolted: %s" % flag_on)
	MachineJolt.forced = -1


func test_an_electric_kill_seizes_and_lands_in_the_wreck_instead_of_standing_dead() -> void:
	var std: StringName = RobotDeathType.STANDARD
	assert_eq(NewFoeFallFx.death_for(foe, std), NewFoeFallFx.SHUTDOWN)
	assert_eq(NewFoeFallFx.death_for(foe, &"robot_cut"), &"robot_cut", "a cut stays a cut")
	var thug: Fighter = Fighter.new()
	thug.archetype = &"robot_thug"
	assert_eq(NewFoeFallFx.death_for(thug, std), std, "only the four")
	var source: Sprite2D = Sprite2D.new()
	source.texture = load(NewFoeCard.ART % NewFoes.WINCH)
	source.hframes = 5
	source.vframes = NewFoeCard.ROWS
	var body: Node2D = Node2D.new()
	body.add_child(source)
	var fx: NewFoeFallFx = autofree(NewFoeFinishFx.own(NewFoes.WINCH, NewFoeFallFx.SHUTDOWN))
	fx.kind = NewFoeFallFx.SHUTDOWN
	fx.archetype = NewFoes.WINCH
	@warning_ignore("return_value_discarded")
	fx.mount(body, Vector2.RIGHT, arena)
	arena.tick += NewFoeFallFx.LAND[NewFoeFallFx.SHUTDOWN] + 1
	fx.step()
	assert_eq(source.frame_coords.y, NewFoeDown.WRECK)
	LaunchArgs.parse([])
	assert_eq(NewFoeFallFx.death_for(foe, std), std, "flag off: the power-down as n39 had it")
