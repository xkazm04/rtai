extends GutTest
## n45 (--foot-hunt-n45): officers who fire at Rivet on foot come for him and the wanted level holds
## (FootHunt, asked by CityHeat); those the fight has no room for do not stand in one another. Map:
## CityWallMap (open pavement, a wall at x 300..302).

const COP: Vector2 = Vector2(290.5, 270.5)
const FAR: Vector2 = Vector2(290.5, 286.5)

var _bus: EventBus
var _city: CitySystem
var _heat: CityHeat


func before_each() -> void:
	_start(["--foot-hunt-n45=on"])


func after_each() -> void:
	LaunchArgs.parse()


func _start(args: Array[String]) -> void:
	LaunchArgs.parse(PackedStringArray(args))
	_bus = autofree(EventBus.new())
	_city = CitySystem.new(false)
	_city.sim = CityWallMap.walled(true)
	_city.body = RivetBody.new(BodyTable.load_default(), FAR)
	assert_gte(CityWallMap.spawn_cop(_city.sim, COP), 0)
	_heat = CityHeat.new(_city)
	_heat.setup(WorldContext.new(_bus, null, null, RngRegistry.new(1)))
	_heat.patrol.want = 0


## `ticks` of a hunt with Rivet standing at `at`, last seen where the officer is.
func _hunt(at: Vector2, ticks: int) -> void:
	_city.target = at
	_city.focus = at
	_heat.last_seen = COP
	_heat.meter.set_level(1)
	for t: int in ticks:
		_heat.step(t, TickInput.new())
		_city.sim.step(SimClock.TICK_DT, at.x, at.y, at.x, at.y)


func test_the_switch_and_the_night_turn_it_on_and_quest_one_never_has_it() -> void:
	assert_not_null(_heat.foot_hunt)
	_start([])
	assert_null(_heat.foot_hunt)
	_start(["--n45=on"])
	assert_not_null(_heat.foot_hunt)
	_start(["--n45=on", "--foot-hunt-n45=off"])
	assert_null(_heat.foot_hunt)
	LaunchArgs.parse(["--foot-hunt-n45=on"])
	var quest: CityHeat = CityHeat.new(_city)
	quest.quest_meter = HeatMeter.new(_bus)
	quest.setup(WorldContext.new(_bus, null, null, RngRegistry.new(1)))
	assert_null(quest.foot_hunt)


func test_without_it_he_is_fired_at_from_16_m_and_the_level_falls() -> void:
	_start([])
	_hunt(FAR, _heat.meter.drain_ticks + 5)
	assert_eq(_heat.last_seen, COP, "nobody says where he is")
	assert_gt(_officers()[0].distance_to(FAR), 11.0, "the officer walks to and fro")
	assert_eq(_heat.meter.level, 0)


func test_who_fires_at_him_comes_and_the_level_holds() -> void:
	_hunt(FAR, _heat.meter.drain_ticks + 5)
	assert_eq(_heat.last_seen, FAR)
	assert_lt(_officers()[0].distance_to(FAR), 8.0)
	assert_eq(_heat.meter.level, 1)


func test_the_wanted_paper_is_whole_while_they_fire_at_him() -> void:
	var paper: HudWanted = autofree(HudWanted.new())
	RoamWorld.feed_sign(paper, _heat)
	_heat.meter.sight_m = 3.0  # he fires from 7 m and more
	_hunt(FAR, 300)
	assert_false(_heat.seen, "out of the police's own sight, and under fire")
	for t: int in HudWanted.UNSEEN_TICKS * 2:
		_heat.step(300 + t, TickInput.new())
		_city.sim.step(SimClock.TICK_DT, FAR.x, FAR.y, FAR.x, FAR.y)
		var level: int = paper.level_of.call()
		var hunted: bool = paper.hunted_of.call()
		paper.step(level, hunted, 1)
		if paper.thin < 1.0:
			break
	assert_eq(paper.thin, 1.0)


func test_behind_a_wall_nothing_is_new() -> void:
	_hunt(Vector2(306.5, 270.5), 300)
	assert_eq(_heat.last_seen, COP)


func test_a_deed_seen_from_afar_is_no_new_crime() -> void:
	_hunt(FAR, 1)
	for t: int in range(1, 200):
		if _heat.last_seen == FAR:
			break
		_heat.step(t, TickInput.new())
		_city.sim.step(SimClock.TICK_DT, FAR.x, FAR.y, FAR.x, FAR.y)
	assert_eq(_heat.last_seen, FAR, "a round told them")
	assert_false(_heat.seen, "he is still out of the police's own sight")
	_bus.pedestrian_struck.emit(3, true)
	_heat.step(200, TickInput.new())
	assert_eq(_heat.meter.level, 1, "the ladder is as it was")


func test_nobody_is_told_while_he_sits_in_a_car() -> void:
	_city.body.on = false
	_hunt(FAR, 120)
	assert_eq(_heat.last_seen, COP)


func test_those_beside_the_fight_step_out_of_the_fighters() -> void:
	var at: Vector2 = COP + Vector2(0.0, 6.0)
	_heat.foot_hunt.fighters = func() -> PackedVector2Array: return PackedVector2Array([COP])
	_hunt(at, 90)
	assert_gt(_heat.foot_hunt.placed, 0)
	var p: Vector2 = _officers()[0]
	assert_gt(p.distance_to(COP), 1.2, "a place of his own")
	assert_lt(p.distance_to(at), 7.3, "on the ring round Rivet")


func _officers() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	var snap: PackedFloat64Array = _city.sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[r + 1]) == SimConst.K_COP:
			@warning_ignore("return_value_discarded")
			out.append(Vector2(snap[r + 4], snap[r + 5]))
	return out
