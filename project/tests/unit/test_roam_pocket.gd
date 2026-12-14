extends GutTest
## Night n40 roam (--roam-fight): the fight pocket. At wanted 1+ a sim cop within OPEN_M of Rivet on
## foot opens it and every cop within TAKE_M leaves the sim for the arena as a squad member of his
## look; nobody opens it at wanted 0 or while he sits in a car; it closes won when nobody of it
## stands (the dead stay), escaped when he is far from all of them for LEAVE_TICKS (the standing go
## back to the sim, engaged), lost when he goes down (and the heat clears).

const AT: Vector2 = Vector2(290.5, 300.5)


func after_each() -> void:
	RoamFight.override = ""


func _stage(cops: Array[Vector2], level: int) -> RoamStage:
	var sim: CitySimRef = CitySimRef.new()
	CityWallMap.paint(sim, true)
	for p: Vector2 in cops:
		assert_gte(CityWallMap.spawn_cop(sim, p), 0)
	var city: CitySystem = CitySystem.new(false)
	city.sim = sim
	city.target = AT
	var bus: EventBus = autofree(EventBus.new())
	var s: RoamStage = RoamWorld.stage_for(city, null)
	s.setup(World.build_context(bus, DataStore.new(), 1))
	s.arena.rivet.pos = AT
	var heat: CityHeat = CityHeat.new(city)
	heat.meter = HeatMeter.new(bus)
	heat.meter.set_level(level)
	s.pocket.heat = heat
	return s


func _sim_cops(s: RoamStage) -> int:
	return RoamCops.within(s.follow.sim, AT, 500.0).size()


func test_a_cop_near_rivet_at_wanted_one_opens_it_and_his_neighbours_join() -> void:
	var s: RoamStage = _stage([AT + Vector2(5, 0), AT + Vector2(-12, 3), AT + Vector2(40, 0)], 1)
	s.pocket.step(s, 1)
	assert_true(s.pocket.open)
	assert_eq(
		s.pocket.members().size(), 2, "the near one and the one within TAKE_M; not the far one"
	)
	assert_eq(s.arena.hostiles.size(), 2)
	assert_eq(_sim_cops(s), 1, "the two left the sim")
	for h: Fighter in s.pocket.members():
		assert_eq(h.archetype, &"patrol_cop", "the foot cop's look fights as the patrol cop")
		assert_true(s.arena.squad_ai.owns(h), "a squad member")


func test_nobody_opens_it_at_wanted_zero_or_from_a_car() -> void:
	var s: RoamStage = _stage([AT + Vector2(3, 0)], 0)
	s.pocket.step(s, 1)
	assert_false(s.pocket.open, "wanted 0: the cop walks on")
	s.pocket.heat.meter.set_level(2)
	s.arena.rivet.set_meta(ArenaCarSeat.SEATED, true)
	s.pocket.step(s, 2)
	assert_false(s.pocket.open, "seated: a car fight is the chase's")


func test_won_when_nobody_stands_and_the_dead_stay() -> void:
	var s: RoamStage = _stage([AT + Vector2(4, 0), AT + Vector2(0, 5)], 1)
	s.pocket.step(s, 1)
	for h: Fighter in s.pocket.members():
		h.hp = 0.0
	s.pocket.step(s, 2)
	assert_false(s.pocket.open)
	assert_eq(s.pocket.won, 1)
	assert_eq(s.arena.hostiles.size(), 2, "the bodies stay where they fell")
	assert_eq(_sim_cops(s), 0, "nobody goes back")


