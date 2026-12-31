extends GutTest
## n45 (--in-picture-n45): nobody starts a blow or a shot from where the player cannot see him. The
## sim's rectangle is the camera's, the squad gives no turn to who stands outside and he comes in,
## and the street's officers hold their fire until they are in it.

const ON: String = "--in-picture-n45=on"
const OFF: String = "--in-picture-n45=off"
const TICK: float = SimClock.TICK_DT
const PROLOGUE: PackedScene = preload("res://boot/prologue/prologue.tscn")

var _arena: CombatArena


func after_each() -> void:
	LaunchArgs.parse()


func _open(flag: String) -> void:
	LaunchArgs.parse([flag])
	_arena = CombatArena.new(CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"combat"))
	_arena.guard_map = GuardRouteMap.new(Rect2(-40, -40, 80, 80), [], null, 0.45)
	_arena.squad_ai = SquadInPicture.squad(_arena.guard_map)
	_arena.rivet.hp = 100000.0
	_arena.rivet.max_hp = 100000.0


func _man(id: StringName, at: Vector2) -> Fighter:
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, at, id)
	h.pos = at
	h.facing = at.direction_to(_arena.rivet.pos)
	return h


## Ten seconds of one man at `at`: where each tell or burst of his began, from Rivet.
func _starts(flag: String, id: StringName, at: Vector2) -> Array[Vector2]:
	_open(flag)
	var h: Fighter = _man(id, at)
	var out: Array[Vector2] = []
	var was: bool = false
	for i: int in 600:
		_arena.step(_arena.tick + 1)
		var busy: bool = h.tell_left > 0 or h.burst_left > 0
		if busy and not was:
			out.append(h.pos - _arena.rivet.pos)
		was = busy
	return out


func _outside(starts: Array[Vector2]) -> int:
	var shown: Rect2 = InPicture.new().foot
	return starts.filter(func(off: Vector2) -> bool: return not shown.has_point(off)).size()


func test_the_numbers_are_the_cameras() -> void:
	var view: ViewPitch = ViewPitch.of("combo")
	assert_almost_eq(InPicture.PLAY_K, sin(deg_to_rad(view.play_pitch)), 0.0001)
	assert_almost_eq(InPicture.BOSS_K, sin(deg_to_rad(view.boss_pitch)), 0.0001)
	var ppm: float = CameraRig.new().modes[&"on_foot"]["ppm"]
	assert_eq(InPicture.PPM, ppm)


func test_a_gunman_north_of_him_starts_only_in_the_picture() -> void:
	for id: StringName in [&"patrol_cop", &"swat", &"rocket_trooper"]:
		var before: Array[Vector2] = _starts(OFF, id, Vector2(0, -19))
		assert_gt(_outside(before), 0, "%s: the fault this mends" % id)
		var now: Array[Vector2] = _starts(ON, id, Vector2(0, -19))
		assert_gt(now.size(), 0, "%s still fights" % id)
		assert_eq(_outside(now), 0, "%s: never from outside" % id)


func test_a_tell_begun_in_the_picture_may_end_outside() -> void:
	_open(ON)
	var h: Fighter = _man(&"patrol_cop", Vector2(0, -19))
	var mind: SquadMind = _arena.squad_ai.mind_for(h)
	_arena.step(1)
	var shown: SquadInPicture = _arena.squad_ai.pit.shown
	assert_true(shown.waits(mind, h, _arena))
	h.burst_left = 2
	assert_true(shown.waits(mind, h, _arena), "a burst cut short is not under way")
	mind.agent.token = true
	assert_false(shown.waits(mind, h, _arena))


func test_who_circles_keeps_to_the_part_that_is_seen() -> void:
	_open(ON)
	var mind: SquadMind = _arena.squad_ai.mind_for(_man(&"patrol_cop", Vector2(0, -11.4)))
	_arena.step(1)
	var shown: SquadInPicture = _arena.squad_ai.pit.shown
	mind.strafing = true
	mind.agent.sees = true
	mind.agent.pos = Vector2(0, -11.4)
	var way: Vector2 = shown.steer(mind, Vector2(2, -2), _arena.squad_ai.pit)
	assert_eq(way.x, 2.0, "along the edge as he likes")
	assert_gt(way.y, 0.0, "but back in")
	mind.agent.pos = Vector2(0, -6)
	assert_eq(shown.steer(mind, Vector2(2, -2), _arena.squad_ai.pit), Vector2(2, -2))


