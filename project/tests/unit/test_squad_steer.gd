extends GutTest
## n39 --squad-tactics: who takes a slot and which way round leads to it (SquadSlots).

var map: GuardRouteMap = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)


func before_each() -> void:
	LaunchArgs.parse([])


func after_each() -> void:
	LaunchArgs.parse()


func _pit() -> EnemyPit:
	var pit: EnemyPit = EnemyPit.new(EnemyRoster.shipped(EnemyRoster.TABLE, true), null)
	pit.bounds = Rect2(-30, -30, 60, 60)
	pit.rivet_pos = Vector2.ZERO
	return pit


func _clump(pit: EnemyPit, n: int, id: StringName = &"patrol_cop") -> Array[EnemyAgent]:
	var out: Array[EnemyAgent] = []
	for i: int in n:
		var e: EnemyAgent = pit.spawn(id, Vector2(8.0, -1.0 + 0.5 * i))
		e.sees = true
		e.enter(EnemyAgent.State.ENGAGE)
		out.append(e)
	return out


func test_kinds_that_keep_their_own_ground_take_no_slot() -> void:
	var pit: EnemyPit = _pit()
	var cops: Array[EnemyAgent] = _clump(pit, 2)
	var planted: EnemyAgent = _clump(pit, 1, &"robot_gunner")[0]
	var turret: EnemyAgent = _clump(pit, 1, &"sentry_turret")[0]
	var thug: EnemyAgent = _clump(pit, 1, &"robot_thug")[0]
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	assert_true(slots.slotted(cops[0].id))
	assert_true(slots.slotted(thug.id), "the thug's waiting circle asks the slots")
	assert_false(slots.slotted(planted.id), "a planted gunner keeps its own ground")
	assert_false(slots.slotted(turret.id))


func test_side_leads_to_the_slot() -> void:
	var pit: EnemyPit = _pit()
	var foes: Array[EnemyAgent] = _clump(pit, 4)
	var slots: SquadSlots = SquadSlots.new()
	slots.plan(pit, map)
	for e: EnemyAgent in foes:
		var err: float = angle_difference(e.pos.angle(), slots.bearing(e.id))
		if absf(err) > SquadSlots.WEAVE_RAD:
			assert_eq(slots.side(e, pit), signf(err))
	var lone: EnemyAgent = pit.spawn(&"patrol_cop", Vector2(-20, 0))
	assert_eq(slots.side(lone, pit), lone.strafe_sign, "no slot: its own side")
