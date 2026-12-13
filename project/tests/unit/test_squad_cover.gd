extends GutTest
## n39 --squad-tactics, round 3: round a Rivet who stands, a member does not hide in an arc its
## mates already hold (SquadCover); round a Rivet who moves, cover is chosen as before.

const EAST_BOX: Rect2 = Rect2(5, -0.5, 1, 1)
const WEST_BOX: Rect2 = Rect2(-6, -0.5, 1, 1)

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit(tactics: bool) -> EnemyPit:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	var pit: EnemyPit = arena.squad_ai.pit
	pit.tactics = SquadTactics.new() if tactics else null
	pit.bounds = Rect2(-40, -30, 80, 60)
	pit.rivet_pos = Vector2.ZERO
	for at: Vector2 in [Vector2(9, -1), Vector2(9, 1), Vector2(10, 0)]:
		var h: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
		var e: EnemyAgent = arena.squad_ai.mind_for(h).agent
		e.pos = at
		pit.agents.append(e)
	return pit


func _stand(pit: EnemyPit, ticks: int) -> void:
	pit.rivet_vel = Vector2.ZERO
	for i: int in ticks:
		pit.tactics.cover.note(pit)


func test_an_arc_with_two_mates_in_it_is_crowded() -> void:
	var pit: EnemyPit = _pit(true)
	var me: EnemyAgent = pit.agents[0]
	assert_true(SquadCover.crowded(me, Vector2(7, 0), pit), "east: two mates besides me")
	assert_false(SquadCover.crowded(me, Vector2(-7, 0), pit), "west: nobody")
	assert_false(SquadCover.crowded(me, Vector2(0, 7), pit), "south: nobody")


func test_round_a_rivet_who_stands_the_new_spot_is_in_an_open_arc() -> void:
	var pit: EnemyPit = _pit(true)
	var me: EnemyAgent = pit.agents[0]
	var boxes: Array[Rect2] = [EAST_BOX, WEST_BOX]
	var before: Vector2 = SquadCover.best(me, pit, boxes)
	assert_gt(before.x, 0.0, "he moves: the nearest cover, east, as before")
	_stand(pit, SquadCover.STILL_TICKS)
	assert_true(pit.tactics.cover.standing())
	var after: Vector2 = SquadCover.best(me, pit, boxes)
	assert_lt(after.x, 0.0, "he stands: the open side, west")
	assert_eq(SquadCover.best(me, pit, [EAST_BOX]), Vector2.INF, "none open: no cover, it strafes")
	pit.rivet_vel = Vector2(3, 0)
	pit.tactics.cover.note(pit)
	assert_false(pit.tactics.cover.standing(), "one step and it is over")


func test_a_hold_in_a_crowded_arc_is_let_go_only_while_he_stands() -> void:
	var pit: EnemyPit = _pit(true)
	var me: EnemyAgent = pit.agents[0]
	var hold: SquadCoverHold = SquadCoverHold.new()
	var spot: Vector2 = EnemySenses.cover_spot(EAST_BOX, pit.rivet_pos, me.radius())
	hold.take(spot, pit.rivet_pos, me.radius(), [EAST_BOX])
	var moving: StringName = SquadCover.reason(hold, me, pit, false)
	assert_ne(moving, SquadCover.TURTLE)
	_stand(pit, SquadCover.STILL_TICKS)
	assert_eq(SquadCover.reason(hold, me, pit, false), SquadCover.TURTLE)
	assert_eq(pit.tactics.cover.released, 1)
	assert_eq(
		SquadCover.reason(hold, me, pit, true), SquadCoverHold.PANIC, "the base reasons first"
	)


func test_with_the_flag_off_it_is_the_base_cover() -> void:
	var pit: EnemyPit = _pit(false)
	var me: EnemyAgent = pit.agents[0]
	var boxes: Array[Rect2] = [EAST_BOX, WEST_BOX]
	assert_eq(
		SquadCover.best(me, pit, boxes),
		EnemySenses.best_cover(me, pit.rivet_pos, boxes, pit.claims(me))
	)
	var hold: SquadCoverHold = SquadCoverHold.new()
	hold.take(Vector2(7, 0), pit.rivet_pos, me.radius(), [EAST_BOX])
	assert_eq(
		SquadCover.reason(hold, me, pit, false),
		SquadCoverHold.reason(hold, me, pit.rivet_pos, false)
	)
