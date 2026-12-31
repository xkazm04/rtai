extends GutTest
## n45 stall-roof: the street's cover drawn again over whoever stands behind it.


func _street() -> GauntletStreet:
	return GauntletStreet.new(RngRegistry.new(7))


func _block(street: GauntletStreet, id: String) -> GauntletSegment:
	for row: Dictionary in street._rows:
		if row["id"] == id:
			return GauntletSegment.new(street._table, row, 0.0)
	return null


func test_a_card_reaches_up_past_its_box_and_stands_on_its_near_edge() -> void:
	var block: GauntletSegment = _block(_street(), "market_stalls")
	var cards: int = 0
	for p: ArenaStation.Prop in block.station.props:
		var card: Rect2 = GauntletLandmarks.card_rect(block, p)
		if p.kind == "wall_high":
			assert_false(card.has_area(), "a wall lies flat")
			continue
		cards += 1
		if p.kind == "cover_high":
			assert_lt(card.position.y, p.at.y - p.size.y * 0.5, "over the far edge")
		assert_almost_eq(card.end.y, p.at.y + p.size.y * 0.5, 0.05)
	assert_eq(cards, 5)


func test_a_barrier_and_a_pier_hide_nobody() -> void:
	var street: GauntletStreet = _street()
	for id: String in ["barricade_line", "underpass"]:
		var block: GauntletSegment = _block(street, id)
		for p: ArenaStation.Prop in block.station.props:
			assert_false(GauntletLandmarks.card_rect(block, p).has_area(), id)


func test_the_outline_lies_on_the_card() -> void:
	var area: Rect2 = Rect2(100.0, 50.0, 64.0, 96.0)
	for art: String in ["market_stall", "newsstand", "dumpster", "dock_oil_drums"]:
		var lines: Array[PackedVector2Array] = GauntletPropArt.outline(art, area)
		assert_gt(lines.size(), 0, art)
		var box: Rect2 = Rect2(lines[0][0], Vector2.ZERO)
		for line: PackedVector2Array in lines:
			for at: Vector2 in line:
				box = box.expand(at)
		assert_true(area.grow(1.0).encloses(box), art)
		assert_gt(box.get_area(), area.get_area() * 0.8, art)


func test_off_nothing_is_mounted_and_on_the_copy_lies_under_every_body() -> void:
	var view: ViewMode = ViewMode.shared()
	var was: bool = view.occlude
	view.occlude = true
	var layer: Node2D = Node2D.new()
	add_child_autofree(layer)
	var ground: GauntletFloor = GauntletFloor.new()
	ground.street = _street()
	autofree(ground)
	LaunchArgs.parse(PackedStringArray([GauntletPropFront.FLAG + "=off"]))
	GauntletPropFront.mount(layer, ground)
	assert_eq(layer.get_child_count(), 0)
	LaunchArgs.parse(PackedStringArray([GauntletPropFront.FLAG + "=on"]))
	GauntletPropFront.mount(layer, ground)
	assert_eq(layer.get_child_count(), 2)
	var copy: BackBufferCopy = layer.get_child(0) as BackBufferCopy
	var front: GauntletPropFront = layer.get_child(1) as GauntletPropFront
	assert_lt(copy.z_index, RenderLayers.z(&"actors"))
	var top: int = RigDepthSort.STEP * (RigDepthSort.MAX_LEVEL + 1)
	assert_gt(front.z_index, RenderLayers.z(&"actors") + top - 1, "over the top band of bodies")
	assert_lt(front.z_index, RenderLayers.z(&"vehicles"))
	assert_true(front.hits().is_empty())
	LaunchArgs.parse(PackedStringArray())
	view.occlude = was


func test_a_wreck_behind_a_stall_is_behind_it_until_it_stands_again() -> void:
	var nobody: Array[Fighter] = []
	var robot: Fighter = Fighter.new()
	robot.id = 7
	robot.pos = Vector2(3.0, -1.0)
	robot.hp = 0
	var foes: Array[Fighter] = [robot]
	var fallen: StreetFallen = StreetFallen.new()
	fallen.step(foes, Vector2.ZERO)
	var stall: Rect2 = GauntletFrontage.px(Rect2(2.0, -2.0, 2.0, 3.0))
	assert_true(fallen.behind(0.0, stall))
	assert_false(fallen.behind(-1.5, stall), "he lies before it")
	fallen.step(nobody, Vector2.ZERO)
	assert_true(fallen.behind(0.0, stall), "the fight has let him go, his wreck lies on")
	robot.hp = 10
	fallen.step(foes, Vector2.ZERO)
	assert_false(fallen.behind(0.0, stall))
