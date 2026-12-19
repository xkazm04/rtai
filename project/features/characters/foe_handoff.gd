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


## A reduced-rate rig can skip posing while its card is still drawn. Preserve
## that card until it leaves the picture, yielding to any newly drawn rig.
func retain(actor_id: int, step: FoeSupport) -> void:
	if not _drawn.has(actor_id):
		_drawn[actor_id] = step


func follow(contact: StreetCopWalk.Contact, actor_id: int, brace: bool = false) -> void:
	if contact.support == null:
		var step: FoeSupport = _previous.get(actor_id)
		if step != null and step.book.strip == contact.path:
			contact.support = step
			contact.registered.marks = step.book.marks
		else:
			var book: FoeSupportProfile = FoeSupportProfile.cast(contact.path, contact.registered)
			contact.support = FoeSupport.new(book)
			if step != null:
				contact.support.change_gait(step)
	contact.support.brace(brace)
	_drawn[actor_id] = contact.support
