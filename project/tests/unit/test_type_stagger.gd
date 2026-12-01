extends GutTest
## n35 types T3: an effective typed hit holds a robot briefly; resisted and plain hits do not;
## the next stagger waits the robot's whole attack tell (robots stay dangerous).

var arena: CombatArena
var squad: ArenaSquad


func before_each() -> void:
	DamageResist.mode = &"on"
	var rng: RandomNumberGenerator = RngRegistry.new(9).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	arena.tick = 100


func after_each() -> void:
	DamageResist.mode = &""


func _foe(kind: StringName) -> Fighter:
	var f: Fighter = squad.spawn_member(arena, Vector2.ZERO, kind)
	f.brain_owned = true
	f.facing = Vector2.RIGHT
	arena.hit_dir = Vector2.RIGHT
	return f


func _stun(f: Fighter) -> int:
	var fx: FighterFx = arena.areas.effect(f) if arena.areas != null else null
	return fx.stun_ticks if fx != null else 0


func test_an_effective_hit_holds_a_thug_once_per_tell() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	assert_true(TypeStagger.after_hit(arena, thug, &"chainsaw"))
	assert_eq(_stun(thug), TypeStagger.STAGGER_TICKS)
	assert_eq(arena.areas.effect(thug).hold_look_until, 100 + TypeStagger.STAGGER_TICKS)
	var tell: int = squad.pit.roster.archetype(&"robot_thug").telegraph_ticks
	assert_eq(tell, 48)
	var next: int = thug.get_meta(TypeStagger.NEXT)
	assert_eq(next, 100 + 12 + 48 + 18)
	arena.areas.effect(thug).stun_ticks = 0
	arena.tick = 100 + 12 + 48 + 17
	assert_false(TypeStagger.after_hit(arena, thug, &"chainsaw"))
	arena.tick += 1
	assert_true(TypeStagger.after_hit(arena, thug, &"chainsaw"))


func test_plain_resisted_off_and_humans_do_not_stagger() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	assert_false(TypeStagger.after_hit(arena, thug, &"katana"))  # slash (no row: 1.0)
	assert_false(TypeStagger.after_hit(arena, thug, &"pistol"))  # pierce 0.85
	assert_false(TypeStagger.after_hit(arena, thug, &"kerf_slice"))  # untyped
	var cop: Fighter = _foe(&"patrol_cop")
	assert_false(TypeStagger.after_hit(arena, cop, &"chainsaw"))
	DamageResist.mode = &"off"
	assert_false(TypeStagger.after_hit(arena, thug, &"chainsaw"))
	assert_eq(_stun(thug), 0)


func test_an_electric_stun_keeps_its_look() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	PlayerShock.stun_on(PlayerShock.areas_of(arena), thug, 90)
	assert_false(TypeStagger.after_hit(arena, thug, &"chainsaw"))
	assert_eq(_stun(thug), 90)
	assert_eq(arena.areas.effect(thug).hold_look_until, -1)


func test_the_war_machine_is_held_by_its_mind() -> void:
	var war: Fighter = _foe(&"war_machine")
	assert_true(TypeStagger.after_hit(arena, war, &"rocket_launcher"))  # blast 2.0
	assert_eq(squad.mind_for(war).stun_until, 100 + TypeStagger.STAGGER_TICKS)


func test_a_dead_robot_is_not_held() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	thug.hp = 0.0
	assert_false(TypeStagger.after_hit(arena, thug, &"chainsaw"))


func test_read_names_the_ping_and_the_bite() -> void:
	var sentry: Fighter = _foe(&"sentry_turret")
	var thug: Fighter = _foe(&"robot_thug")
	assert_eq(TypeStagger.read(sentry, &"pistol"), -1)  # pierce 0.5
	assert_eq(TypeStagger.read(thug, &"chainsaw"), 1)  # rend 3.0
	assert_eq(TypeStagger.read(thug, &"katana"), 0)  # slash (no row: 1.0)
	assert_eq(TypeStagger.read(thug, &"pistol"), 0)  # pierce 0.85
	assert_eq(TypeStagger.read(thug, &"no_gun"), 0)
	assert_eq(TypeStagger.read(sentry, &"dent_blast"), 0)  # a ghost move is never resisted
	assert_eq(TypeStagger.read(sentry, &"rocket_launcher"), 1)  # blast 2.0
	DamageResist.mode = &"off"
	assert_eq(TypeStagger.read(sentry, &"pistol"), 0)


func test_only_squad_robots_stagger_even_with_a_weak_human_row() -> void:
	var loose: Fighter = Fighter.make(Fighter.Kind.GUARD, 77, Vector2(3, 0), 6.0)
	loose.archetype = &"robot_thug"
	arena.hostiles.append(loose)
	assert_false(TypeStagger.after_hit(arena, loose, &"chainsaw"))  # not a squad member
	var rows: Dictionary[StringName, DamageResist.Row] = DamageResist._rows.duplicate()
	var weak: DamageResist.Row = DamageResist.Row.new()
	weak.resist[DamageTypes.REND] = 3.0
	DamageResist._rows[&"patrol_cop"] = weak
	var cop: Fighter = _foe(&"patrol_cop")
	cop.hp = 5.0
	assert_false(TypeStagger.after_hit(arena, cop, &"chainsaw"))  # a human body never staggers
	DamageResist._rows = rows


func test_k_exactly_one_and_a_half_staggers() -> void:
	var thug: Fighter = _foe(&"robot_thug")
	assert_true(TypeStagger.after_hit(arena, thug, &"rocket_launcher"))  # blast 1.5
