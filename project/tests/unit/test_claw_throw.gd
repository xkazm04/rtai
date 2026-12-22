extends GutTest
## n44 (--impact-n44): a dead man thrown by the claw knocks the next enemy off balance. The
## simulation throws him and says where; the picture only follows.

const THUG: StringName = &"robot_thug"

var _arena: GauntletCombat
var _melee: PlayerMelee
var _dead: Fighter


func before_each() -> void:
	LaunchArgs.parse(["--stance=on"])
	ClawThrow.set_on(true)
	var events: EventBus = autofree(EventBus.new())
	_arena = GauntletCombat.new(
		CombatTuning.shipped(), events, RngRegistry.new(7).stream(&"combat")
	)
	_arena.run = GauntletRun.new()
	_arena.run.begin_wave({})
	_arena.note_roster(&"gauntlet", [&"patrol_cop"])
	_arena.wave_live = true
	_arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_arena.rivet.pos = Vector2.ZERO
	_arena.rivet.facing = Vector2.RIGHT
	_melee = PlayerMelee.new()
	_dead = _member(&"patrol_cop", Vector2(1.0, 0.0))


func after_each() -> void:
	ClawThrow.set_on(false)
	LaunchArgs.parse()


func _member(kind: StringName, at: Vector2) -> Fighter:
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, at, kind)
	h.exposed = true
	@warning_ignore("return_value_discarded")
	_arena.squad_ai.mind_for(h)
	return h


func _throw() -> ClawThrow:
	ClawThrow.begin(_arena, _dead, _melee)
	_dead.hp = 0.0
	return ClawThrow.of(_arena, _dead)


func _run(ticks: int) -> void:
	for i: int in ticks:
		_arena.tick += 1
		ClawThrow.step_all(_arena, _arena.duel.thrown)


func test_the_man_he_lands_on_stands_still_unhurt_and_the_heavy_do_not_care() -> void:
	var thug: Fighter = _member(THUG, Vector2(3.4, 0.4))
	var tank: Fighter = _member(&"appliance_warden", Vector2(3.0, -0.6))
	var far: Fighter = _member(THUG, Vector2(-4.0, 0.0))
	var hp: float = thug.hp
	var t: ClawThrow = _throw()
	_run(ClawThrow.RELEASE_AT + ClawThrow.FLIGHT - 5)
	assert_eq(_arena.squad_ai.mind_for(thug).stun_until, 0, "nothing before he comes down")
	_run(5)
	assert_true(t.struck.has(thug.id))
	assert_eq(
		_arena.squad_ai.mind_for(thug).stun_until,
		_arena.tick + StanceTable.shipped().foe_hold_ticks
	)
	assert_eq(thug.hp, hp, "no damage")
	assert_false(_arena.duel.stance.has(thug.id), "no stance charged twice")
	assert_true(_arena.areas.shove.moving(thug.id), "shoved off his spot")
	assert_eq(_arena.squad_ai.mind_for(tank).stun_until, 0)
	assert_eq(_arena.squad_ai.mind_for(far).stun_until, 0)
	assert_true(_arena.duel.thrown.is_empty())


func test_he_throws_at_the_one_still_standing_where_he_stands_at_the_release() -> void:
	var kneels: Fighter = _member(THUG, Vector2(2.4, 1.0))
	_arena.duel.stance.enrol(kneels.id, 10.0, 200, 0.0)
	assert_true(_arena.duel.stance.hit(kneels.id, 20.0))
	var stands: Fighter = _member(THUG, Vector2(3.0, -1.0))
	var t: ClawThrow = _throw()
	_run(ClawThrow.RELEASE_AT - 1)
	stands.pos = Vector2(3.4, -2.0)
	_run(1)
	assert_almost_eq(t.to.distance_to(stands.pos), ClawThrow.SHORT_M, 0.01)
	var to: Vector2 = t.to
	stands.pos = Vector2(3.4, 3.0)
	_run(ClawThrow.FLIGHT)
	assert_eq(t.to, to, "in the air he turns for nobody")
	assert_false(t.struck.has(stands.id), "who has walked away is missed")


func test_a_blow_lets_go_early_and_the_picture_reads_the_same_tick() -> void:
	var t: ClawThrow = _throw()
	var rig: CutRig = autofree(CutRig.new())
	var hold: ClawHold = ClawHold.begin(rig, _arena, _melee, Vector2.RIGHT)
	hold.thrown = t
	_run(6)
	assert_true(hold.shown(rig))
	_arena.rivet.hurt_tick = _arena.tick
	_run(1)
	assert_eq(t.released, 7)
	assert_false(hold.shown(rig))
	assert_eq(hold.released, 7)


func test_nothing_is_thrown_with_the_flag_off_or_when_he_lives() -> void:
	ClawThrow.begin(_arena, _dead, _melee)
	_run(1)
	assert_true(_arena.duel.thrown.is_empty(), "he lived")
	ClawThrow.set_on(false)
	assert_null(_throw())
