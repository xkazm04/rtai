extends GutTest
## n39 --squad-tactics, round 4: the ring counts the men in cover (SquadRing). A cover holder near
## Rivet holds its bearing: the strafers are spread over the rest of the ring, and the holder
## takes no slot of its own.

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-40, -30, 80, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = map
	arena.squad_ai = ArenaSquad.new(map)
	arena.squad_ai.pit.tactics = SquadTactics.new()
	arena.squad_ai.pit.bounds = Rect2(-40, -30, 80, 60)
	arena.squad_ai.pit.rivet_pos = Vector2.ZERO
	return arena


func _member(arena: CombatArena, at: Vector2) -> SquadMind:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, &"patrol_cop")
	h.pos = at
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	mind.agent.pos = at
	mind.agent.sees = true
	arena.squad_ai.minds[h.id] = mind
	arena.squad_ai.pit.agents.append(mind.agent)
	return mind


func test_the_strafers_are_spread_round_the_arc_the_cover_holders_keep() -> void:
	var arena: CombatArena = _arena()
	var pit: EnemyPit = arena.squad_ai.pit
	var held: Array[SquadMind] = [_member(arena, Vector2(8, -1)), _member(arena, Vector2(8, 1))]
	for mind: SquadMind in held:
		mind.motion = EnemyAgent.State.COVER
	var strafers: Array[SquadMind] = []
	for at: Vector2 in [Vector2(7, -3), Vector2(7, 3), Vector2(6, 0.5)]:
		strafers.append(_member(arena, at))
	var slots: SquadSlots = pit.tactics.slots
	slots.held.note(arena.squad_ai, pit)
	assert_eq(slots.held.ids.size(), 0, "he has not stood yet: the ring as before")
	for _k: int in SquadRing.STAND_TICKS:
		slots.held.note(arena.squad_ai, pit)
	assert_eq(slots.held.ids.size(), 2)
	slots.plan(pit, map)
	for mind: SquadMind in held:
		assert_false(slots.slotted(mind.agent.id), "a cover holder takes no slot")
		assert_true(pit.tactics.busy(mind.agent.id))
	for mind: SquadMind in strafers:
		var b: float = slots.bearing(mind.agent.id)
		assert_gt(absf(angle_difference(b, 0.0)), 0.7, "not in the arc the barricade men hold")


func test_with_nobody_in_cover_the_ring_is_as_before_and_too_few_bearings_keep_it_whole() -> void:
	var ring: SquadRing = SquadRing.new()
	var open: PackedFloat32Array = PackedFloat32Array([0.0, 1.0, 2.0, 3.0])
	var three: Array[EnemyAgent] = [EnemyAgent.new(), EnemyAgent.new(), EnemyAgent.new()]
	assert_eq(ring.thin(open, three), open, "no holder: every bearing")
	ring.bearings = PackedFloat32Array([0.1, 2.1])
	assert_eq(ring.thin(open, three), open, "two left for three strafers: the whole ring")
	assert_eq(ring.thin(open, [three[0]]).size(), 2)