func test_escaped_when_he_is_far_for_long_enough_and_the_standing_go_back() -> void:
	var s: RoamStage = _stage([AT + Vector2(4, 0), AT + Vector2(0, 5)], 1)
	s.pocket.step(s, 1)
	s.arena.rivet.pos = AT + Vector2(RoamPocket.LEAVE_M + 5.0, 0)
	for t: int in RoamPocket.LEAVE_TICKS - 1:
		s.pocket.step(s, 2 + t)
	assert_true(s.pocket.open, "not yet: they still look for him")
	s.pocket.step(s, 999)
	assert_false(s.pocket.open)
	assert_eq(s.pocket.escaped, 1)
	assert_eq(s.pocket.returned, 2)
	assert_eq(_sim_cops(s), 2, "back on the street")
	assert_eq(s.arena.hostiles.size(), 0)


func test_lost_when_he_goes_down_and_the_heat_clears() -> void:
	var s: RoamStage = _stage([AT + Vector2(4, 0)], 2)
	s.pocket.step(s, 1)
	s.pocket.rivet_down(s)
	assert_false(s.pocket.open)
	assert_eq(s.pocket.lost, 1)
	assert_eq(s.pocket.heat.meter.level, 0)
	assert_eq(_sim_cops(s), 1)


func test_the_squad_heat_three_looks_fight_as_their_kinds() -> void:
	assert_eq(RoamCops.archetype(SimConst.ART_COP), &"patrol_cop")
	assert_eq(RoamCops.archetype(RoamCops.RIOT_ART), &"riot_cop")
	assert_eq(RoamCops.archetype(RoamCops.SWAT_ART), &"swat")


func test_the_switch_reads_its_flag_then_the_umbrella() -> void:
	RoamFight.override = "on"
	assert_true(RoamFight.on())
	RoamFight.override = "off"
	assert_false(RoamFight.on())


func test_the_camera_frames_him_on_foot_as_quest_one_and_in_the_car_as_before() -> void:
	assert_eq(RoamCam.mode_for(false), &"on_foot")
	assert_eq(RoamCam.mode_for(true), &"car")


func test_rivet_repairs_only_out_of_the_fight_and_the_polices_sight() -> void:
	var s: RoamStage = _stage([AT + Vector2(4, 0)], 1)
	assert_true(s.arena is RoamCombat, "the stage fights on the roam arena")
	s.pocket.step(s, 1)
	var r: Fighter = s.arena.rivet
	r.hp = r.max_hp * 0.5
	r.hurt_tick = -100000
	s.arena.step(2)
	assert_eq(r.hp, r.max_hp * 0.5, "mid-fight: the hits stay with him")
	s.pocket.rivet_down(s)
	s.pocket.heat.seen = true
	s.arena.step(3)
	assert_eq(r.hp, r.max_hp * 0.5, "the pocket over but a street cop sees him: still waits")
	s.pocket.heat.seen = false
	s.arena.step(4)
	assert_gt(r.hp, r.max_hp * 0.5, "out of their sight: he repairs")


func test_a_lost_fight_is_said_on_the_notice_line() -> void:
	var s: RoamStage = _stage([], 0)
	var notice: SaveNotice = SaveNotice.new()
	var host: Node = Node.new()
	add_child_autofree(host)
	var n: RoamNotice = RoamNotice.attach(host, s, notice)
	n._process(0.0)
	assert_eq(notice.text(), "", "nothing to say yet")
	s.deaths += 1
	n._process(0.0)
	assert_ne(notice.text(), "", "he went down: the line says so")


func test_the_far_dead_leave_the_arena_and_the_near_ones_stay() -> void:
	var s: RoamStage = _stage([AT + Vector2(4, 0), AT + Vector2(0, 5)], 1)
	s.pocket.step(s, 1)
	for h: Fighter in s.pocket.members():
		h.hp = 0.0
	s.pocket.step(s, 2)  # won: both lie where they fell
	s.pocket.prune(s.arena)
	assert_eq(s.arena.hostiles.size(), 2, "near him: they stay")
	s.arena.rivet.pos = AT + Vector2(RoamPocket.PRUNE_M + 10.0, 0)
	s.pocket.prune(s.arena)
	assert_eq(s.arena.hostiles.size(), 0, "he is far off: they are gone")
