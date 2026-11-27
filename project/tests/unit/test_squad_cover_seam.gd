extends GutTest
## n32 b8: squad.cover_hold is sticky in the data; a stage that writes its own cap through
## EnemyRoster.max_shooters (prologue, the ArenaStage pit/city rules) keeps legacy cover.


func test_data_turns_sticky_cover_on() -> void:
	var r: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)
	assert_true(r.cover_sticky)
	r.max_shooters = 2
	assert_false(r.cover_sticky, "a stage that writes its own cap keeps legacy cover")


func test_gauntlet_street_squad_keeps_sticky_cover() -> void:
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var session: GauntletSession = GauntletSession.open_street(bus, data, GauntletRun.new())
	var roster: EnemyRoster = session.stage.arena.squad_ai.pit.roster
	assert_true(roster.cover_sticky, "the gauntlet never writes max_shooters")
	assert_true(roster.own_weapons, "and keeps the share and own guns")
	session.close()


func test_prologue_squad_keeps_legacy_cover() -> void:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: PrologueCombat = PrologueCombat.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	var squad: PrologueSquad = PrologueSquad.new(arena.guard_map)
	arena.squad_ai = squad
	assert_true(squad.pit.roster.cover_sticky)
	squad.configure(arena, DataTable.open(PrologueGame.TABLE, PrologueGame.SCHEMA))
	assert_false(squad.pit.roster.cover_sticky, "the prologue's difficulty stays (owner)")
