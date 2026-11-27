class_name RiotCardShield
extends RefCounted
## A riot cop's shield as drawn by the arena's fallback sprite. A feed row can be undrawn.

var rigs: CharacterRigs


func blocks(f: Fighter, dir: Vector2, weapon: StringName, guns: WeaponTable) -> bool:
	# Negative travel along the facing axis is the same front half as ReactTable.reaction_for.
	if f.archetype != &"riot_cop" or f.facing.dot(dir) >= 0.0:
		return false
	var spec: WeaponSpec = guns.weapons.get(weapon)
	if (
		weapon != RivetCarry.RIFLE
		and (spec == null or spec.kind not in [WeaponSpec.Kind.BULLET, WeaponSpec.Kind.BOLT])
	):
		return false
	return _visible_card(f.id) != null


## An upright sheet is anchored at the boots. Its middle puts the fan on the painted slab.
## The flat sprite is centred on the fighter and uses the ground-plane face offset alone.
func face_lift(id: int) -> Vector2:
	var card: Sprite2D = _visible_card(id)
	if card == null or card.centered:
		return Vector2.ZERO
	return Vector2(0.0, card.get_rect().get_center().y * card.scale.y)


func _visible_card(id: int) -> Sprite2D:
	if rigs == null or rigs.rig_for(id) != null:
		return null
	for child: Node in rigs.get_children():
		if child is ArenaWaveCards:
			var card: Sprite2D = (child as ArenaWaveCards).card_for(id)
			if card != null and card.is_visible_in_tree():
				return card
	return null
