class_name FoeGunnerMuzzle
extends RefCounted
## n45 (`--gunner-tell-n45`, render only): the gunner's drawn shells leave the drawn cannon. The
## fight's round starts at his middle and flies along the ground line; the braced cannon is a metre
## above it and longer. The card publishes where its muzzle is, a round is drawn from there and is
## on its own line again CONVERGE_M further on (as Rivet's rounds do, ShotLift.to_muzzle).
## Nothing is published with the switch off.

const CONVERGE_M: float = 2.2
## The muzzle in the drawing of a shell leaving, texels from the ground point, by drawn facing.
const TIP_70: Array[Vector2] = [
	Vector2(-43, -14), Vector2(38, -26), Vector2(108, -110), Vector2(108, -160), Vector2(-42, -196)
]
const TIP_55: Array[Vector2] = [
	Vector2(-33, -8), Vector2(17, -35), Vector2(87, -120), Vector2(102, -166), Vector2(-37, -204)
]

## By fighter id: the muzzle from his ground point, and how far ahead of that point the fight
## starts a round (all metres; the actors' layer and the effects' share the ground and its tilt).
static var _at: Dictionary[int, Vector3] = {}


static func publish(card: Sprite2D, h: Fighter) -> void:
	var tips: Array[Vector2] = TIP_55 if "/p55/" in card.texture.resource_path else TIP_70
	var tip: Vector2 = tips[card.frame_coords.x]
	tip.x = -tip.x if card.flip_h else tip.x
	var from: Vector2 = card.transform * tip / SimConst.PX_PER_M - h.pos
	_at[h.id] = Vector3(from.x, from.y, h.radius_m + ConductorShells.MUZZLE_M)


## What to add to the drawn place of round `s`, in metres; `lift` is what already is.
static func pull(s: Shot, lift: Vector2) -> Vector2:
	var left: float = clampf(1.0 - s.origin.distance_to(s.pos) / CONVERGE_M, 0.0, 1.0)
	return to_tip(s, lift) * left if left > 0.0 else Vector2.ZERO


## From where the fight starts round `s` (lifted by `lift`) to the drawn muzzle, metres.
static func to_tip(s: Shot, lift: Vector2) -> Vector2:
	if not _at.has(s.shooter_id) or s.from_rivet or s.weapon != ConductorShells.WEAPON:
		return Vector2.ZERO
	var at: Vector3 = _at[s.shooter_id]
	return Vector2(at.x, at.y) - s.vel.normalized() * at.z - lift


## Forgets every muzzle (a test, a new fight).
static func reset() -> void:
	_at.clear()
