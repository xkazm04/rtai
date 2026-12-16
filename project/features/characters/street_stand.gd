class_name StreetStand
extends RefCounted
## The long walk has no drawing with both boots under the hips. The original
## four-row sheet does. Keep the walk and its contact history for the next step.

const SLOT: StringName = &"street_stand"
const REST: int = 1
const SETTLE: int = 5
## Leave room for the first recovery step after the 18-tick flinch.
const AFTER_HIT: int = 24
## Registration of the standing figure relative to the walking cap and sole line.
## Coordinates precede the mirror and use source pixels at a cell height of 256.
const PLACE_55: Array[Vector2] = [Vector2(6, 6), Vector2(1, -2), Vector2(-6, -6)]
const PLACE_70: Array[Vector2] = [Vector2(6, 6), Vector2(10, -5), Vector2(16, -6)]
const MARK_55: Array[Vector2] = [Vector2(139, 170), Vector2(162, 135), Vector2(144, 118)]
const MARK_70: Array[Vector2] = [Vector2(158, 177), Vector2(188, 143), Vector2(156, 115)]

var _walk: Texture2D
var _rest: Texture2D
var _row: int
var _offset: Vector2
var _marker: Vector2


static func prepare() -> void:
	var art: String = ViewMode.shared().art
	if art in ["p55", "p70"]:
		StreetStrips.prefetch(StreetWalkerCards.DIR + art + "/" + StreetCopWalk.FOUR)


static func settle(card: Sprite2D, beat: StreetPerformancePose) -> void:
	if beat.still < SETTLE or beat.moving or (beat.hurt_age >= 0 and beat.hurt_age < AFTER_HIT):
		return
	if card.centered or card.region_enabled or card.vframes != 8 or card.hframes != 5:
		return
	# The front and rear drawings change height too much between the two sheets.
	if card.frame_coords.x not in [1, 2, 3]:
		return
	if card.texture.resource_path.get_file() != StreetCopWalk.EIGHT:
		return
	if not card.has_meta(SLOT):
		card.set_meta(SLOT, StreetStand.new())
	var pose: StreetStand = card.get_meta(SLOT)
	pose._draw(card)


static func release(card: Sprite2D) -> void:
	if card == null or not card.has_meta(SLOT):
		return
	var pose: StreetStand = card.get_meta(SLOT)
	if pose._walk == null:
		return
	if card.texture == pose._rest:
		card.texture = pose._walk
		card.vframes = 8
		card.frame_coords.y = pose._row
		card.offset = pose._offset
		var point: Node2D = card.get_node_or_null(CopAimGlint.MOUNT)
		if point != null:
			point.position = pose._marker
	pose._walk = null


func _draw(card: Sprite2D) -> void:
	if _walk != null:
		return
	_walk = card.texture
	_offset = card.offset
	_row = card.frame_coords.y
	var column: int = card.frame_coords.x
	var folder: String = _walk.resource_path.get_base_dir()
	var low: bool = folder.get_file() == "p55"
	_rest = StreetStrips.get_tex(folder + "/" + StreetCopWalk.FOUR)
	var width: float = _rest.get_width() / float(card.hframes)
	var shift: Vector2 = PLACE_55[column - 1] if low else PLACE_70[column - 1]
	if card.flip_h:
		shift.x = -shift.x
	card.texture = _rest
	card.vframes = 4
	card.frame_coords = Vector2i(column, REST)
	card.offset = Vector2(-width * 0.5, _offset.y) + shift
	var glint: Node2D = card.get_node_or_null(CopAimGlint.MOUNT)
	if glint != null:
		_marker = glint.position
		var mark: Vector2 = MARK_55[column - 1] if low else MARK_70[column - 1]
		if card.flip_h:
			mark.x = width - mark.x
		glint.position = card.get_rect().position + mark
