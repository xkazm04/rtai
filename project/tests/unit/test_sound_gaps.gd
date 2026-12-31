extends GutTest
## n45 (--sound-gaps-n45): the moments that were mute play a cue that exists; a round says what it
## struck; a boss's own audio hears from where Rivet stands; the city speaks once, not twice.

var _ids: Array[StringName] = []


func _record(id: StringName, _at: Vector2, _tick: int) -> bool:
	_ids.append(id)
	return true


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	return CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))


func _gaps(arena: CombatArena) -> SoundGaps:
	_ids.clear()
	return SoundGaps.make(arena, AudioTables.shipped().gaps, _record)


func _round(weapon: StringName) -> Shot:
	var s: Shot = Shot.new()
	s.weapon = weapon
	return s


func _with_flag(on: bool) -> void:
	LaunchArgs.parse(PackedStringArray(["--sound-gaps-n45=%s" % ("on" if on else "off")]))


func after_each() -> void:
	LaunchArgs.parse()


func test_every_moment_names_a_cue_that_exists() -> void:
	var t: AudioTables = AudioTables.shipped()
	assert_gt(t.gaps.size(), 5)
	for moment: StringName in t.gaps:
		assert_not_null(t.cue(t.gaps[moment]), "%s -> %s" % [moment, t.gaps[moment]])


func test_rivet_hit_is_heard_once_a_blow_and_not_every_tick_of_a_fire() -> void:
	var arena: CombatArena = _arena()
	var g: SoundGaps = _gaps(arena)
	for t: int in SoundGaps.HURT_GAP_TICKS + 1:
		arena.tick = t
		arena.damage(arena.rivet, 0.1, 9, &"pistol")
	assert_not_null(g)
	assert_eq(_ids, [&"player_hit", &"player_hit"] as Array[StringName])


func test_a_round_says_what_it_struck() -> void:
	var arena: CombatArena = _arena()
	var g: SoundGaps = _gaps(arena)
	var man: Fighter = Fighter.make(Fighter.Kind.GUARD, 7, Vector2.ONE, 3.0)
	var robot: Fighter = Fighter.make(Fighter.Kind.GUARD, 8, Vector2.ONE, 3.0)
	robot.machine = true
	arena.struck.emit(man, Vector2.RIGHT, false, &"pistol")
	arena.struck.emit(robot, Vector2.RIGHT, false, &"pistol")
	arena.struck.emit(arena.rivet, Vector2.RIGHT, false, &"rifle")
	assert_eq(g.round_end(_round(&"pistol")), &"hit_flesh")
	assert_eq(g.round_end(_round(&"pistol")), &"hit_metal")
	assert_eq(g.round_end(_round(&"rifle")), &"", "his own hit sounds, not the wall")
	assert_eq(g.round_end(_round(&"pistol")), &"projectile_end", "a wall")


func test_a_batted_round_and_a_shield_ring() -> void:
	var arena: CombatArena = _arena()
	var g: SoundGaps = _gaps(arena)
	arena.deflected.emit(Vector2.ZERO, Vector2.LEFT)
	MeleeContact.blocks(arena).landed.emit(arena.rivet, &"claw")
	assert_not_null(g)
	assert_eq(_ids, [&"hit_metal", &"hit_metal"] as Array[StringName])


func _pair() -> Array[AudioService]:
	var host: AudioService = AudioService.new(AudioTables.shipped(), 7)
	host.listener_fn = func() -> Vector2: return Vector2(200.0, 100.0)
	var guest: AudioService = AudioService.new(AudioTables.shipped(), 8)
	add_child_autofree(host)
	add_child_autofree(guest)  # last in: it takes the window's ear
	host._process(0.0)
	return [host, guest]


func test_a_boss_is_heard_from_where_rivet_stands() -> void:
	_with_flag(true)
	var two: Array[AudioService] = _pair()
	assert_true(two[1].cue(&"kronk_slam", Vector2(204.0, 100.0), 10), "4 m from Rivet")
	assert_eq(two[1].listener_m, Vector2(200.0, 100.0))
	var ear: AudioListener2D = get_viewport().get_audio_listener_2d()
	assert_eq(ear.get_parent(), two[0], "the window hears with Rivet's ear")


func test_off_a_boss_far_from_the_corner_stays_mute() -> void:
	_with_flag(false)
	var two: Array[AudioService] = _pair()
	assert_false(two[1].cue(&"kronk_slam", Vector2(204.0, 100.0), 10))


func test_a_long_skid_sounds_once() -> void:
	_with_flag(true)
	var guest: AudioService = _pair()[1]
	for t: int in 90:
		@warning_ignore("return_value_discarded")
		guest.cue(&"tyre_screech", Vector2(200.0, 100.0), t)
	assert_eq(guest.played, {&"tyre_screech": 1} as Dictionary[StringName, int])
	assert_true(guest.cue(&"tyre_screech", Vector2(200.0, 100.0), 200), "the next skid")


func test_the_fight_leaves_the_bus_to_the_city() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var host: AudioService = _pair()[0]
	var hooks: StageHooks = StageHooks.new()
	add_child_autofree(hooks)
	hooks.rivet_id = 1
	hooks.attach(host, bus, func() -> int: return 5, func() -> Vector2: return Vector2.ZERO)
	hooks.leave_to_city(bus)
	bus.vehicle_entered.emit(3)
	bus.wanted_changed.emit(2)
	assert_false(host.loops.is_on(&"engine_loop"))
	assert_false(host.loops.is_on(&"siren_loop"))
	bus.actor_killed.emit(1, 2, &"shot")
	assert_true(hooks.kill_pending, "his kills stay the fight's")


func test_getting_in_and_out_of_a_car_slams_its_door() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var heard: Array[StringName] = []
	var play: Callable = func(id: StringName) -> void: heard.append(id)
	_with_flag(false)
	SoundGaps.doors(bus, play, AudioTables.shipped().gaps)
	bus.vehicle_entered.emit(3)
	assert_eq(heard.size(), 0, "off: as before")
	_with_flag(true)
	SoundGaps.doors(bus, play, AudioTables.shipped().gaps)
	bus.vehicle_entered.emit(3)
	bus.vehicle_exited.emit(3)
	assert_eq(heard, [&"hit_metal", &"hit_metal"] as Array[StringName])


func test_a_menu_press_and_the_way_back_are_heard() -> void:
	_with_flag(true)
	var stack: MenuStack = MenuStack.new()
	add_child_autofree(stack)
	var page: MenuPage = MenuPage.new(&"probe")
	var button: Button = page.add_button("x", func() -> void: pass)
	stack.push(page)
	var sound: MenuSound = null
	for n: Node in stack.get_children():
		sound = n as MenuSound if n is MenuSound else sound
	assert_not_null(sound)
	button.pressed.emit()
	assert_eq(sound.played, {&"ui_click": 1} as Dictionary[StringName, int])
	await get_tree().process_frame
	stack.pop()
	assert_eq(sound.played.size(), 2, "the way back too")
