extends GutTest
## n39 r4: a second drop's charge never redraws the first drop's hits (Ohm's 25 m teal bands).


func test_hits_of_this_release_show() -> void:
	assert_true(GhostDeployEffects.shows_hits(256, 256, 238))


func test_hits_of_the_last_press_hide_while_the_next_charges() -> void:
	# Press at 1200, the strike still names the release at 737 that the hits came from.
	assert_false(GhostDeployEffects.shows_hits(737, 737, 1200))


func test_hits_from_another_tick_hide() -> void:
	assert_false(GhostDeployEffects.shows_hits(700, 737, 719))


func test_a_release_on_the_press_tick_shows() -> void:
	assert_true(GhostDeployEffects.shows_hits(500, 500, 500))


## n45 late-waves: the faint end of a bolt is not drawn anew while nothing about it moves.
func test_a_held_bolt_names_what_it_was_drawn_from() -> void:
	var stage: CollectCallStage = CollectCallStage.new(StageLayout.shipped(false))
	var bus: EventBus = autofree(EventBus.new())
	var data: DataStore = autofree(DataStore.new())
	stage.setup(World.build_context(bus, data, 24))
	stage.pilot = StagePilot.new(PlayerActions.shipped(false))
	var fx: GhostDeployEffects = autofree(GhostDeployEffects.new())
	autofree(fx._ground)
	fx.stage = stage
	fx.body = autofree(GhostDeployBody.new())
	var ghost: GhostDeploy = stage.pilot.ghosts.deploy
	assert_eq(fx._faint_end(), [], "no soul on the street")
	ghost.phase = GhostDeploy.Phase.ACTIVE
	ghost.form = OhmStage.GHOST
	ghost.start_tick = 100
	ghost.strike.release_tick = 100
	fx._hit_tick = 100
	stage.tick = 100 + GhostDeployEffects._glow_ticks()
	assert_eq(fx._faint_end(), [], "the bolt still fades")
	stage.tick += 1
	var held: Array = fx._faint_end()
	assert_ne(held, [], "it holds its faint end")
	stage.tick += 1
	assert_eq(fx._faint_end(), held, "nothing moved")
	fx.body.self_modulate.a = 0.5
	assert_ne(fx._faint_end(), held, "he fades, his bolt with him")
	fx._hit_tick = 90
	assert_eq(fx._faint_end(), [], "hits of another release are not drawn at all")
