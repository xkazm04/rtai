extends GutTest
## n43 run: the road a player or a bot chose is a recorded decision, so a run with the map replays
## from its seed, its input tape and its decisions; another road is another run.

const WAVES: int = 3

var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())
	RouteTable.mode = &"on"


func after_all() -> void:
	RouteTable.mode = &""
	_guard.restore(get_tree())


func _open(c: WaveCase, pilot: GauntletPilot = null) -> WavePlay:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var w: WavePlay = c.open(bus, data, pilot)
	w.session.stage.arena.rivet.hp_floor = 1.0
	return w


func _record() -> ReplayLog:
	var c: WaveCase = WaveCase.new()
	c.seed = 11
	c.waves = WAVES
	var bot: GauntletTestPlayer = GauntletTestPlayer.new()
	bot.configure(&"expert", &"random", 11)
	var w: WavePlay = _open(c, bot)
	w.loop().start_recording()
	for i: int in 14000:
		if w.over():
			break
		w.step()
	assert_eq(w.run.route.size(), WAVES - 1)
	var log: ReplayLog = w.loop().finish_recording()
	w.close()
	return log


func _verify(log: ReplayLog) -> String:
	var w: WavePlay = _open(WaveCase.of_log(log))
	var reason: String = w.verify(log)
	w.close()
	return reason


func _roads(log: ReplayLog) -> Array[Array]:
	var out: Array[Array] = []
	for row: Array in log.choices:
		if row[2] == "route":
			out.append(row)
	return out


func test_a_road_replays_and_another_road_diverges() -> void:
	var log: ReplayLog = _record()
	var roads: Array[Array] = _roads(log)
	assert_eq(roads.size(), WAVES - 1)
	assert_eq(_verify(log), "")
	var way: int = roads[0][3]
	roads[0][3] = (way + 1) % 3
	assert_ne(_verify(log), "")
