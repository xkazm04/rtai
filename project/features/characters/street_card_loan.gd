class_name StreetCardLoan
extends RefCounted
## n45: one frame of another drawing on a street card. What the card showed is kept and put back
## before its owner steps it again, so the walk underneath runs on as if nobody had touched it.

var _card: Sprite2D
var _sheet: Texture2D
var _frames: Vector2i
var _cell: Vector2i
var _mirror: bool
var _offset: Vector2
var _base: Transform2D
var _contact: StreetCopWalk.RigContact
var _placed: Transform2D


## Where the card is drawn: a planted walk card is put there only at draw time (RigContact.pin).
static func placed_of(card: Sprite2D) -> Transform2D:
	var contact: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT, null)
	return contact.placed if contact != null and contact.pinned else card.global_transform


func take(card: Sprite2D) -> void:
	_card = card
	_sheet = card.texture
	_frames = Vector2i(card.hframes, card.vframes)
	_cell = card.frame_coords
	_mirror = card.flip_h
	_offset = card.offset
	_base = card.transform
	_contact = card.get_meta(StreetCopWalk.CONTACT, null)
	if _contact != null:
		_placed = _contact.placed


func place(at: Transform2D) -> void:
	_card.global_transform = at
	if _contact != null:
		_contact.placed = at


func give_back() -> void:
	if is_instance_valid(_card):
		_card.texture = _sheet
		_card.hframes = _frames.x
		_card.vframes = _frames.y
		_card.frame_coords = _cell
		_card.flip_h = _mirror
		_card.offset = _offset
		_card.transform = _base
		if _contact != null:
			_contact.placed = _placed
	_card = null
	_contact = null
