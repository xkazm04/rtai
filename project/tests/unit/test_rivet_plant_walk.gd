extends GutTest
## n45 gun-steps: the planted boot on the four-drawing walks with a small gun out.

const GUNS: Array[StringName] = [&"pistol", &"gloria", &"machine_pistol"]
const VIEWS: Array[String] = ["tilt", "tilt70"]
## 3 cm in world px.
const STILL_PX: float = CharacterRigs.PX_PER_M * 0.03

var _was: StringName


func before_all() -> void:
	_was = ViewMode.shared().id
	# Gloria and the machine pistol walk at the boss pitch only with his armed body drawn.
	var on: PackedStringArray = ["--halves-n43=on", "--stand-n44=on"]
	for flag: String in [RivetPlant.FLAG, RivetArmedBody.FLAG]:
		var added: bool = on.append(flag + "=on")
		assert(not added)
	LaunchArgs.parse(on)


func after_all() -> void:
	ViewMode.select(_was)
	LaunchArgs.parse(PackedStringArray())


func test_a_gun_walk_keeps_its_boot_on_one_point_sideways() -> void:
	for view: String in VIEWS:
		ViewMode.select(view)
		for gun: StringName in GUNS:
			for move: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
				var walk: Vector2 = _walk(gun, move)
				var what: String = "%s %s %s" % [view, gun, move]
				assert_gt(walk.y, 0.0, what + " bent")
				assert_between(walk.x, 0.0, STILL_PX, what + " px a step")


func test_a_gun_walk_down_a_diagonal_keeps_its_drawn_legs() -> void:
	for view: String in VIEWS:
		ViewMode.select(view)
		for gun: StringName in GUNS:
			for move: Vector2 in [Vector2(1, 1), Vector2(-1, 1)]:
				var walk: Vector2 = _walk(gun, move.normalized())
				assert_eq(walk.y, 0.0, "%s %s %s bent" % [view, gun, move])


## x: the most the drawn sole moves over the ground while one boot holds (world px);
## y: the ticks the walk was bent.
func _walk(gun: StringName, move: Vector2) -> Vector2:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child_autofree(layer)
	var tile: WalkSlideTile = WalkSlideTile.new()
	layer.add_child(tile)
	tile.setup(layer, Vector2i.ZERO, 1.8, true, 64)
	RivetFrames.publish(tile.rig, gun, null)
	tile._command.move = move
	tile._command.aim = move
	tile.rig.snap_facing(move.angle())
	var spans: Array[Rect2] = []
	var leg: int = -1
	var bent: int = 0
	for tick: int in 150:
		assert_true(tile.advance(false))
		var card: Sprite2D = tile.rig.head_card
		var bend: RivetSoleSheet = RivetPlant.bend(tile.rig)
		if tick < 40 or bend == null or card.hframes != 4:
			continue
		bent += 1
		var at: Vector2 = _sole(card) + bend._shift
		if card.frame >> 1 != leg:
			leg = card.frame >> 1
			spans.append(Rect2(at, Vector2.ZERO))
		spans[-1] = spans[-1].expand(at)
	var most: float = 0.0
	for span: Rect2 in spans.slice(1, -1):
		most = maxf(most, span.size.length())
	return Vector2(most, bent)


## Where the drawing on `card` has its supporting sole, in the world.
func _sole(card: Sprite2D) -> Vector2:
	var soles: PackedVector4Array = RivetSoles.of(RivetPaint.sheet_of(card))
	var cell: Vector2i = card.frame_coords
	@warning_ignore("integer_division")
	var half: int = [1, 2, 5, 6].find(cell.y) * 2 + cell.x / 2
	var sole: float = soles[half][cell.x % 2] * (-1.0 if cell.y > 4 else 1.0)
	return card.global_transform * Vector2(sole, 0.0)
