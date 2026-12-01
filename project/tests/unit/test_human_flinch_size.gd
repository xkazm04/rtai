extends GutTest
## Measure the visible silhouette on the production near-card scale at 64 px/m.
## The launcher rises above the helmet; its measured crown offset is a fraction of the ink box.
const ROCKET_WALK70: Array[float] = [0.115, 0.102, 0.06, 0.0, 0.011]
const ROCKET_WALK55: Array[float] = [0.029, 0.065, 0.0, 0.0, 0.0]
const ROCKET_HIT_CROWN: Array[float] = [0.33, 0.32, 0.34, 0.335, 0.345]
## n36 shapes C1: the contractor's shoulder-carried rifle rises above his brim on the walk (not on
## the flinch, where he holds it to fire); the hat's crown is this fraction of the ink box down.
const CONTRACTOR_WALK70: Array[float] = [0.089, 0.071, 0.064, 0.064, 0.048]
const CONTRACTOR_WALK55: Array[float] = [0.071, 0.076, 0.062, 0.077, 0.068]
const RIOT_BOOT: Array[Vector2] = [
	Vector2(0.34, 0.54),
	Vector2(0.43, 0.6),
	Vector2(0.34, 0.5),
	Vector2(0.46, 0.71),
	Vector2(0.38, 0.7)
]


func _cell(card: Sprite2D, col: int, row: int) -> Image:
	var sheet: Image = card.texture.get_image()
	if sheet.is_compressed():
		assert_eq(sheet.decompress(), OK)
	var size: Vector2i = sheet.get_size() / Vector2i(card.hframes, card.vframes)
	return sheet.get_region(Rect2i(Vector2i(col, row) * size, size))


func _marks(card: Sprite2D, kind: StringName, col: int, hit: bool) -> Vector2:
	var image: Image = _cell(card, col, 0 if hit else StreetWalkerCards.STAND_FRAME)
	var box: Rect2i = image.get_used_rect()
	var crown: float = box.position.y
	var sole: float = box.end.y
	if kind == &"rocket_trooper":
		var walk: Array[float] = ROCKET_WALK55 if ViewMode.shared().art == "p55" else ROCKET_WALK70
		crown += box.size.y * (ROCKET_HIT_CROWN[col] if hit else walk[col])
	if kind == &"contractor" and not hit:
		var held: Array[float] = (
			CONTRACTOR_WALK55 if ViewMode.shared().art == "p55" else CONTRACTOR_WALK70
		)
		crown += box.size.y * held[col]
	if kind == &"riot_cop" and not hit:
		if col == 0 and ViewMode.shared().art == "p70":
			crown += 4.0  # Baton above the front-facing helmet.
		var window: Vector2 = RIOT_BOOT[col]
		var boot := Rect2i(
			box.position.x + int(box.size.x * window.x),
			0,
			int(box.size.x * (window.y - window.x)),
			image.get_height()
		)
		sole = image.get_region(boot).get_used_rect().end.y
	return Vector2(crown + card.offset.y, sole + card.offset.y) * card.global_scale.y


func _check(kind: StringName, dir: String) -> void:
	var rig: CutRig = autofree(CutRig.new())
	rig.body = Node2D.new()
	rig.add_child(rig.body)
	var card: Sprite2D = Sprite2D.new()
	rig.body.add_child(card)
	rig.head_card = card
	card.hframes = RigHeadCard.FRAMES
	var sheets: CastCards.Sheets = CastCards.current(kind)
	var walk: String = dir + CastRiotAnchors.WALK
	var strip: String = dir + HumanCardFlinch.BRACE
	if sheets != null:
		var pose := CastCardPose.new()
		pose.actor_id = rig.actor_id
		pose.sheets = sheets
		assert_true(pose.bind(rig))
		walk = sheets.walk
		strip = dir + HumanCardFlinch.SHOOTERS[kind]
	StreetWalkerCards._build(rig, card, walk)
	StreetWalkerCards.place(rig, card)
	var stand: Array[Vector2] = []
	for col: int in RigHeadCard.FRAMES:
		stand.append(_marks(card, kind, col, false))
	StreetWalkerCards._build(rig, card, strip)
	StreetWalkerCards.place(rig, card)
	for col: int in RigHeadCard.FRAMES:
		var hit: Vector2 = _marks(card, kind, col, true)
		var ratio: float = (hit.y - hit.x) / (stand[col].y - stand[col].x)
		var label: String = "%s %s facing %d" % [kind, ViewMode.shared().art, col]
		assert_almost_eq(ratio, 1.0, 0.055, label + " crown to boot")
		assert_almost_eq(hit.y, stand[col].y, 3.0 * SimConst.PX_PER_M / 64.0, label + " boot line")


func test_equipped_body_height_and_sole_survive_a_hit_at_both_pitches() -> void:
	var old: ViewMode = ViewMode.shared()
	for mode: String in ["tilt70", "tilt"]:
		ViewMode.select(mode)
		var dir: String = StreetWalkerCards.DIR + ViewMode.shared().art + "/"
		for kind: StringName in [&"contractor", &"rocket_trooper", &"riot_cop"]:
			_check(kind, dir)
	ViewMode._shared = old
