extends GutTest
## n39 gfx round 4: the one-pixel paper keyline on whole-figure actor cards.


func after_each() -> void:
	CardKeyline.forced = -1


func test_no_keyline_without_the_flag() -> void:
	assert_false(CardKeyline.on(), "no --keyline-n39 or --n39 on the test run's command line")
	assert_null(CardKeyline.material())


func test_off_hands_cards_no_material() -> void:
	CardKeyline.forced = 0
	assert_null(CastFarCard.tint_of(false), "a card at rest draws raw, as before")


func test_on_hands_cards_one_shared_keyline() -> void:
	CardKeyline.forced = 1
	var mat: ShaderMaterial = CardKeyline.material()
	assert_not_null(mat)
	assert_eq(CastFarCard.tint_of(false), mat, "a card at rest takes the keyline")
	assert_eq(CardKeyline.material(), mat, "one material for every card")


func test_the_hit_flash_still_wins() -> void:
	CardKeyline.forced = 1
	assert_ne(CastFarCard.tint_of(true), CardKeyline.material())


func test_the_keyline_is_paper() -> void:
	CardKeyline.forced = 1
	var paper: Color = CardKeyline.material().get_shader_parameter(&"paper")
	assert_eq(paper, PaletteTokens.shared().color(&"paper"))


func test_the_umbrella_turns_it_on_and_an_explicit_off_wins() -> void:
	assert_true(LookN39.decide(false, true, false, ""))
	assert_false(LookN39.decide(false, true, true, "off"))