func test_a_street_has_no_such_rule() -> void:
	_open(ON)
	_arena.guard_map = GuardRouteMap.new(Rect2(-40, -6, 80, 12), [], null, 0.45)
	_arena.squad_ai = SquadInPicture.squad(_arena.guard_map)
	@warning_ignore("return_value_discarded")
	_man(&"patrol_cop", Vector2(20, 0))
	_arena.step(1)
	assert_null(_arena.squad_ai.pit.shown)


func test_a_boss_picks_once_he_is_seen() -> void:
	assert_false(InPicture.shows_boss(Vector2(-32, 0), 4.0), "King's car across the yard")
	assert_true(InPicture.shows_boss(Vector2(-20, 0), 4.0))
	assert_false(InPicture.shows_boss(Vector2(0, -15), 4.0))
	assert_true(InPicture.shows_boss(Vector2(0, -12), 4.0))


## Rounds an officer 13 m north of Rivet fires while he may not come nearer, and after.
func test_a_street_officer_fires_only_from_inside() -> void:
	var cops: CitySimRef = CitySimRef.new()
	cops.init(1)
	var s: CitySimCops = cops._people._cops
	assert_true(s._shown(0.0, -19.0), "init: no rule")
	var r: Rect2 = InPicture.new().foot
	cops.set_shown(r.position.x, r.position.y, r.end.x, r.end.y)
	assert_false(s._shown(0.0, -13.0))
	assert_true(s._shown(0.0, -11.0))
	assert_true(s._shown(-20.0, 0.0))
	cops.init(1)
	assert_true(s._shown(0.0, -19.0))


func test_in_a_car_the_ground_grows_and_leads() -> void:
	LaunchArgs.parse(["--cars-n39=on"])
	var city: CityPicture = CityPicture.new()
	var foot: Rect2 = city.shown(Vector2.ZERO, false)
	assert_eq(foot, InPicture.new().foot)
	var at: Vector2 = Vector2.ZERO
	var r: Rect2 = foot
	for i: int in 600:
		at += Vector2(28.0 * TICK, 0.0)
		r = city.shown(at, true)
	assert_almost_eq(r.get_center().x, 9.8, 0.2, "0.35 m ahead for each m/s")
	assert_almost_eq(r.size.x, 711.0 * 2.0 / 26.0 - 0.8, 0.2, "26 px/m at 28 m/s")


## The arenas have the rule; the prologue keeps the squad it was measured with.
func test_the_prologue_is_left_alone() -> void:
	var guard: TestStateGuard = TestStateGuard.snapshot(get_tree())
	LaunchArgs.parse([ON])
	var session: ArenaSession = ArenaSession.open(Events, Data, 1)
	assert_not_null(session.stage.arena.squad_ai.in_picture, "an arena")
	session.close()
	var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -40, 80, 80), [], null, 0.45)
	assert_not_null(GauntletStreet.StreetSquad.new(map).in_picture, "survival, the gauntlet")
	assert_not_null(SquadInPicture.squad(map).in_picture, "the free city")
	var game: PrologueGame = PROLOGUE.instantiate() as PrologueGame
	add_child(game)
	game.boot()
	assert_true(game.stage.arena.squad_ai is PrologueSquad)
	assert_null(game.stage.arena.squad_ai.in_picture)
	game.release()
	game.free()
	guard.restore(get_tree())


func test_off_nobody_asks() -> void:
	_open(OFF)
	assert_null(_arena.squad_ai.pit.shown)
	assert_null(CityPicture.shipped())
	LaunchArgs.parse()
	assert_false(LaunchArgs.on(InPicture.FLAG))
