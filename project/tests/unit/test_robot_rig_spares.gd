extends GutTest
## d40 frames: a machine kind the next wave brings gets one hidden spare rig, built a frame
## ahead; the arrival takes it as the newest child; no rebuild inside QUIET frames.


func after_each() -> void:
	RobotRigSpares.wanted.clear()


func test_only_machine_kinds_are_wanted() -> void:
	var spares: RobotRigSpares = RobotRigSpares.new()
	assert_not_null(spares)
	RobotRigSpares.want(&"war_machine")
	RobotRigSpares.want(&"patrol_cop")
	assert_true(RobotRigSpares.wanted.has(&"war_machine"))
	assert_false(RobotRigSpares.wanted.has(&"patrol_cop"), "a cop is drawn by CharacterRigs")


func test_a_spare_is_built_hidden_and_taken_shown_as_the_newest_child() -> void:
	var host: Node2D = Node2D.new()
	add_child_autofree(host)
	var spares: RobotRigSpares = RobotRigSpares.new()
	RobotRigSpares.want(&"war_machine")
	spares.step(host)
	assert_eq(spares.built, 1)
	var spare: CutRig = host.get_child(0) as CutRig
	assert_false(spare.visible, "hidden until its robot arrives")
	host.add_child(Node2D.new())
	var got: CutRig = spares.take(host, &"war_machine")
	assert_same(got, spare)
	assert_true(got.visible)
	assert_eq(got.get_index(), host.get_child_count() - 1, "drawn as a fresh add_child would be")
	assert_null(spares.take(host, &"war_machine"), "one spare a kind")


func test_no_rebuild_inside_quiet_frames() -> void:
	var host: Node2D = Node2D.new()
	add_child_autofree(host)
	var spares: RobotRigSpares = RobotRigSpares.new()
	RobotRigSpares.want(&"war_machine")
	spares.step(host)
	@warning_ignore("return_value_discarded")
	spares.take(host, &"war_machine")
	for _i: int in RobotRigSpares.QUIET - 1:
		spares.step(host)
	assert_eq(spares.built, 1, "the wave's burst is left alone")
	spares.step(host)
	spares.step(host)
	assert_eq(spares.built, 2, "then the next spare")


func test_the_spare_is_the_arrivals_own_build() -> void:
	var host: Node2D = Node2D.new()
	add_child_autofree(host)
	var a: CutRig = RobotRigSpares.build(host, &"war_machine")
	var spares: RobotRigSpares = RobotRigSpares.new()
	RobotRigSpares.want(&"war_machine")
	spares.step(host)
	var b: CutRig = spares.take(host, &"war_machine")
	assert_eq(b.scale, a.scale)
	assert_eq(b.get_child_count(), a.get_child_count())
	assert_eq(b.plan.size_k, a.plan.size_k)


func test_no_spare_is_built_while_a_hostile_stands() -> void:
	var host: Node2D = Node2D.new()
	add_child_autofree(host)
	var bus: EventBus = autofree(EventBus.new())
	var arena: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat")
	)
	var foe: Fighter = Fighter.new()
	foe.hp = 10.0
	arena.hostiles.append(foe)
	var spares: RobotRigSpares = RobotRigSpares.new()
	RobotRigSpares.want(&"war_machine")
	spares.step(host, arena)
	assert_eq(spares.built, 0, "a fight on: no build")
	foe.hp = 0.0
	spares.step(host, arena)
	assert_eq(spares.built, 1, "between waves: built")
