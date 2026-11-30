extends GutTest

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)


func _roster(scale: float) -> EnemyRoster:
	var data: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	var squad: Dictionary = data.raw["squad"]
	if scale >= 0.0:
		squad["ranged_panic_scale"] = scale
	else:
		@warning_ignore("return_value_discarded")
		squad.erase("ranged_panic_scale")
	var path: String = TestTmp.dir("ranged_panic").path_join("enemies.json")
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	assert_true(file.store_string(JSON.stringify(data.raw)))
	file.close()
	return EnemyRoster.shipped(path, true)


func _retreat(roster: EnemyRoster, kind: StringName, duration: int) -> void:
	var pit: EnemyPit = EnemyPit.new(roster, null)
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 3, Vector2(6, 0), 100.0)
	var mind: SquadMind = SquadMind.new(h, roster.archetype(kind))
	mind.agent.sees = true
	for tick: int in range(1, duration + 1):
		pit.tick = tick
		var walk: Vector2 = mind.velocity(pit, map, 1.0)
		if tick == 1:
			assert_gt(walk.x, 0.0, "retreat starts away from Rivet before the next plan tick")
			assert_eq(mind.agent.timer, duration - 1)
		if tick == duration - 1:
			assert_eq(mind.motion, EnemyAgent.State.PANIC, "last walking tick")
	assert_ne(mind.motion, EnemyAgent.State.PANIC, "regroups at the end of the configured timer")


func test_trial_shortens_only_the_ranged_retreat() -> void:
	var roster: EnemyRoster = _roster(1.0 / 6.0)
	_retreat(roster, &"patrol_cop", 30)
	_retreat(roster, &"riot_cop", 180)


func test_shipped_scale_halves_and_missing_scale_keeps_the_full_retreat() -> void:
	# n34 foes F1: the shipped ranged retreat is 1.5 s (ranged_panic_scale 0.5).
	_retreat(EnemyRoster.shipped(EnemyRoster.TABLE, true), &"patrol_cop", 90)
	_retreat(_roster(-1.0), &"patrol_cop", 180)
