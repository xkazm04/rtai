class_name TorqueTellFront
extends RefCounted
## n40 bossart (render only, `--bossart-n40`): Torque is Rivet's size and fights in a clinch, and
## the camera looks down Rivet's back: with Rivet a step in front, Rivet's body covers his tell.
## While he tells or strikes and Rivet overlaps him from the front, his card is drawn over Rivet
## (the depth sort's FRONT_Z) instead of under him: the blow's information wins over the depth.
## Between blows the sort is TorqueBodyView.depth's.

## Rivet overlaps him from the front: up to this far nearer the camera and this far aside (m).
const FRONT_M: float = 1.8
const SIDE_M: float = 1.2


static func z(f: BossFight, hero: Vector2, walls: ArenaWalls) -> int:
	var own: int = TorqueBodyView.depth(f.body.pos, hero, walls)
	if not BossArtN40.on() or own >= TorqueBodyView.FRONT_Z:
		return own
	return TorqueBodyView.FRONT_Z if telling_behind(f, hero) else own


## He is in a tell or a live blow with Rivet in front of him, covering him.
static func telling_behind(f: BossFight, hero: Vector2) -> bool:
	if f.state != BossFight.State.WINDUP and f.state != BossFight.State.ACTIVE:
		return false
	var d: Vector2 = hero - f.body.pos
	return d.y > 0.0 and d.y <= FRONT_M and absf(d.x) <= SIDE_M
