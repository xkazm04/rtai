class_name KronkWeight
extends RefCounted
## What Kronk's weight does to the screen (render only): a footfall kicks the camera down a few
## px, harder the nearer Rivet stands. It goes through the view's FeelCam (found up the tree by
## its property, so this file names no boot class), inside the feel's own caps; nothing under
## --feel=off or reduced motion.

## The kick of a footfall beside Rivet, as the share of a hit FeelCam.hurt sizes its kick by.
const STEP_SHARE: float = 0.05
## Past this distance (m) a footfall is not felt.
const FELT_M: float = 26.0


## One footfall of `f`'s body this tick.
static func footfall(view: Node, f: BossFight, arena: CombatArena, weight: float = 1.0) -> void:
	var cam: FeelCam = feel_of(view)
	if cam == null or arena == null:
		return
	var near: float = 1.0 - clampf(arena.rivet.pos.distance_to(f.body.pos) / FELT_M, 0.0, 1.0)
	if near <= 0.0:
		return
	@warning_ignore("return_value_discarded")
	cam.hurt(STEP_SHARE * weight * near, 1.0, Vector2.DOWN, f.now())


## The FeelCam of the view `node` is drawn in, or null.
static func feel_of(node: Node) -> FeelCam:
	var n: Node = node.get_parent()
	while n != null:
		var cam: Variant = n.get(&"feel_cam")
		if cam is FeelCam:
			return cam
		n = n.get_parent()
	return null
