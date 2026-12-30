class_name KillLying
extends RefCounted
## n45 dead-stand (render only): a man killed as he lies keeps lying. A signature kill's body copy
## began on its feet whatever he did: one thrown down by a rocket and finished with the baton stood
## up to be shocked. His copy is his own card as last drawn, so here it stays as it is: no fall
## cells and no pose track, only the kill's shove along the street. Its marks run along the body.

const META: StringName = &"kill_lies"
## The lying head's distance from the cell's centre, of the standing height.
const HEAD_K: float = 0.45


## Notes on the body copy which way the head of a man who lies points.
static func tag(rig: CutRig, body: Node2D) -> void:
	if rig == null or not StreetKnockdown.down(rig) or not StreetWalkerCards.hides_parts(rig):
		return
	if StreetFallBetween.is_fall_card(rig.head_card):
		body.set_meta(META, StreetFallBetween.head_of(rig.head_card))


## The way his head lies (ZERO: he stood).
static func of(body: Node2D) -> Vector2:
	return body.get_meta(META, Vector2.ZERO) if body != null else Vector2.ZERO


static func pose(d: KillNewStyles.Death, age: int, ppm: float) -> void:
	var shoved: float = clampf(KillTrack.sample(d.extra.track, age).z, 0.0, 1.0)
	d.lay.transform = Transform2D(0.0, d.dir * d.extra.slide_m * ppm * shoved)
	d.xf = d.root.transform * d.lay.transform
	d.feet_px = d.xf * d.feet
	d.head_px = d.xf * (d.feet + d.lies * d.height * HEAD_K)
