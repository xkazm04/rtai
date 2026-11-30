extends GutTest
## n34 react 03w: Rivet's spec-less assault rifle round shoves a surviving hostile like the pistol.

var _arena: CombatArena
var _foe: Fighter
var _launch: PackedStringArray = PackedStringArray()


func before_each() -> void:
	var events: EventBus = autofree(EventBus.new())
	var rng: RngRegistry = RngRegistry.new(5)
	_arena = CombatArena.new(CombatTuning.shipped(), events, rng.stream(&"combat"))
	_foe = Fighter.make(Fighter.Kind.GUARD, 9, Vector2(6.0, 0.0), 8.0)
	_foe.archetype = &"patrol_cop"
	_arena.hostiles.append(_foe)
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse(_launch)


## Fires one rifle round at the foe, runs until it lands, then 40 ticks more. Returns the foe's x.
func _shoot_and_settle() -> float:
	_arena.rivet.pos = Vector2(2.0, 0.0)
	var s: Shot = Shot.fire(_arena.rivet, Vector2.RIGHT, _arena.tuning.weapon(&"assault-rifle"))
	_arena.shots.append(s)
	var start: float = _foe.pos.x
	while not _arena.shots.is_empty():
		_arena.tick += 1
		ArenaProjectiles.step_shots(_arena)
	assert_lt(_foe.hp, 8.0, "the round landed and the foe lives")
	assert_true(_foe.alive())
	for i: int in 40:
		_arena.tick += 1
		_arena.areas.step(_arena)
		_arena.areas.shove.step(_foe)
	return _foe.pos.x - start


func test_a_rifle_round_on_a_survivor_moves_him_like_the_pistol() -> void:
	var moved: float = _shoot_and_settle()
	assert_almost_eq(moved, 0.2, 0.03, "the pistol's 0.20 m")
	assert_not_null(_arena.areas)
	assert_gt(_arena.areas.effect(_foe).hold_look_until, 0, "and the 6-tick hold")


func test_the_hold_is_the_light_class_six_ticks() -> void:
	@warning_ignore("return_value_discarded")
	_shoot_and_settle()
	var spec: WeaponSpec = BareShove.spec(&"assault-rifle")
	assert_eq(spec.hit_class, &"light")
	assert_eq(spec.knockback_mps, 0.0)
	assert_eq(HitFeel.shipped().stagger_ticks(&"light"), 6)


func test_a_killing_round_does_not_shove_the_dead() -> void:
	_foe.hp = 0.5
	_arena.rivet.pos = Vector2(2.0, 0.0)
	_arena.shots.append(
		Shot.fire(_arena.rivet, Vector2.RIGHT, _arena.tuning.weapon(&"assault-rifle"))
	)
	while not _arena.shots.is_empty():
		_arena.tick += 1
		ArenaProjectiles.step_shots(_arena)
	assert_false(_foe.alive())
	assert_null(_arena.areas, "no area model was made for a kill")


func test_rifle_shove_off_leaves_the_foe_where_he_stood() -> void:
	LaunchArgs.parse(["--rifle-shove=off"])
	_arena.rivet.pos = Vector2(2.0, 0.0)
	_arena.shots.append(
		Shot.fire(_arena.rivet, Vector2.RIGHT, _arena.tuning.weapon(&"assault-rifle"))
	)
	while not _arena.shots.is_empty():
		_arena.tick += 1
		ArenaProjectiles.step_shots(_arena)
	assert_lt(_foe.hp, 8.0)
	assert_null(_arena.areas)


func test_a_hostile_round_never_shoves_anyone() -> void:
	var s: Shot = Shot.fire(_foe, Vector2.LEFT, _arena.tuning.weapon(&"assault-rifle"))
	_arena.rivet.pos = Vector2(2.0, 0.0)
	_arena.shots.append(s)
	var rivet_x: float = _arena.rivet.pos.x
	while not _arena.shots.is_empty():
		_arena.tick += 1
		ArenaProjectiles.step_shots(_arena)
	assert_null(_arena.areas)
	assert_eq(_arena.rivet.pos.x, rivet_x)
