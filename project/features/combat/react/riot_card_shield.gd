class_name RiotCardShield
extends RefCounted
## A riot cop's shield as drawn by the arena's fallback sprite. A feed row can be undrawn.

var rigs: CharacterRigs


func blocks(f: Fighter, dir: Vector2, weapon: StringName, guns: WeaponTable) -> bool:
	if f.archetype != &"riot_cop" or not ReactTable.hits_front(f.facing.dot(dir)):
		return false
	return is_round(weapon, guns) and _visible_card(f.id) != null


## The blow's direction when a swing the sim blocked (MeleeLethal.BLOCK) hit a riot cop's front on
## his visible card (no full rig plays the shield family there); ZERO otherwise.
func swing_block(f: Fighter, arena: CombatArena) -> Vector2:
	var dir: Vector2 = (f.pos - arena.rivet.pos).normalized()
	var front: bool = f.archetype == &"riot_cop" and ReactTable.hits_front(f.facing.dot(dir))
	return dir if front and _visible_card(f.id) != null else Vector2.ZERO


static func is_round(weapon: StringName, guns: WeaponTable) -> bool:
	var spec: WeaponSpec = guns.weapons.get(weapon)
	return (
		weapon == RivetCarry.RIFLE
		or (spec != null and spec.kind in [WeaponSpec.Kind.BULLET, WeaponSpec.Kind.BOLT])
	)


## An upright sheet is anchored at the boots. Its middle puts the fan on the painted slab.
## The flat sprite is centred on the fighter and uses the ground-plane face offset alone.
func face_lift(id: int) -> Vector2:
	var rig: CutRig = rigs.rig_for(id) if rigs != null else null
	if rig != null and StreetWalkerCards.hides_parts(rig):
		var drawn: Sprite2D = rig.head_card
		return Vector2(
			0.0, drawn.to_global(drawn.get_rect().get_center()).y - rig.global_position.y
		)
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
