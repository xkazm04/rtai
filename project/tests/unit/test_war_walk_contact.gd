extends GutTest

var _mode: ViewMode
var _card: Sprite2D
var _contact: WarWalkContact


func before_each() -> void:
	_mode = ViewMode.shared()
	ViewMode.select("combo")
	_contact = WarWalkContact.new()
	_card = autofree(Sprite2D.new())
	_card.hframes = 5
	_card.vframes = 8
	_card.scale = Vector2(0.35, 0.41)


func after_each() -> void:
	ViewMode._shared = _mode


func test_both_pads_hold_at_both_pitches_through_every_mirrored_drawing() -> void:
	for pitch: String in ["p55", "p70"]:
		ViewMode.shared().art = pitch
		_card.texture = StreetStrips.get_tex(
			RigHeadCard.ART_DIR + pitch + "/" + CastWarAnchors.EIGHT
		)
		for octant: int in 8:
			var motion: Vector2 = Vector2.RIGHT.rotated(octant * TAU / 8.0)
			_check_cycle(motion, pitch)


func _check_cycle(motion: Vector2, pitch: String) -> void:
	var face: Vector2i = RigHeadCard.frame_of(motion.angle())
	var dots: Array[Vector4] = CastWarAnchors.EIGHT55 if pitch == "p55" else CastWarAnchors.EIGHT70
	var landing: Vector2
	for stride: int in 16:
		var row: int = posmod(stride, 8)
		var prev: Vector2 = _card.position
		var ground: Vector2 = Vector2(40, 80) + motion * stride * 6.7
		_card.position = ground
		_card.frame_coords = Vector2i(0, row)
		_card.flip_h = false
		_contact.place(_card, stride, motion, prev)
		assert_eq(_card.frame_coords, Vector2i(face.x, row))
		assert_eq(_card.flip_h, face.y != 0)
		var ink: Vector4 = dots[face.x * 8 + row]
		var offset: Vector2 = Vector2(-ink.x if face.y else ink.x, ink.y) * _card.scale
		if posmod(stride, 4) == 0:
			landing = ground + offset
		assert_almost_eq(_card.position + offset, landing, Vector2.ONE * 0.001)


func test_standing_attack_four_row_walk_and_off_release_the_foot() -> void:
	_card.texture = StreetStrips.get_tex(RigHeadCard.ART_DIR + "p70/" + CastWarAnchors.EIGHT)
	for release: String in ["standing", "attack", "four", "off"]:
		_card.vframes = 8
		_contact._enabled = true
		_card.position = Vector2.ZERO
		_contact.place(_card, 0, Vector2.LEFT, Vector2.ZERO)
		_card.position = Vector2(34, 20)
		_card.frame_coords = Vector2i.ZERO
		_card.flip_h = false
		_card.vframes = 4 if release == "four" else 8
		_contact._enabled = release != "off"
		var motion: Vector2 = Vector2.ZERO if release == "standing" else Vector2.RIGHT
		_contact.place(_card, -1 if release == "attack" else 1, motion, Vector2.ZERO)
		assert_eq(_card.frame_coords, Vector2i.ZERO)
		assert_eq(_card.position, Vector2(34, 20))
		_card.vframes = 8
		_contact._enabled = true
		_card.position = Vector2(60, 10)
		_contact.place(_card, 2, Vector2.LEFT, Vector2.ZERO)
		assert_eq(_card.position, Vector2(60, 10), release)


func test_turn_and_pitch_change_each_land_on_the_current_drawing() -> void:
	ViewMode.shared().art = "p70"
	_card.texture = StreetStrips.get_tex(RigHeadCard.ART_DIR + "p70/" + CastWarAnchors.EIGHT)
	_contact.place(_card, 0, Vector2.RIGHT, Vector2.ZERO)
	_card.frame_coords.y = 1
	_card.position = Vector2(5, 6)
	_contact.place(_card, 1, Vector2.LEFT, Vector2.ZERO)
	assert_eq(_card.position, Vector2(5, 6), "turn within the same stance")
	ViewMode.shared().art = "p55"
	_card.texture = StreetStrips.get_tex(RigHeadCard.ART_DIR + "p55/" + CastWarAnchors.EIGHT)
	_card.frame_coords.y = 2
	_card.position = Vector2(8, 10)
	_contact.place(_card, 2, Vector2.LEFT, Vector2(5, 6))
	assert_eq(_card.position, Vector2(8, 10), "camera pitch change during that stance")
