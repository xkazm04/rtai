extends GutTest
## n39 ghosts r4 (owner verdict): the umbrella parks the gauntlet's street cars (DuelStack.imply).


func after_each() -> void:
	LaunchArgs.parse()


func test_the_umbrella_parks_the_cars() -> void:
	LaunchArgs.parse(["--n39=on"])
	assert_true(GauntletCars.on())


func test_an_explicit_off_wins_over_the_umbrella() -> void:
	LaunchArgs.parse(["--n39=on", "--street-cars=off"])
	assert_false(GauntletCars.on())


func test_without_the_umbrella_the_street_stays_empty() -> void:
	LaunchArgs.parse([])
	assert_false(GauntletCars.on())
	LaunchArgs.parse(["--n39=off"])
	assert_false(GauntletCars.on())


func test_the_duel_stack_alone_parks_no_cars() -> void:
	LaunchArgs.parse(["--duel-stack=on"])
	assert_false(GauntletCars.on())
