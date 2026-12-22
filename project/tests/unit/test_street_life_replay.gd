extends GutTest
## n43 street: the sim cannot tell the pavement's life is there, and what that life does through a
## whole wave: out, gone and shut in the fight, back after the last kill.

const TICKS: int = 1900

var _actions: Array[StringName] = []


func before_all() -> void:
	_actions = InputMap.get_actions()


## A street session adds its actions to the InputMap: take them out again (no leak).
func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)


## A bot's street run, recorded; `watched` steps a StreetLife beside it every tick.
func _run(watched: bool, counts: Dictionary) -> ReplayLog:
	var bus: EventBus = EventBus.new()
	var data: DataStore = DataStore.new()
	var run: GauntletRun = GauntletRun.new()
	run.seed = 1
	var pilot: GauntletTestPlayer = GauntletTestPlayer.new()
	pilot.configure(&"average", &"greedy", 1)
	var session: GauntletSession = GauntletSession.open_street(bus, data, run, pilot)
	pilot.bind(run, session)
	var waves: GauntletWaves = GauntletWaves.attach(session, run, pilot, 1)
	session.world.loop().start_recording()
	var life: StreetLife = null
	if watched:
		life = StreetLife.new()
		life.tick_of = func() -> int: return session.tick()
		life.rivet_of = func() -> Vector2: return session.stage.arena.rivet.pos * 32.0
		life.ears.listen(session.stage.arena)
		life.blocks = StreetBlocks.new(life, session.street)
	for tick: int in TICKS:
		session.step()
		if life != null:
			@warning_ignore("return_value_discarded")
			life.advance()
			_count(life, counts)
	var log_of: ReplayLog = session.world.loop().finish_recording()
	counts["kills"] = session.stage.arena.kills
	counts["done"] = waves.done
	session.close()
	if life != null:
		life.cast.free()
		life.free()
	bus.free()
	data.free()
	return log_of


static func _count(life: StreetLife, counts: Dictionary) -> void:
	var out: int = 0
	var shut: int = 0
	for p: StreetPlace in life.places:
		for who: StreetPerson in p.people:
			out += 1 if not who.hidden() else 0
		shut += 1 if p.alarm.shut >= 1.0 else 0
	var most: int = counts.get("most_out", 0)
	counts["most_out"] = maxi(most, out)
	var shuts: int = counts.get("most_shut", 0)
	counts["most_shut"] = maxi(shuts, shut)
	counts["out"] = out
	counts["shut"] = shut
	var line: Array = counts.get_or_add("line", [])
	if life.env.tick % 60 == 0:
		line.append("%d:%d/%d" % [life.env.tick / 60, out, shut])


func test_a_replay_is_the_same_with_the_street_alive() -> void:
	var counts: Dictionary = {}
	var with_life: ReplayLog = _run(true, counts)
	var without: ReplayLog = _run(false, {})
	var out: int = counts.get("most_out", 0)
	assert_gt(out, 6, "people were out: without them the two runs agree for nothing")
	assert_eq(with_life.first_divergence(without), "")
	var shut: int = counts.get("most_shut", 0)
	assert_gt(shut, 0, "a front shut during the fight")
	var back: int = counts["out"]
	assert_gt(back * 2, out, "they came back after the last kill")
	var still_shut: int = counts["shut"]
	assert_eq(still_shut, 0, "and the fronts opened")
	Log.info("street_life", str(counts))
