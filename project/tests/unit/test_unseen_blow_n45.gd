extends GutTest
## n45 unseen-blow: the counter's sight rule (UnseenSight): who is in the picture, and who is
## drawn over whom.


func _arena() -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(1).stream(&"combat")
	var events: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), events, rng)
	arena.squad_ai = ArenaSquad.new(GuardRouteMap.new(Rect2(-40, -8, 80, 16), [], null, 0.35))
	return arena


func _foe(arena: CombatArena, at: Vector2, kind: StringName) -> Fighter:
	var h: Fighter = arena.squad_ai.spawn_member(arena, at, kind)
	h.pos = at
	return h


func test_a_man_in_the_open_is_seen_whole() -> void:
	var arena: CombatArena = _arena()
	var man: Fighter = _foe(arena, Vector2(8, 0), &"patrol_cop")
	assert_almost_eq(UnseenSight.look(man, arena).open(), 1.0, 0.001)


func test_a_man_past_the_edge_is_out_of_the_picture() -> void:
	var arena: CombatArena = _arena()
	var man: Fighter = _foe(arena, Vector2(23, 0), &"swat")
	assert_almost_eq(UnseenSight.look(man, arena).inside, 0.0, 0.001)


func test_who_stands_nearer_the_camera_hides_who_stands_behind() -> void:
	var arena: CombatArena = _arena()
	var behind: Fighter = _foe(arena, Vector2(8, 0), &"riot_cop")
	var front: Fighter = _foe(arena, Vector2(8, 0.4), &"war_machine")
	var hidden: UnseenSight.Seen = UnseenSight.look(behind, arena)
	assert_lt(hidden.open(), 0.5)
	assert_eq(hidden.by, &"war_machine")
	assert_almost_eq(UnseenSight.look(front, arena).open(), 1.0, 0.001)


func test_rivet_hides_who_stands_on_either_side_of_him() -> void:
	var arena: CombatArena = _arena()
	var man: Fighter = _foe(arena, Vector2(0, -0.3), &"patrol_cop")
	assert_gt(UnseenSight.look(man, arena).rivet, 0.5)
