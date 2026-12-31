extends GutTest
## n45 war-stomp (`--war-stomp-n45`): the leg tells the stomp, the marks go, the fight stays.

const SPAN: int = 48


func after_each() -> void:
	WarStomp.forced = -1


func test_the_foot_is_up_early_held_and_falls_last() -> void:
	var first: int = 0
	for left: int in range(SPAN - 1, 0, -1):
		if WarStomp.tell(left, SPAN).row == WarStomp.UP_ROW:
			first = left
			break
	assert_gt(first, 40, "was 24 of 48: half the tell stood still")
	var top: float = WarStomp.tell(WarStomp.FALL + 1, SPAN).lean
	for left: int in range(WarStomp.FALL + 1, 30):
		assert_gt(WarStomp.tell(left, SPAN).lean, top * 0.75, "held at %d" % left)
	assert_lt(WarStomp.tell(1, SPAN).lean, top * 0.4, "and dropped")


func test_a_longer_tell_is_held_longer() -> void:
	assert_eq(WarStomp.tell(30, 60).row, WarStomp.UP_ROW)
	assert_gt(WarStomp.tell(WarStomp.FALL + 1, 60).lean, WarStomp.LEAN * 0.8)


func test_the_body_is_low_in_the_blow_and_stands_again() -> void:
	assert_almost_eq(WarStomp.struck(0, 1).tall, WarStomp.STRUCK, 1e-5)
	assert_almost_eq(WarStomp.struck(60, 3).tall, 1.0, 1e-5)


func test_the_standing_foot_does_not_move() -> void:
	for flip: bool in [false, true]:
		var card: Sprite2D = autofree(Sprite2D.new())
		var shadow: Node2D = Node2D.new()
		card.add_child(shadow)
		card.flip_h = flip
		card.position = Vector2(300, 200)
		card.scale = Vector2(0.7, 0.75)
		var foot: float = WarStomp.FOOT_P55 if ViewMode.shared().art == "p55" else WarStomp.FOOT_P70
		var sole: Vector2 = Vector2(-foot if flip else foot, 0.0)
		var before: Transform2D = card.transform
		WarStomp.bend(card, shadow, WarStomp.tell(12, SPAN))
		assert_almost_eq(card.transform * sole, before * sole, Vector2.ONE * 0.01)
		assert_almost_eq(
			(card.transform * shadow.transform).origin, before.origin, Vector2.ONE * 0.01
		)
		assert_ne(card.rotation, 0.0)
		card.transform = before
		WarStomp.bend(card, shadow, null)
		assert_eq(card.transform, before)
		assert_eq(shadow.transform, Transform2D.IDENTITY)


func test_dust_and_stones_go_as_far_as_the_blow_and_no_farther() -> void:
	var reach: float = 3.5
	var far: float = 0.0
	for i: int in WarStompDust.STONES:
		var m: float = WarStompDust.run(Vector2(4, 9), i, WarStompDust.STONES, reach).length()
		assert_between(m, reach * WarStompDust.LEAST_K, reach)
		far = maxf(far, m)
	assert_gt(far, reach * 0.95)
	assert_gt(WarStompDust.out(0.0), 0.4, "the held picture of the hit has the dust in it")
	assert_eq(WarStompDust.out(WarStompDust.RUN), 1.0)


func test_only_the_foot_is_told_by_the_leg_and_the_fight_is_the_same() -> void:
	var ends: Array[Array] = []
	for arm: int in [0, 1]:
		WarStomp.forced = arm
		ends.append(_stomp())
	assert_eq(ends[0].slice(0, 3), ends[1].slice(0, 3), "tick, hp and place")
	assert_eq(ends[0].slice(3), [0], "off: every blast stays a rocket's")
	assert_eq(ends[1].slice(3), [1], "on: the foot's blast is the dust's to draw")


## One stomp from its first tick: [ticks to the blow, Rivet's hp, the machine's place, marked].
func _stomp() -> Array:
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), Events, RngRegistry.new(5).stream(&"war")
	)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	var h: Fighter = arena.squad_ai.spawn_member(arena, Vector2(2, 0), &"war_machine")
	var mind: SquadMind = arena.squad_ai.mind_for(h)
	h.facing = Vector2.LEFT
	mind.agent.facing = Vector2.LEFT
	var ground: Node2D = Node2D.new()
	add_child_autofree(ground)
	WarStompDust.attach(ground, arena)
	mind.walker._start(mind.agent, h, arena, true)
	var ticks: int = 0
	while mind.agent.state == EnemyAgent.State.WINDUP and ticks < 200:
		arena.tick += 1
		ticks += 1
		@warning_ignore("return_value_discarded")
		mind.walker.step(mind, h, arena, arena.guard_map)
	assert_true(WarStomp.stomps(mind))
	return [ticks, arena.rivet.hp, h.pos, PlayerShock.areas_of(arena).stomps.size()]
