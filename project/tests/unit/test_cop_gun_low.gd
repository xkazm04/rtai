extends GutTest
## The patrol cop's gun hangs at his leg but for the wind-up and the shot (--cop-low-n45), and a
## slam the sim lets him stand through is not drawn as a fall.

var _arena: CombatArena
var _h: Fighter
var _mind: SquadMind
var _view: CopGunLow


func before_each() -> void:
	LaunchArgs.parse(["--ranged-tell=on", "--cop-low-n45=on"])
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(11).stream(&"combat"))
	_arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.rivet.pos = Vector2.RIGHT * 9.0
	_arena.tick = 100
	_h = _arena.squad_ai.spawn_member(_arena, Vector2.ZERO, &"patrol_cop")
	_h.pos = Vector2.ZERO
	_mind = _arena.squad_ai.mind_for(_h)
	_mind.agent.sees = true
	_mind.agent.token = true
	_h.cooldown = 200
	_view = CopGunLow.new()
	_view.arena = _arena
	autofree(_view)


func after_each() -> void:
	LaunchArgs.parse()


func test_the_gun_is_up_from_the_first_tick_of_the_wind_up() -> void:
	assert_false(_view.raised(_h), "he waits")
	_h.cooldown = 29
	assert_eq(RangedTell.left(_h, _arena), 0)
	assert_false(_view.raised(_h), "one tick before it begins")
	_arena.tick += 1
	_h.cooldown = 28
	assert_gt(RangedTell.left(_h, _arena), 0)
	assert_true(_view.raised(_h), "its first tick")


func test_it_stays_up_through_the_shot_and_comes_down_after_it() -> void:
	_mind.agent.shot_tick = _arena.tick
	for age: int in CopGunLow.AFTER_SHOT + 1:
		assert_true(_view.raised(_h), "%d ticks after the shot" % age)
		_arena.tick += 1
	assert_false(_view.raised(_h))


func test_a_wind_up_he_gives_up_lets_the_gun_sink_without_a_flicker() -> void:
	_h.cooldown = 10
	assert_true(_view.raised(_h))
	_mind.agent.token = false
	_arena.tick += CopGunLow.AFTER_TELL
	assert_true(_view.raised(_h))
	_arena.tick += 1
	assert_false(_view.raised(_h))


func test_it_stays_up_from_round_to_round_of_a_volley() -> void:
	_mind.agent.shot_tick = _arena.tick - CopGunLow.AFTER_SHOT - 1
	assert_false(_view.raised(_h), "the volley is over")
	_h.burst_left = 1
	assert_eq(RangedTell.left(_h, _arena), 0, "the wind-up clock is silent between rounds")
	assert_true(_view.raised(_h))


func test_a_paused_round_keeps_it_up_while_he_stands_and_not_while_he_runs() -> void:
	_mind.paused_rounds = 1
	assert_true(_view.raised(_h))
	_view._aimed.clear()
	_mind.agent.gait.mode = FoeGait.Mode.TRAVEL
	_mind.agent.gait.run_aim_tick = _arena.tick - 10
	assert_true(FoeGaitDrive.gun_down(_arena, _h), "he runs")
	assert_false(_view.raised(_h))


func test_loaded_with_the_turn_his_he_waits_for_the_line_with_the_gun_up() -> void:
	_mind.agent.sees = false
	_h.cooldown = 0
	assert_eq(RangedTell.left(_h, _arena), 0)
	assert_true(_view.raised(_h))
	_view._aimed.clear()
	_mind.agent.token = false
	assert_false(_view.raised(_h), "not his turn")


func test_a_scripted_man_keeps_the_drawing_he_had() -> void:
	_h.set_meta(RangedTell.SCRIPT_DUE, 400)
	assert_true(_view.raised(_h))
	_h.remove_meta(RangedTell.SCRIPT_DUE)
	_arena.squad_ai = null
	assert_true(_view.raised(_h))


func test_the_low_sheets_have_the_cells_of_the_aiming_ones() -> void:
	for pitch: String in ["p55", "p70"]:
		for file: String in CopGunLow.LOW:
			var dir: String = StreetWalkerCards.DIR + pitch + "/"
			var aims: Texture2D = load(dir + file)
			var low: Texture2D = load(dir + CopGunLow.LOW[file])
			assert_eq(low.get_size(), aims.get_size(), "%s %s" % [pitch, file])


func test_the_card_gets_the_low_sheet_and_its_own_back() -> void:
	var card: Sprite2D = Sprite2D.new()
	add_child_autofree(card)
	var own: Texture2D = load(StreetWalkerCards.DIR + "p70/" + StreetCopWalk.EIGHT)
	card.texture = own
	_view._lower(card)
	assert_eq(card.texture.resource_path.get_file(), CopGunLow.LOW[StreetCopWalk.EIGHT])
	_view.restore()
	assert_eq(card.texture, own)
	card.texture = load(StreetWalkerCards.DIR + "p70/cop_patrol_strike.png")
	_view._lower(card)
	assert_eq(card.texture.resource_path.get_file(), "cop_patrol_strike.png", "his whip is his own")


func test_a_slam_he_stands_through_is_not_drawn_as_a_fall() -> void:
	assert_eq(CopGunLow.felt(_h, _arena, &"blast"), &"heavy")
	assert_eq(CopGunLow.felt(_h, _arena, &"melee"), &"melee")
	PlayerShock.areas_of(_arena)._fx(_h).down_ticks = FightAreas.DOWN_TICKS
	assert_eq(CopGunLow.felt(_h, _arena, &"blast"), &"blast", "really down: he lies")


func test_off_changes_nothing() -> void:
	LaunchArgs.parse(["--cop-low-n45=off"])
	assert_eq(CopGunLow.felt(_h, _arena, &"blast"), &"blast")
