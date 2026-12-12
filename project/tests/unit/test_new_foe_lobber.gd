extends GutTest
## n39 foes: the lobber's arc over cover, the ways out of the burst, and its swat.

const ID: StringName = NewFoes.LOBBER

var arena: CombatArena
var guard: PlayerGuard
var foe: Fighter
var row: NewFoeTable.Row = NewFoeTable.shipped().row(ID)
var now: int


func before_each() -> void:
	_open(false, [])


func _open(stance: bool, boxes: Array[Rect2]) -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false) if stance else null
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), boxes, null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	guard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)
	foe = arena.squad_ai.spawn_member(arena, Vector2.ZERO, ID)
	foe.pos = Vector2.ZERO
	foe.facing = Vector2.RIGHT
	arena.rivet.pos = Vector2(9, 0)
	arena.rivet.facing = Vector2.LEFT
	now = 0


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	arena.step(now)


func _brain() -> LobberBrain:
	return NewFoes.brain_for(arena, foe) as LobberBrain


func _until(phase: int, limit: int = 600) -> void:
	for i: int in limit:
		_tick()
		if _brain().phase == phase:
			return
	fail_test("never reached phase %d" % phase)


## Steps to the tick the canister leaves the scoop.
func _to_release() -> void:
	_until(LobberBrain.P_WIND)
	_until(NewFoeBrain.P_RECOVER, row.ticks("windup_s") + 2)


func test_the_arm_is_the_tell_and_the_canister_bursts_on_a_rivet_who_stays() -> void:
	_until(LobberBrain.P_WIND)
	assert_eq(_brain().pose, NewFoeBrain.TELL_A)
	assert_eq(foe.swing_left, row.ticks("windup_s"))
	var plant: Vector2 = foe.pos
	for i: int in row.ticks("windup_s") - 1:
		_tick()
		assert_eq(foe.pos, plant, "planted through the wind-up")
		assert_lt(_brain().shell_lands, 0, "nothing in the air during the tell")
	_until(NewFoeBrain.P_RECOVER, 4)
	assert_eq(_brain().shell_lands - _brain().shell_began, row.ticks("flight_s"))
	assert_almost_eq(_brain().shell_to.x, 9.0, 0.01, "aimed at where he stood")
	var hp: float = arena.rivet.hp
	for i: int in row.ticks("flight_s") - 1:
		_tick()
		assert_eq(arena.rivet.hp, hp, "the flight is his time to leave")
	_tick()
	assert_lt(arena.rivet.hp, hp, "the burst")
	assert_lt(_brain().shell_lands, 0)


func test_leaving_the_spot_after_the_release_is_the_answer() -> void:
	_to_release()
	var hp: float = arena.rivet.hp
	arena.rivet.pos += Vector2(0, 4.0)
	for i: int in row.ticks("flight_s") + 2:
		_tick()
	assert_eq(arena.rivet.hp, hp)


func test_a_step_before_the_lock_is_followed() -> void:
	_until(LobberBrain.P_WIND)
	arena.rivet.pos = Vector2(8, 3)
	_until(NewFoeBrain.P_RECOVER, row.ticks("windup_s") + 2)
	assert_almost_eq(_brain().shell_to.y, 3.0, 0.01, "the landing point follows him until the lock")


func test_it_lobs_over_cover_with_no_line_of_sight() -> void:
	_open(false, [Rect2(4, -3, 1, 6)])
	assert_false(arena.guard_map.sight_line(foe.pos, arena.rivet.pos))
	var hp: float = arena.rivet.hp
	_until(LobberBrain.P_WIND)
	for i: int in row.ticks("windup_s") + row.ticks("flight_s") + 2:
		_tick()
	assert_lt(arena.rivet.hp, hp, "cover is no answer to an arc")


func test_roll_frames_pass_the_burst_and_a_held_guard_does_not() -> void:
	_to_release()
	var hp: float = arena.rivet.hp
	arena.rivet.exposed = false
	for i: int in row.ticks("flight_s") + 1:
		_tick()
	assert_eq(arena.rivet.hp, hp, "rolled through")
	_open(false, [])
	_to_release()
	hp = arena.rivet.hp
	for i: int in row.ticks("flight_s") + 1:
		_tick(true)
	assert_lt(arena.rivet.hp, hp, "a guard does not stop a blast")
	assert_eq(guard.melee_blocks, 0)


func test_a_timed_parry_bats_the_canister_back_onto_the_lobber() -> void:
	_open(true, [])
	_to_release()
	var hp: float = arena.rivet.hp
	var foe_hp: float = foe.hp
	for i: int in row.ticks("flight_s") + 1:
		_tick(_brain().shell_lands - now <= 3)
		if _brain().shell_back:
			break
	assert_true(_brain().shell_back, "sent back")
	assert_eq(arena.rivet.hp, hp)
	for i: int in row.ticks("bat_back_s") + 1:
		_tick()
	assert_almost_eq(foe.hp, foe_hp - row.num("bat_damage"), 0.001, "its own canister")
	assert_eq(_brain().phase, NewFoeBrain.P_STAGGER)
	assert_eq(_brain().until - _brain().began, row.ticks("parry_stagger_s"))


func test_a_rush_is_swatted_away() -> void:
	arena.rivet.pos = Vector2(1.9, 0)
	_until(LobberBrain.P_SWAT)
	assert_eq(_brain().pose, NewFoeBrain.TELL_B)
	var hp: float = arena.rivet.hp
	_until(NewFoeBrain.P_RECOVER, row.ticks("swat_tell_s") + 2)
	assert_lt(arena.rivet.hp, hp)
	assert_gt(arena.rivet.pos.x, 1.9 + 1.5, "knocked out of reach")


func test_standing_still_brings_the_next_lob_sooner() -> void:
	var mind: SquadMind = arena.squad_ai.mind_for(foe)
	var brain: LobberBrain = NewFoes.brain_of(mind) as LobberBrain
	brain.cooldown_until = 1000
	brain._still = 0
	assert_eq(brain._ready_at(mind.agent), 1000)
	brain._still = row.ticks("camp_s")
	var saved: int = roundi(
		mind.agent.arch.weapon.cooldown_ticks * (1.0 - row.num("camp_cooldown_k"))
	)
	assert_eq(brain._ready_at(mind.agent), 1000 - saved)
	assert_gt(saved, 60, "a wait a player can feel")


func test_a_straight_walk_is_led_and_a_turn_after_the_lock_is_not() -> void:
	_until(LobberBrain.P_WIND)
	var walk: Vector2 = Vector2(0, 3.0) * SimClock.TICK_DT
	for i: int in row.ticks("windup_s") + 1:
		arena.rivet.pos += walk
		_tick()
		if _brain().shell_lands >= 0:
			break
	var ahead: float = _brain().shell_to.y - arena.rivet.pos.y
	assert_gt(ahead, 0.5, "the canister is aimed ahead of a walking Rivet")
	var hp: float = arena.rivet.hp
	for i: int in row.ticks("flight_s") + 1:
		arena.rivet.pos += walk
		_tick()
	assert_lt(arena.rivet.hp, hp, "a straight walk is caught by the edge of the burst")
	_open(false, [])
	_until(LobberBrain.P_WIND)
	for i: int in row.ticks("windup_s") + 1:
		arena.rivet.pos += walk
		_tick()
		if _brain().shell_lands >= 0:
			break
	hp = arena.rivet.hp
	for i: int in row.ticks("flight_s") + 1:
		arena.rivet.pos -= walk
		_tick()
	assert_eq(arena.rivet.hp, hp, "turning back after the lock walks out of it")
