extends GutTest
## d40 gfx: the boss arena draws without the n39 look unless `--look-n39=on` names it.


func after_each() -> void:
	LookN39.set_place_off(false)
	LookN39.forced = -1


func test_only_the_flag_named_on_reaches_a_place_off_place() -> void:
	assert_true(LookN39.named_on(true, ""), "the bare flag")
	assert_true(LookN39.named_on(true, "on"))
	assert_false(LookN39.named_on(true, "off"))
	assert_false(LookN39.named_on(false, ""), "its default does not")


func test_the_arena_place_turns_the_default_look_off() -> void:
	LookN39.forced = -1
	LookN39.set_place_off(true)
	assert_false(LookN39.on(), "no --look-n39 on the test command line: the arena draws without it")
	assert_false(LookN39.asked())
	assert_null(ContactHatch.material(), "the actor shadows keep their plain ink")
	assert_eq(ContactHatch.slide_k(), 1.0)


func test_leaving_the_arena_gives_the_default_back() -> void:
	LookN39.forced = -1
	LookN39.set_place_off(true)
	var off: bool = LookN39.on()
	LookN39.set_place_off(false)
	assert_false(off)
	assert_eq(LookN39.on(), LaunchArgs.on(LookN39.FLAG), "the row's default again")


func test_the_arena_mounts_the_rule_and_lifts_it_on_exit() -> void:
	LookN39.forced = -1
	var game: Node = Node.new()
	add_child_autofree(game)
	ArenaLookPlace.attach(game)
	assert_false(LookN39.on())
	var place: Node = game.get_node("LookPlace")
	game.remove_child(place)
	place.free()
	assert_eq(LookN39.on(), LaunchArgs.on(LookN39.FLAG))
