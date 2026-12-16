class_name FoeFootprint
extends RefCounted
## Both the selected rig and the simpler off-pool card use the same world-space solver.
const SOLE: StringName = &"contact_sole"


## Follow-up poses can rotate about exactly the shoe that is carrying the weight.
## This is card-local after mirroring. Never expose a heel from a previous drawing.
static func publish(card: Sprite2D, support: FoeSupport = null) -> void:
	if support != null and support.book.grounded(support.face.x, support.row):
		var ink: Vector4 = support.book.ink(support.face, support.row)
		card.set_meta(SOLE, Vector2(ink.x, ink.y))
	elif card.has_meta(SOLE):
		card.remove_meta(SOLE)


static func pin(contact: StreetCopWalk.RigContact) -> void:
	if not contact.pinned or not contact.sprite.is_inside_tree():
		return
	contact.sprite.global_transform = contact.placed
	if contact.history != null and contact.support != null and contact.sprite.is_visible_in_tree():
		contact.history.retain(contact.actor, contact.support)


static func plant(rig: CutRig, card: Sprite2D) -> void:
	if not card.has_meta(StreetCopWalk.CONTACT):
		return
	var contact: StreetCopWalk.RigContact = card.get_meta(StreetCopWalk.CONTACT)
	contact.history = rig.contact_steps
	var active: bool = rig.contact_steps != null and contact.registered != null
	if not active and contact.support != null:
		publish(card)
		contact.reset()
	var idle: bool = not active and rig.speed_now <= StreetWalkerCards.MOVING
	if contact.actor != rig.actor_id or idle:
		contact.reset()
		contact.actor = rig.actor_id
		contact.pinned = false
	if idle:
		return
	var facing := Vector2i(card.frame_coords.x, int(card.flip_h))
	if active:
		var brace: bool = rig.aim_tell and rig.speed_now <= StreetWalkerCards.MOVING
		rig.contact_steps.follow(contact, rig.actor_id, brace)
		card.global_transform = place(
			contact, rig.global_position, facing, card.global_scale, rig.vel_in / SimClock.TICK_RATE
		)
		publish(card, contact.support)
	else:
		CastCardPose.prime_rig_contact(rig, contact)
		card.global_transform = contact.place(
			rig.global_position, facing, card.global_scale, SimConst.PX_PER_M
		)
	card.frame_coords.y = posmod(contact.cell, contact.drawings)
	contact.pinned = true


static func place(
	contact: StreetCopWalk.Contact, at: Vector2, facing: Vector2i, scale_px: Vector2, hint: Vector2
) -> Transform2D:
	var pose: StreetPatrolPose = contact.registered
	if contact.support == null:
		contact.support = FoeSupport.new(FoeSupportProfile.cast(contact.path, pose))
	var support: FoeSupport = contact.support
	contact.placed = support.draw(at, facing, scale_px, hint)
	contact.last = at
	contact.face = facing
	contact.cell = support.row
	contact.travel = support.travel
	pose.face = facing.x
	pose.row = support.row
	return contact.placed


static func detach(contact: StreetCopWalk.Contact) -> void:
	if contact.support == null:
		return
	contact.registered.marks = contact.support.book.original
	contact.support = null
