class_name StreetCower
extends RefCounted
## A startled pedestrian on a whole-figure card (n43 street). The cower and the trip were made for
## the view from straight above: they shrink the parts and shove the head, and on a card that
## StreetWalkerHit has already moved this came out as a person at half size off his own shadow.
## Here the card keeps its place and only ducks, about the boots.

const KINDS: Array[StringName] = [&"cower", &"trip"]
const DUCK: float = 0.14


static func keeps(rig: CutRig, kind: StringName) -> bool:
	return KINDS.has(kind) and StreetWalkerCards.hides_parts(rig) and StreetLife.on()


## The card on the walker's own spot, where his shadow is (the hop moved only the figure), lower
## by the family's own envelope (its `scl` runs 1 .. 0.72).
static func ducked(react: HumanReact, rig: CutRig, placed: Transform2D) -> Transform2D:
	var e: float = clampf((1.0 - react.scl.y) / 0.28, 0.0, 1.0)
	placed.origin = rig.global_position
	return placed.scaled_local(Vector2(1.0, 1.0 - DUCK * e))
