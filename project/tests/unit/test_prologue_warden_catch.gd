extends GutTest

const ENTRY: PackedScene = preload("res://boot/prologue/prologue.tscn")


func _warden(game: PrologueGame) -> Fighter:
	for h: Fighter in game.stage.arena.hostiles:
		if h.archetype == FoeWardenCardView.ID:
			return h
	return null


func test_stage_drives_the_wardens_catch_view_from_the_catcher() -> void:
	var game: PrologueGame = ENTRY.instantiate() as PrologueGame
	add_child_autofree(game)
	var stage: PrologueStage = game.stage as PrologueStage
	var combat: PrologueCombat = stage.arena as PrologueCombat
	var warden: Fighter = _warden(game)
	assert_not_null(warden)
	combat.catcher = warden
	combat.pinned_until = stage.tick + 600
	stage._move()
	assert_true(warden.has_meta(FoeWardenCardView.HELD_FROM))
	combat.catcher = null
	stage._move()
	assert_false(warden.has_meta(FoeWardenCardView.HELD_FROM))
	assert_true(warden.has_meta(FoeWardenCardView.RELEASED))


func test_warden_card_gate_follows_the_cast_card() -> void:
	var game: PrologueGame = ENTRY.instantiate() as PrologueGame
	add_child_autofree(game)
	var props: PrologueProps = PrologueProps.new()
	props.patrol = game.encounter.patrol
	add_child_autofree(props)
	assert_eq(props._warden_card(), CastCards.current(&"appliance_warden") != null)


func _play_audio(game: PrologueGame) -> AudioService:
	game._open_view(game.stage.plan as PrologueYard)
	for view: Node in game.get_children():
		if view is PrologueView:
			return (view as PrologueView).audio
	return null


func test_a_landed_pin_plays_once_at_the_warden_on_the_catch_tick() -> void:
	var game: PrologueGame = ENTRY.instantiate() as PrologueGame
	game.with_view = false
	add_child_autofree(game)
	var audio: AudioService = _play_audio(game)
	var combat: PrologueCombat = game.stage.arena as PrologueCombat
	var warden: Fighter = _warden(game)
	warden.pos = combat.rivet.pos + Vector2.RIGHT
	audio._process(0.0)
	combat.tick = 20
	combat.damage(combat.rivet, 1.0, warden.id, &"baton")
	combat.rivet.exposed = false
	combat.damage(combat.rivet, 1.0, warden.id, &"catch_pole")
	assert_false(audio.played.has(&"foe_warden"))
	combat.rivet.exposed = true
	combat.damage(combat.rivet, 1.0, warden.id, &"catch_pole")
	assert_same(combat.catcher, warden)
	game.stage._move()
	var plays: int = audio.played.get(&"foe_warden", 0)
	assert_eq(plays, 1)
	var slot: int = audio._pool_cue.find(&"foe_warden")
	if slot >= 0:
		assert_eq(audio._pool[slot].position, warden.pos * audio._m_to_px)
		assert_eq(
			audio._next_ok[&"foe_warden"], 20 + audio.tables.cue(&"foe_warden").cooldown_ticks
		)
	combat.catcher = null
	combat.tick += combat.pin_ticks + 1
	combat.damage(combat.rivet, 1.0, warden.id, &"catch_pole")
	plays = audio.played.get(&"foe_warden", 0)
	assert_eq(plays, 2)
