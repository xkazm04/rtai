extends GutTest
## n43 run: the road's screen opens as the last card is taken, holds the fight, and answers to the
## same keys as the cards; the goal slip says what is left.

const Entry = preload("res://dev/gauntlet/gauntlet.gd")

var entry: Entry
var waves: RouteWaves
var picks: GauntletPickView
var view: RouteChoiceView
var _guard: TestStateGuard


func before_all() -> void:
	_guard = TestStateGuard.snapshot(get_tree())


func after_all() -> void:
	_guard.restore(get_tree())


func before_each() -> void:
	RouteTable.mode = &"on"
	entry = Entry.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	entry.run.seed = 7
	var picker: GauntletPilot = GauntletPilot.new()
	entry.session = GauntletSession.open_street(bus, data, entry.run, picker)
	entry.waves = GauntletWaves.attach(entry.session, entry.run, picker, 0)
	entry.waves.manual_picks = true
	waves = entry.waves as RouteWaves
	picks = GauntletPickView.new()
	picks.waves = waves
	add_child(picks)
	view = RouteChoiceView.new()
	view.waves = waves
	add_child(view)


func after_each() -> void:
	RouteTable.mode = &""
	view.free()
	picks.free()
	entry.session.close()
	entry.free()


func _clear() -> void:
	var s: GauntletSession = entry.session
	s.stage.arena.rivet.pos.x = s.street.current().end_x() + 0.1
	s.step()
	for foe: Fighter in s.stage.arena.hostiles.duplicate():
		s.stage.arena.damage(foe, foe.max_hp * 10, s.stage.arena.rivet.id, &"claw")
	s.step()


func _key(on: Control, slot: int, pressed: bool) -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = RivetCarry.SLOT_ACTIONS[slot]
	event.pressed = pressed
	on.call(&"_input", event)


func test_the_road_opens_after_the_card_and_answers_to_a_key_on_release() -> void:
	_clear()
	assert_true(picks.visible)
	assert_false(view.visible, "the cards come first")
	_key(picks, 0, true)
	_key(picks, 0, false)
	assert_false(picks.visible)
	assert_true(view.visible)
	assert_eq(view._cards.get_child_count(), 3)
	_key(view, 0, false)
	assert_true(view.visible, "the release that took the card takes no road")
	var tick: int = entry.session.tick()
	entry._physics_process(SimClock.TICK_DT)
	assert_eq(entry.session.tick(), tick, "the fight waits")
	var way: RouteBlock = waves.ways[1]
	_key(view, 1, true)
	_key(view, 1, false)
	assert_false(view.visible)
	assert_eq(waves.here, way)
	entry._physics_process(SimClock.TICK_DT)
	assert_eq(entry.session.tick(), tick + 1)


func test_a_card_shows_who_is_there_and_reads_itself_out() -> void:
	_clear()
	assert_true(waves.choose(0))
	for i: int in waves.ways.size():
		var card: RouteCard = view._cards.get_child(i)
		var there: Array[StringName] = waves.roster_of(waves.ways[i])
		assert_eq(card.roster, RouteRoster.at_first(waves.ways[i], there))
		assert_false(card.accessibility_name.contains("ROUTE__"), card.accessibility_name)
		assert_false(card.accessibility_name.contains("{"), card.accessibility_name)


func test_every_name_on_the_map_is_in_the_catalogue() -> void:
	var table: RouteTable = RouteTable.shared()
	var keys: Array[String] = []
	for goal: RouteTable.Goal in table.goals:
		keys.append("ROUTE__GOAL__%s" % String(goal.id).to_upper())
		keys.append("ROUTE__ASK__%s" % String(goal.id).to_upper())
		keys.append("ROUTE__HUD__%s" % String(goal.id).to_upper())
	for crowd: RouteTable.Crowd in table.crowds:
		keys.append("ROUTE__CROWD__%s" % String(crowd.id).to_upper())
	for id: StringName in table.rewards:
		keys.append("ROUTE__PAY__%s" % String(id).to_upper())
	for place: StringName in RouteStreet.places(entry.session.street):
		keys.append("ROUTE__PLACE__%s" % String(place).to_upper())
	for key: String in keys:
		assert_ne(tr(key), key)


func test_the_slip_counts_down_a_held_block() -> void:
	_clear()
	assert_true(waves.choose(0))
	var block: RouteBlock = waves.ways[0]
	block.goal = waves.map.table.goal(&"hold")
	assert_true(waves.choose_route(0))
	entry.session.stage.arena.rivet.hp_floor = 1.0
	entry.session.stage.arena.rivet.pos.x = entry.session.street.current().end_x() + 0.1
	entry.session.step()
	var wave: RouteLiveWave = waves.newest()
	assert_eq(RouteGoalHud.status(wave, entry.session.tick()), "25 s to hold")
	wave.goal.state = RouteGoal.State.MET
	assert_eq(RouteGoalHud.status(wave, entry.session.tick()), "They run!")


## The fight draws at Ink's 48 px a metre; the marks once used the city's 32 and pointed at nobody.
func test_the_pointer_stands_over_the_man() -> void:
	var foe: Fighter = Fighter.new()
	foe.pos = Vector2(40.0, 3.0)
	assert_almost_eq(RouteMarks.over(foe).x, FoeStunView.px(foe.pos).x, 0.01)
	var fight: Node2D = Node2D.new()
	fight.scale = Vector2(0.5, 0.5)
	fight.position = Vector2(100, 20)
	add_child_autofree(fight)
	var marks: RouteMarks = RouteMarks.new()
	fight.add_child(marks)
	marks.set_process(false)
	var at: Vector2 = fight.position + FoeStunView.px(foe.pos) * 0.5
	assert_almost_eq(marks.on_screen(foe), at, Vector2.ONE * 0.1)
