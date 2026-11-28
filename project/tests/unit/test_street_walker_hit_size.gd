extends GutTest
## Compare the profile wound to the planted standing drawing after the head socket is posed.


func test_profile_hit_keeps_the_standing_body_height_through_the_head_snap() -> void:
	var saved: ViewMode = ViewMode._shared
	ViewMode.select("tilt70")
	for look: int in [5, RigVariant.SWAT]:
		for angle: float in [-0.02, 0.02]:
			var rig: CutRig = _officer(look)
			var card: Sprite2D = rig.head_card
			StreetWalkerCards.step(rig)
			card.frame_coords = Vector2i(2, StreetWalkerCards.STAND_FRAME)
			card.flip_h = true
			var standing: float = _alpha_height(card)
			var r: HumanReact = HumanReact.on(rig)
			r.play(rig, &"flinch", Vector2.RIGHT.rotated(angle), ReactTable.shipped())
			r.t = 0.05
			ReactPose.pre(r, rig)
			StreetWalkerCards.step(rig)
			assert_true(StreetWalkerHit.is_grid(card.texture.resource_path))
			var placed: Transform2D = card.global_transform
			r.post(rig)
			assert_true(card.global_transform.is_equal_approx(placed), "boot and lean stay placed")
			assert_between(_alpha_height(card) / standing, 0.94, 1.06, rig.variant.tag)
	ViewMode._shared = saved


func _officer(look: int) -> CutRig:
	var rig: CutRig = autofree(CutRig.new())
	rig.plan = HumanPlan.cop()
	rig.variant = RigVariant.crowd(look)
	rig.body = Node2D.new()
	rig.add_child(rig.body)
	rig.head = Node2D.new()
	rig.body.add_child(rig.head)
	rig.head_card = Sprite2D.new()
	rig.head.add_child(rig.head_card)
	rig.head_card.centered = false
	rig.head_card.hframes = RigHeadCard.FRAMES
	rig.head_card.set_meta(StreetStrips.PREF, true)
	rig.facing = PI
	rig.rotation = PI
	rig.scale = Vector2.ONE * CutRig.SC
	return rig


## Project the actual ink. Rotating the rectangle around the ink also rotates its empty corners.
func _alpha_height(card: Sprite2D) -> float:
	var image: Image = card.texture.get_image()
	if image.is_compressed():
		assert_eq(image.decompress(), OK)
	var size: Vector2i = image.get_size() / Vector2i(card.hframes, card.vframes)
	var cell: Image = image.get_region(Rect2i(card.frame_coords * size, size))
	var zoom: float = 64.0 / SimConst.PX_PER_M
	var screen: Transform2D = card.global_transform.scaled(
		Vector2(1.0, ViewMode.shared().ground_k()) * zoom
	)
	var half_texel: float = 0.5 * (absf(screen.x.y) + absf(screen.y.y))
	var low: float = INF
	var high: float = -INF
	for y: int in size.y:
		for x: int in size.x:
			if cell.get_pixel(x, y).a8 == 0:
				continue
			var point: Vector2 = Vector2(size.x - 1 - x if card.flip_h else x, y)
			var height: float = (screen * (card.offset + point + Vector2(0.5, 0.5))).y
			low = minf(low, height)
			high = maxf(high, height)
	return ceilf(high + half_texel) - floorf(low - half_texel)
