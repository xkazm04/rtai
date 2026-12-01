extends GutTest
## Quest 1's real input loop consumes the press once, including while a weapon draws.


class Pad:
	extends InputSource
	var buttons: int = 0

	func sample(_tick: int) -> TickInput:
		return TickInput.new(buttons)


var _session: Quest1Session
var _pad: Pad
var _city: bool
var _opened: Array[Quest1Session] = []


func before_each() -> void:
	_city = Quest1Session.on_city
	Quest1Session.on_city = true
	LaunchArgs.parse([])
	_session = _open()
	_pad = Pad.new()
	_session.tape.live = _pad
	_session.step()


func after_each() -> void:
	for session: Quest1Session in _opened:
		session.live.cursor_px = Callable()
		session.autosave = null
		session.stage.watch(null)
	_opened.clear()
	Quest1Session.on_city = _city
	LaunchArgs.parse()


func _open() -> Quest1Session:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var session: Quest1Session = Quest1Session.open(bus, data)
	_opened.append(session)
	autofree(session.world)
	return session


## Returns the zero-based ticks at which the production stage actually fired.
func _hold(pressed: bool, ticks: int) -> Array[int]:
	var shots: Array[int] = []
	_pad.buttons = PlayerCommand.pack_aim(Vector2.RIGHT, _session.actions)
	if pressed:
		_pad.buttons |= 1 << _session.actions.bit(&"fire")
	for i: int in ticks:
		var before: int = _session.stage.shots_fired
		_session.step()
		if before < _session.stage.shots_fired:
			shots.append(i)
	return shots


func test_default_quest_wheel_uses_the_physical_click_and_rifle_burst() -> void:
	var arena: CombatArena = _session.stage.arena
	assert_true(_session.actions.wheel)
	assert_not_null(_session.city)
	arena.rivet.weapon = &"pistol"
	assert_eq(_hold(true, 65), [], "press during draw cannot fire when the draw clears")
	assert_eq(_hold(false, 1), [])
	assert_eq(_hold(true, 120), [0], "two seconds of held pistol fire")
	assert_eq(_hold(false, 1), [])
	assert_eq(_hold(true, 1), [0], "a second physical click fires once")
	assert_true(_session.pilot.hold.reload(0.3))
	assert_eq(_hold(true, 90), [], "holding through reload cannot manufacture a press")
	arena.rifle_drops.append(arena.rivet.pos)
	assert_true(arena.grab_rifle(1.0))
	assert_eq(_hold(false, 90), [])
	assert_eq(_hold(true, 62), [0, 6, 12, 18, 55, 61])


func test_holding_an_automatic_still_fires_at_the_light_rate() -> void:
	_session.stage.arena.rivet.weapon = &"machine_pistol"
	assert_eq(_hold(false, 90), [])
	assert_eq(_hold(true, 60), [0, 6, 12, 18, 24, 30, 36, 42, 48, 54])


func test_holding_after_a_bottle_windup_cannot_start_the_next_bottle() -> void:
	_session.stage.arena.rivet.weapon = &"molotov"
	assert_eq(_hold(false, 90), [])
	var windup: int = _session.pilot.hold.table.grip_of(&"molotov").windup_ticks
	assert_eq(_hold(true, 180), [windup - 1])
	assert_eq(_session.pilot.throw.winds, 1)
	assert_eq(_hold(false, 1), [])
	assert_eq(_hold(true, 1), [])
	assert_eq(_hold(false, windup), [windup - 2], "release still commits the wind-up")


func test_bare_gloria_needs_a_click_after_the_rifle_runs_dry() -> void:
	_session.stage.guns = null
	var arena: CombatArena = _session.stage.arena
	arena.rifle_drops.append(arena.rivet.pos)
	assert_true(arena.grab_rifle(1.0))
	arena.rifle_ammo = 1
	assert_eq(_hold(false, 90), [])
	assert_eq(_hold(true, 120), [0])
	assert_eq(arena.rivet.weapon, &"gloria")
	assert_null(arena.gun)
	assert_eq(_hold(false, 1), [])
	assert_eq(_hold(true, 90), [0])


