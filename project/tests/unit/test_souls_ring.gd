extends GutTest
## n45 souls-feel: what the ring round Rivet says of a press that brought nobody.


func after_each() -> void:
	SoulsFeel.forced = -1


func test_each_refusal_has_its_picture() -> void:
	assert_eq(SoulPressView.reason(&"cooldown"), SoulPressView.Say.CLOCK)
	assert_eq(SoulPressView.reason(&"locked"), SoulPressView.Say.LOCKED)
	assert_eq(SoulPressView.reason(&"no_target"), SoulPressView.Say.NOBODY)
	assert_almost_eq(SoulPressView.back_share(120, 480), 0.75, 0.001)


func test_in_a_full_form_the_ring_shows_the_time_of_the_form() -> void:
	SoulsFeel.forced = 1
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	var stage: CollectCallStage = CollectCallStage.new(StageLayout.shipped(false))
	stage.setup(World.build_context(bus, data, 24))
	stage.arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	stage.arena.squad_ai = ArenaSquad.new(stage.arena.guard_map)
	var pilot: StagePilot = StagePilot.new(PlayerActions.shipped(false))
	stage.pilot = pilot
	var forms: GhostForms = pilot.ghosts.forms
	forms.selected = &"ohm"
	assert_eq(forms.press_transform(), SoulPowers.OK)
	var kerf: int = 1 << pilot.actions.bit(GhostNumberKeys.ACTIONS[2])
	for i: int in 90:
		stage.tick += 1
		pilot.drive(stage, TickInput.new(kerf if i == 89 else 0))
	var ghost: GhostDeploy = pilot.ghosts.deploy
	assert_eq(forms.current(), &"ohm")
	assert_eq(ghost.last_refusal, &"busy")
	assert_eq(ghost.early.form, &"", "a form lasts too long to keep a press for")
	var shown: float = SoulPressView.share(ghost, forms)
	assert_almost_eq(shown, 1.0 - forms.powers.left_k(), 0.001)
	assert_lt(shown, 0.9, "Kerf's own clock has run, but he cannot come: no full ring")
