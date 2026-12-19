extends GutTest
## Match two moving approaches, one staged on a lane and one from regular wave spawns.
## Read the buttons up to the actual press. Later inputs may track changed positions.

const Take = preload("res://dev/soul_relay/relay_take.gd")
const Wave = preload("res://dev/soul_relay/relay_wave.gd")

var _actions: Array[StringName]


class Outcome:
	var bend: int
	var cuts: PackedInt32Array
	var buttons: String
	var locked: bool
	var hash: String

	func _init(session: GauntletSession, through: String, reserved: bool = false) -> void:
		var chain: KerfChain = session.pilot.ghosts.deploy.dump.kerf.chain
		bend = chain.bent_index
		cuts = chain.cut_ticks.duplicate()
		buttons = through
		locked = reserved
		hash = session.world.loop().state_hash()

	func summary() -> Array:
		return [bend, cuts, buttons, locked, hash]


func before_all() -> void:
	_actions = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)
	LaunchArgs.parse()


func _file(mode: String, short: bool) -> Outcome:
	LaunchArgs.parse(["--n41=on", "--relay-n41=" + mode])
	var entry: Take = Take.new()
	entry._open(3, "file-short" if short else "file")
	var session: GauntletSession = entry.session
	_clear_start(session.stage.arena)
	var chain: KerfChain = session.pilot.ghosts.deploy.dump.kerf.chain
	var locked: bool = false
	for i: int in entry.hand.press + 30:
		session.step()
		if session.stage.tick == entry.hand.press:
			locked = chain.relay.reserved
	var result: Outcome = Outcome.new(
		session, JSON.stringify(entry.hand.controls_log).sha256_text(), locked
	)
	entry._close()
	entry.free()
	return result


func _clear_start(arena: CombatArena) -> void:
	var all: Array[Fighter] = [arena.rivet]
	all.append_array(arena.hostiles)
	for foe: Fighter in all:
		for box: Rect2 in arena.walls.boxes:
			assert_false(box.grow(foe.radius_m).has_point(foe.pos))
		for other: Fighter in all:
			if other.id < foe.id:
				assert_gte(foe.pos.distance_to(other.pos), foe.radius_m + other.radius_m)


func test_moving_file_turns_and_the_short_press_stays_straight() -> void:
	var aimed: Outcome = _file("on", false)
	assert_eq(aimed.summary(), _file("on", false).summary())
	var control: Outcome = _file("off", false)
	var short: Outcome = _file("on", true)
	assert_eq(aimed.bend, 2)
	assert_eq(aimed.cuts, PackedInt32Array([148, 155, 162]))
	assert_true(aimed.locked)
	assert_eq(control.bend, -1)
	assert_eq(short.bend, -1)
	assert_false(short.locked)
	assert_eq(control.cuts, PackedInt32Array([148, 155]))
	assert_eq(short.cuts, control.cuts)
	assert_eq(control.buttons, aimed.buttons)
	assert_ne(short.buttons, aimed.buttons)


func _wave(mode: String, short: bool) -> Outcome:
	LaunchArgs.parse(["--n41=on", "--relay-n41=" + mode])
	var entry: Wave = Wave.new()
	entry._open(19, short)
	var session: GauntletSession = entry.session
	var ghost: GhostDeploy = session.pilot.ghosts.deploy
	var chain: KerfChain = ghost.dump.kerf.chain
	var sampled: String = ""
	for i: int in 380:
		entry._step()
		if session.stage.tick == entry.wheel.press:
			sampled = JSON.stringify(entry.wheel.tape).sha256_text()
			if mode == "on" and not short:
				assert_true(chain.relay.reserved)
				assert_eq(ghost.cooldowns[&"ohm"], 332)
				assert_eq(ghost.cooldowns[&"kerf"], 600)
	assert_eq(entry.run.wave, 6)
	assert_eq(entry.wheel.call_tick, 205)
	assert_eq(entry.wheel.press, 353)
	var result: Outcome = Outcome.new(session, sampled)
	entry._close()
	entry.free()
	return result


func test_wave_six_needs_the_corner_for_the_last_cut_to_turn() -> void:
	var aimed: Outcome = _wave("on", false)
	assert_eq(aimed.summary(), _wave("on", false).summary())
	var control: Outcome = _wave("off", false)
	var short: Outcome = _wave("on", true)
	assert_eq(aimed.bend, 3)
	assert_eq(aimed.cuts, PackedInt32Array([365, 372, 379]))
	assert_eq(control.bend, -1)
	assert_eq(short.bend, -1)
	assert_eq(control.buttons, aimed.buttons)
	assert_ne(short.buttons, aimed.buttons)


func test_progress_starts_before_any_waves_with_the_expert_on_the_wheel() -> void:
	LaunchArgs.parse(["--n41=on"])
	var entry: Wave = Wave.new()
	entry._open(13, false, true)
	for i: int in 8:
		entry._step()
	assert_eq(entry.run.wave, 0)
	assert_eq(entry.run.loadout.size(), 4)
	assert_true(entry.wheel.bot is GauntletTestPlayer)
	assert_eq(entry.wheel.tape.size(), 8)
	assert_eq(entry.wheel.call_tick, -1)
	entry._close()
	entry.free()


func test_closing_either_driver_releases_an_arena_bound_to_view_effects() -> void:
	LaunchArgs.parse(["--n41=on"])
	var entry: Take = Take.new()
	entry._open(3, "file")
	var file: WeakRef = _bind_effect(entry.session.stage.arena)
	var road: WeakRef = _bind_sky(entry.session.street)
	entry._close()
	entry.free()
	assert_true(file.get_ref() == null)
	assert_true(road.get_ref() == null)
	var wave: Wave = Wave.new()
	wave._open(19, false)
	var numbered: WeakRef = _bind_effect(wave.session.stage.arena)
	wave._close()
	wave.free()
	assert_true(numbered.get_ref() == null)


func _bind_effect(arena: CombatArena) -> WeakRef:
	# A view callback that captures its arena forms a reference cycle.
	@warning_ignore("return_value_discarded")
	arena.struck.connect(
		func(_foe: Fighter, _dir: Vector2, _lethal: bool, _weapon: StringName) -> void:
			arena.set_meta(&"hit", true)
	)
	return weakref(arena)


func _bind_sky(road: GauntletStreet) -> WeakRef:
	@warning_ignore("return_value_discarded")
	road.window_changed.connect(func() -> void: road.set_meta(&"block", road.index))
	return weakref(road)
