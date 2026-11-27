extends GutTest
## n33 fight 01a: the pick cards wait while the world plays the wave's last death.

const Entry = preload("res://dev/gauntlet/gauntlet.gd")

var entry: Entry
var view: GauntletPickView


func before_each() -> void:
	entry = Entry.new()
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	entry.run.seed = 7
	var picker: GauntletPilot = GauntletPilot.new()
	entry.session = GauntletSession.open_street(bus, data, entry.run, picker)
	entry.waves = GauntletWaves.attach(entry.session, entry.run, picker, 1)
	entry.waves.manual_picks = true
	view = GauntletPickView.new()
	view.waves = entry.waves
	add_child(view)
	entry.pick_view = view


func after_each() -> void:
	view.free()
	entry.session.close()
	entry.free()


func _clear() -> void:
	var s: GauntletSession = entry.session
	s.stage.arena.rivet.pos.x = s.street.current().end_x() + 0.1
	s.step()
	for foe: Fighter in s.stage.arena.hostiles:
		s.stage.arena.damage(foe, foe.max_hp * 10, s.stage.arena.rivet.id, &"claw")
	s.step()


func test_default_hold_follows_the_death_length() -> void:
	assert_eq(entry.pick_hold, Entry.PICK_HOLD_TICKS)
	assert_lt(Entry.PICK_HOLD_TICKS, 0)


func test_hold_is_the_owed_ticks_plus_grace() -> void:
	assert_eq(LastKillHold.clamp_hold(62), 62 + LastKillHold.GRACE_TICKS)
	assert_gt(LastKillHold.clamp_hold(112), LastKillHold.clamp_hold(62))


func test_hold_has_a_floor_and_a_cap() -> void:
	assert_eq(LastKillHold.clamp_hold(0), LastKillHold.FLOOR_TICKS)
	assert_eq(LastKillHold.clamp_hold(-40), LastKillHold.FLOOR_TICKS)
	assert_eq(LastKillHold.clamp_hold(139), 149)
	assert_eq(LastKillHold.clamp_hold(140), LastKillHold.CAP_TICKS)
	assert_eq(LastKillHold.clamp_hold(900), LastKillHold.CAP_TICKS)


func test_a_longer_death_holds_the_cards_longer() -> void:
	var est: LastKillHold = LastKillHold.new()
	est.attach(entry.session)
	var tick: int = entry.session.tick()
	est.need.record(1, tick).table = 40
	assert_eq(est.ticks(), 40 + LastKillHold.GRACE_TICKS)
	est.need.record(2, tick).table = 112
	assert_eq(est.ticks(), 112 + LastKillHold.GRACE_TICKS)
	est.need.record(3, tick).table = 400
	assert_eq(est.ticks(), LastKillHold.CAP_TICKS)


func test_the_view_asks_the_source_for_its_hold() -> void:
	view.hold_source = func() -> int: return 7
	_clear()
	assert_true(view.holding())
	for i: int in 6:
		entry._physics_process(SimClock.TICK_DT)
	assert_false(view.visible)
	entry._physics_process(SimClock.TICK_DT)
	assert_true(view.visible)


func test_hold_keeps_the_world_stepping_with_the_cards_hidden() -> void:
	view.hold_ticks = 5
	_clear()
	assert_eq(entry.waves.pending.size() > 0, true)
	assert_false(view.visible)
	assert_true(view.holding())
	var tick: int = entry.session.tick()
	for i: int in 4:
		entry._physics_process(SimClock.TICK_DT)
	assert_eq(entry.session.tick(), tick + 4)
	assert_false(view.visible)
	entry._physics_process(SimClock.TICK_DT)
	assert_eq(entry.session.tick(), tick + 5)
	assert_true(view.visible)
	assert_false(view.holding())
	entry._physics_process(SimClock.TICK_DT)
	assert_eq(entry.session.tick(), tick + 5)


func test_card_input_does_nothing_during_the_hold() -> void:
	view.hold_ticks = 3
	_clear()
	var event: InputEventAction = InputEventAction.new()
	event.action = RivetCarry.SLOT_ACTIONS[0]
	event.pressed = true
	view._input(event)
	event.pressed = false
	view._input(event)
	assert_false(entry.waves.done)
	assert_true(entry.run.picks.is_empty())
	assert_false(entry.waves.pending.is_empty())


func test_hold_zero_opens_the_cards_on_the_clear_tick_and_freezes() -> void:
	view.hold_ticks = 0
	_clear()
	assert_true(view.visible)
	assert_false(view.holding())
	var tick: int = entry.session.tick()
	entry._physics_process(SimClock.TICK_DT)
	assert_eq(entry.session.tick(), tick)


func test_the_waves_do_not_advance_while_the_cards_are_held() -> void:
	view.hold_ticks = 4
	_clear()
	var wave: int = entry.run.wave
	for i: int in 4:
		entry._physics_process(SimClock.TICK_DT)
	assert_eq(entry.run.wave, wave)
	assert_false(entry.waves.pending.is_empty())