func test_checkpoint_choices_survive_opposite_launches_and_old_saves() -> void:
	for old: bool in [true, false]:
		_session.stage.set_campaign_cadence(old)
		var body: Dictionary = _session.checkpoint(_session.beat_id()).to_dict()
		assert_eq(str(body.cadence), "old" if old else "new")
		if old:
			assert_true(body.erase("cadence"))
		var cp: Checkpoint = Checkpoint.from_json(JSON.stringify(body))
		LaunchArgs.parse(["--gun-cadence=new" if old else "--gun-cadence=old"])
		var bus: EventBus = autofree(EventBus.new())
		var data: DataStore = autofree(DataStore.new())
		var back: Quest1Session = Quest1Session.resume(bus, data, cp)
		assert_not_null(back)
		if back != null:
			_opened.append(back)
			autofree(back.world)
			assert_eq(back.stage.arena.legacy_cadence, old)
			assert_eq(back.stage.guns.tap, old)
			assert_eq(back.stage.guns.table.weapon(&"pistol").interval_ticks, 15 if old else 24)


func test_recording_and_in_memory_playback_use_the_session_profile() -> void:
	var loop: SimLoop = _session.world.loop()
	var header: Dictionary = loop.get_meta(&"record_options")
	header["flags"] = ["--vault", "--gun-cadence=new", "--bikes=2"]
	loop.start_recording()
	_session.stage.set_campaign_cadence(true)
	var tape: ReplayLog = loop.finish_recording()
	_session.stage.set_campaign_cadence(false)  # A sealed tape keeps its historical profile.
	var recorded: Array = tape.to_dict().get("flags", [])
	assert_eq(recorded, ["--bikes=2", "--gun-cadence=old", "--vault"])
	for flags: Array in [[], ["--gun-cadence=old"], ["--gun-cadence=new"]]:
		tape.set_meta(&"record_options", {"flags": flags})
		var again: Quest1Session = _open()
		@warning_ignore("return_value_discarded")
		again.world.loop().replay(tape)
		assert_eq(again.stage.guns.tap, "--gun-cadence=new" not in flags)


func test_default_human_tape_explicitly_names_the_new_profile() -> void:
	_session.world.loop().start_recording()
	var tape: ReplayLog = _session.world.loop().finish_recording()
	var recorded: Array = tape.to_dict().get("flags", [])
	assert_true("--gun-cadence=new" in recorded)


func _prologue() -> PrologueGame:
	var game: PrologueGame = autofree(PrologueGame.new())
	game.embedded = true
	game.with_view = false
	game.boot("7")
	game.checkpoints = PrologueAutosave.new(game)
	game.world.add_system(game.checkpoints)
	return game


func test_prologue_save_restores_its_light_rate_before_reading_input() -> void:
	for old: bool in [true, false]:
		LaunchArgs.parse(["--gun-cadence=old"] if old else [])
		var game: PrologueGame = _prologue()
		game.world.loop().step()
		var body: Dictionary = game.checkpoints.last.to_dict()
		assert_eq(str(body.cadence), "old" if old else "new")
		if old:
			assert_true(body.erase("cadence"))
		var cp: Checkpoint = Checkpoint.from_json(JSON.stringify(body))
		LaunchArgs.parse(["--gun-cadence=new" if old else "--gun-cadence=old"])
		var cold: PrologueGame = _prologue()
		assert_true(cold.checkpoints.restore(cp))
		assert_eq(cold.stage.pilot.physical_semi, not old)
		var pistol: WeaponSpec = cold.stage.pilot.carry._table.weapon(&"pistol")
		assert_eq(pistol.interval_ticks, 15 if old else 24)
		game.release()
		cold.release()
