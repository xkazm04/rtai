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


func _clear(weapon: StringName = &"claw") -> void:
	var s: GauntletSession = entry.session
	s.stage.arena.rivet.pos.x = s.street.current().end_x() + 0.1
	s.step()
	for foe: Fighter in s.stage.arena.hostiles:
		s.stage.arena.damage(foe, foe.max_hp * 10, s.stage.arena.rivet.id, weapon)
	s.step()


func _live() -> LastKillHold:
	view.hold_ticks = entry.pick_hold
	view.watch_deaths(entry.session)
	return view.live_hold


func _steps(count: int) -> void:
	for i: int in count:
		entry._physics_process(SimClock.TICK_DT)


func _dying_rig() -> CutRig:
	var hold: LastKillHold = _live()
	var rig: CutRig = autofree(CutRig.new())
	rig.react = HumanReact.new()
	rig.react.dying = true
	hold.rig_lookup = func(_id: int) -> CutRig: return rig
	entry.session.kills_hook.kills.table.gore_full = false
	return rig


func test_dying_body_holds_until_ten_ticks_after_its_last_pose() -> void:
	_dying_rig().react.length = 80 * SimClock.TICK_DT
	_clear()
	_steps(80 + LastKillHold.GRACE_TICKS - 1)  # the clear step already advanced the clock once
	assert_false(view.visible)
	_steps(2)
	assert_true(view.visible)


## n45 same-fight: the bodies are posed once a drawn frame, up to four ticks at a time. The cards
## come on the same tick all the same, or a slow machine fights the next wave from another tick.
func test_the_cards_come_on_the_same_tick_at_any_frame_rate() -> void:
	var shown: Array[int] = []
	for ticks_a_frame: int in [1, 3, 4]:
		shown.append(_shown_at(ticks_a_frame))
		after_each()
		before_each()
	assert_eq(shown[1], shown[0], "20 frames a second against 60")
	assert_eq(shown[2], shown[0], "15 frames a second against 60")


func _shown_at(ticks_a_frame: int) -> int:
	var rig: CutRig = _dying_rig()
	rig.react.length = 0.9
	_clear()
	var due: int = 1  # the frame of the kill has posed the body once
	for i: int in LastKillHold.CAP_TICKS:
		if i % ticks_a_frame == 0:
			rig.react.t += due * SimClock.TICK_DT
			due = 0
		_steps(1)
		due += 1
		if view.visible:
			return entry.session.tick()
	return -1


func test_settled_body_shows_at_floor_even_if_authored_clip_is_longer() -> void:
	_dying_rig().react.settle()
	_clear()
	_steps(LastKillHold.FLOOR_TICKS - 2)  # the clear step already advanced the clock once
	assert_false(view.visible)
	_steps(1)
	assert_true(view.visible)


func test_moving_piece_caps_at_150_sim_ticks() -> void:
	var hold: LastKillHold = _live()
	_clear()
	var pool: GibSim = entry.session.kills_hook.kills.gibs
	pool.z[0] = 10000.0
	_steps(LastKillHold.CAP_TICKS - 2)
	assert_false(view.visible)
	_steps(1)
	assert_true(view.visible)
	assert_false(pool.at_rest(0))
	# Once released, this wave's pieces cannot hold a later offer.
	hold.begin()
	assert_false(_advance_clock(LastKillHold.FLOOR_TICKS - 1))
	assert_true(_advance_clock(1))


func _advance_clock(count: int) -> bool:
	var ready: bool = false
	for i: int in count:
		entry.session.world.context().clock.complete_tick()
		ready = view.live_hold.ready_to_show()
	return ready


func test_any_piece_of_the_wave_can_restart_the_grace() -> void:
	var hold: LastKillHold = _live()
	var pool: GibSim = entry.session.kills_hook.kills.gibs
	pool.kills = 2
	pool.kill_of[0] = 0
	pool.kill_of[1] = 1
	pool.z[0] = 1.0
	hold.begin()
	assert_false(_advance_clock(44))
	pool.z[0] = 0.0
	assert_false(hold.ready_to_show())
	assert_false(_advance_clock(9))
	pool.vel[1] = Vector2.RIGHT
	assert_false(hold.ready_to_show())
	pool.vel[1] = Vector2.ZERO
	assert_false(hold.ready_to_show())
	assert_false(_advance_clock(9))
	assert_true(_advance_clock(1))


func test_standard_body_without_a_rig_uses_its_death_duration() -> void:
	@warning_ignore("return_value_discarded")
	_live()
	entry.session.kills_hook.kills.table.gore_full = false
	_clear()
	_steps(LastKillNeed.GENERIC_TICKS + LastKillHold.GRACE_TICKS - 2)
	assert_false(view.visible)
	_steps(1)
	assert_true(view.visible)


func test_nail_pin_plays_its_track_after_the_pieces_stop() -> void:
	@warning_ignore("return_value_discarded")
	_live()
	_clear(&"gloria")
	var pool: GibSim = entry.session.kills_hook.kills.gibs
	pool.z.fill(0.0)
	pool.vz.fill(0.0)
	pool.vel.fill(Vector2.ZERO)
	_steps(80 + LastKillHold.GRACE_TICKS - 2)
	assert_false(view.visible)
	_steps(1)
	assert_true(view.visible)


func test_hold_keeps_the_world_stepping_with_the_cards_hidden() -> void:
	view.hold_ticks = 5
	_clear()
	assert_false(entry.waves.pending.is_empty())
	assert_false(view.visible)
	assert_true(view.holding())
	var tick: int = entry.session.tick()
	_steps(4)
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
	_steps(4)
	assert_eq(entry.run.wave, wave)
	assert_false(entry.waves.pending.is_empty())
