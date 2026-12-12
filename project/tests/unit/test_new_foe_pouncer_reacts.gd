extends GutTest
## n39 foes: what the pouncer does about Rivet: walls, shots (provoked leap, hop), a rush, a stun.

const ID: StringName = NewFoes.POUNCER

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
	arena.rivet.pos = Vector2(6, 0)
	arena.rivet.facing = Vector2.LEFT
	now = 0


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	arena.step(now)


func _brain() -> PouncerBrain:
	return NewFoes.brain_for(arena, foe) as PouncerBrain


func _until(phase: int, limit: int = 600) -> void:
	for i: int in limit:
		_tick()
		if _brain().phase == phase:
			return
	fail_test("never reached phase %d" % phase)


## Steps through the crouch into the first tick of the leap.
func _to_leap() -> void:
	_until(PouncerBrain.P_CROUCH)
	_until(PouncerBrain.P_LEAP, row.ticks("crouch_s") + 2)


func test_a_wall_stops_the_leap_short() -> void:
	_open(false, [Rect2(2.5, -3, 1, 6)])
	arena.rivet.pos = Vector2(6, 0)
	var brain: PouncerBrain = NewFoes.brain_of(arena.squad_ai.mind_for(foe)) as PouncerBrain
	brain.aim = Vector2.RIGHT
	brain.leap_left_m = 7.0
	brain.begin(PouncerBrain.P_LEAP, 0, 30)
	for i: int in 40:
		now += 1
		arena.tick = now
		var mind: SquadMind = arena.squad_ai.mind_for(foe)
		assert_null(NewFoes.step(mind, foe, arena, arena.guard_map))
	assert_lt(foe.pos.x, 2.5, "the wall ends the leap")
	assert_eq(brain.phase, NewFoeBrain.P_RECOVER)


func test_a_hit_while_it_circles_provokes_the_leap_with_no_token() -> void:
	var mind: SquadMind = arena.squad_ai.mind_for(foe)
	var brain: PouncerBrain = NewFoes.brain_of(mind) as PouncerBrain
	mind.agent.sees = true
	for i: int in 30:
		now += 1
		arena.tick = now
		mind.agent.token = false
		assert_null(NewFoes.step(mind, foe, arena, arena.guard_map), "they fire no round")
	assert_eq(brain.phase, NewFoeBrain.P_STALK, "no token, no leap")
	foe.take(0.5, now, Vector2.LEFT)
	for i: int in row.ticks("provoke_s") + 2:
		now += 1
		arena.tick = now
		mind.agent.token = false
		assert_null(NewFoes.step(mind, foe, arena, arena.guard_map), "they fire no round")
	assert_eq(brain.phase, PouncerBrain.P_CROUCH, "shooting it brings the leap")


func test_a_rush_is_answered_with_a_told_rake_that_a_step_back_dodges() -> void:
	arena.rivet.pos = Vector2(1.4, 0)
	_until(PouncerBrain.P_RAKE)
	assert_eq(_brain().pose, NewFoeBrain.TELL_B)
	var hp: float = arena.rivet.hp
	_until(NewFoeBrain.P_RECOVER, row.ticks("rake_tell_s") + 2)
	assert_lt(arena.rivet.hp, hp, "the rake lands on a Rivet who stays")
	assert_eq(_brain().pose, NewFoeBrain.STRIKE_B)
	_open(false, [])
	arena.rivet.pos = Vector2(1.4, 0)
	_until(PouncerBrain.P_RAKE)
	arena.rivet.pos = Vector2(4.0, 0)
	hp = arena.rivet.hp
	_until(NewFoeBrain.P_RECOVER, row.ticks("rake_tell_s") + 2)
	assert_eq(arena.rivet.hp, hp, "out of the locked reach")


func test_a_stun_in_the_crouch_cancels_the_leap() -> void:
	_until(PouncerBrain.P_CROUCH)
	arena.squad_ai.mind_for(foe).stun_until = now + 20
	for i: int in 22:
		_tick()
	assert_eq(_brain().phase, NewFoeBrain.P_STALK)
	assert_eq(foe.swing_left, 0)


func _fire_at_it() -> void:
	arena.rivet.cooldown = 0
	@warning_ignore("return_value_discarded")
	arena.rivet_fire(foe.pos)


func test_it_hops_aside_from_a_round_but_cannot_hop_twice_in_a_row() -> void:
	arena.rivet.pos = Vector2(11, 0)
	arena.rivet.weapon = &"pistol"
	arena.gun = GunHand.make(
		WeaponTable.shipped(), &"pistol", RngRegistry.new(3).stream(&"gunplay")
	)
	_tick()
	_tick()
	var hp: float = foe.hp
	_fire_at_it()
	for i: int in 14:
		_tick()
	assert_eq(foe.hp, hp, "the first round is hopped")
	assert_gt(absf(foe.pos.y), 1.0, "a hop across the round's line")
	for i: int in 12:
		_tick()
	_fire_at_it()
	for i: int in 14:
		_tick()
	assert_lt(foe.hp, hp, "the next one lands: the hop has a cooldown")


func test_a_folded_pouncer_cannot_hop() -> void:
	arena.rivet.weapon = &"pistol"
	arena.gun = GunHand.make(
		WeaponTable.shipped(), &"pistol", RngRegistry.new(3).stream(&"gunplay")
	)
	_until(PouncerBrain.P_CROUCH)
	var hp: float = foe.hp
	var plant: Vector2 = foe.pos
	_fire_at_it()
	for i: int in 10:
		_tick()
	assert_lt(foe.hp, hp, "the crouch is the moment to shoot it")
	assert_almost_eq(foe.pos.y, plant.y, 0.01)
