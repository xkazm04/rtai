extends GutTest
## n35 deaths: an electric shutdown folds the robot's drawn card (thug, gunner, shield robot,
## turret), not the rig's grey parts; the copy never carries the hit flash.


func _rig_with(key: StringName) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	var card: Sprite2D = add_child_autofree(Sprite2D.new())
	card.texture = ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	card.material = CanvasItemMaterial.new()
	rig.set_meta(key, card)
	return rig


func test_every_shutdown_kind_has_its_card() -> void:
	for victim: StringName in ElectricChassis.CARD_KEYS:
		var rig: CutRig = _rig_with(ElectricChassis.CARD_KEYS[victim])
		var copy: Sprite2D = ElectricChassis.card_of(rig, victim)
		assert_not_null(copy, String(victim))
		if copy != null:
			assert_null(copy.material, "no hit flash on the wreck")
			copy.free()


func test_no_card_for_a_kind_without_one_or_a_hidden_card() -> void:
	var rig: CutRig = _rig_with(&"robot_thug_card")
	assert_null(ElectricChassis.card_of(rig, &"war_machine"))
	assert_null(ElectricChassis.card_of(null, &"robot_thug"))
	var live: Sprite2D = rig.get_meta(&"robot_thug_card")
	live.hide()
	assert_null(ElectricChassis.card_of(rig, &"robot_thug"), "a hidden card is not copied")


func test_the_shutdown_folds_the_card_copy_in_place_of_the_body() -> void:
	var fx: RobotShutdownFx = RobotShutdownFx.new()
	fx.card = Sprite2D.new()
	var body: Node2D = Node2D.new()
	fx._copy(body, &"robot_thug", Vector2.RIGHT)
	assert_eq(fx.chassis.get_child(0), fx.card, "the card is the chassis")
	fx.chassis.free()
	fx.pivot.free()
	fx.free()
