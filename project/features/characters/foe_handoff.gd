class_name FoeHandoff
extends RefCounted
## One history per rig feed. A full rig and the simpler card can exchange places
## halfway through one boot plant. Retain the support across that single boundary,
## without keeping the retiring sprite, an acting pose or a previous hit alive.

var _previous: Dictionary[int, FoeSupport] = {}
var _drawn: Dictionary[int, FoeSupport] = {}


func begin() -> void:
	var swap: Dictionary[int, FoeSupport] = _previous
	_previous = _drawn
	_drawn = swap
	_drawn.clear()


func follow(contact: StreetCopWalk.Contact, actor_id: int) -> void:
	if contact.support == null:
		var step: FoeSupport = _previous.get(actor_id)
		if step != null and step.book.strip == contact.path:
			contact.support = step
			contact.registered.marks = step.book.marks
		else:
			var book: FoeSupportProfile = FoeSupportProfile.cast(contact.path, contact.registered)
			contact.support = FoeSupport.new(book)
	_drawn[actor_id] = contact.support
