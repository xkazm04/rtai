extends GutTest
## n45 gun-steps: the planted boot on the four-drawing walk with a pistol out.


func test_a_gun_walk_keeps_its_boot_on_one_point_sideways_and_is_left_alone_diagonally() -> void:
	var was: StringName = ViewMode.shared().id
	LaunchArgs.parse(PackedStringArray(["--halves-n43=on", RivetPlant.FLAG + "=on"]))
	for view: String in ["tilt", "tilt70"]:
		ViewMode.select(view)
		for gun: StringName in [&"pistol"]:  # Gloria and the machine pistol: by film only
			for move: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
				var slid: float = _walk_slide(gun, move)
				# leftward the step length is the general one, not the drawn one: 4.3 px at tilt70
				assert_between(
					slid,
					0.0,
					3.0 if move == Vector2.RIGHT else 5.0,
					"%s %s %s px a step" % [view, gun, move]
				)
			assert_eq(_walk_slide(gun, Vector2(1, 1).normalized()), -1.0, "diagonal untouched")
	ViewMode.select(was)
	LaunchArgs.parse(PackedStringArray())


## The most the drawn sole of a walking gunman moves over the ground while one boot holds, in
## world px; -1 when the walk was never bent.
func _walk_slide(gun: StringName, move: Vector2) -> float:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child_autofree(layer)
	var tile: WalkSlideTile = WalkSlideTile.new()
	layer.add_child(tile)
	tile.setup(layer, Vector2i.ZERO, 1.8, true, 64)
	RivetFrames.publish(tile.rig, gun, null)
	tile._command.move = move
	tile._command.aim = move
	tile.rig.snap_facing(move.angle())
	var spans: Array[Vector2] = []
	var leg: int = -1
	for tick: int in 150:
		assert_true(tile.advance(false))
		var card: Sprite2D = tile.rig.head_card
		var bend: RivetSoleSheet = RivetPlant.bend(tile.rig)
		if tick < 40 or bend == null or card.hframes != 4:
			continue
		var soles: PackedVector4Array = RivetSoles.of(RivetPaint.sheet_of(card))
		var row: int = card.frame_coords.y
		@warning_ignore("integer_division")
		var half: int = [1, 2, 5, 6].find(row) * 2 + card.frame_coords.x / 2
		var sole: float = soles[half][card.frame_coords.x % 2] * (-1.0 if row > 4 else 1.0)
		var at: float = (card.global_transform * Vector2(sole, 0.0) + bend._shift).x
		if card.frame >> 1 != leg:
			leg = card.frame >> 1
			spans.append(Vector2(at, at))
		spans[-1] = Vector2(minf(spans[-1].x, at), maxf(spans[-1].y, at))
	var most: float = -1.0
	for span: Vector2 in spans.slice(1, -1):
		most = maxf(most, span.y - span.x)
	return most
