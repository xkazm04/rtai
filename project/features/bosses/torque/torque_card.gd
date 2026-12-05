class_name TorqueCard
extends FoeThugCardView
## Torque's standing body under a pitched view: the robot thug's facing card (CastCards
## `robot_thug`) at torque.json view.card_k of its size, posed from the fight (walk by distance
## travelled, the attack rows from his tells, the hit and fall sheets). A placeholder from existing
## parts until his own sheet is drawn. Lives in a holder at the cast's 32 px/m (SimConst).

## The tell's second half draws the sheet's lock row.
const LOCK_SHARE: float = 0.5

var size_k: float = 1.0


## One frame: the card for `f`'s body, scaled about its ground point.
func update_boss(f: BossFight) -> void:
	var h: Fighter = f.body
	var moved: bool = pose.previous.is_finite() and pose.previous != h.pos
	pose.actor_id = h.id
	pose.travel(h.pos)
	pose.hit_hold = HIT_HOLD_S
	pose.opens_on_hit = false
	pose.attack = boss_row(f)
	draw_pose(pose, h, moved, f.now())
	_hold_stop(moved, h)
	_shadow.follow(self, h.pos * SimConst.PX_PER_M)
	transform = Transform2D(transform.x * size_k, transform.y * size_k, transform.origin)


## The attack sheet's row for the fight's state: draw-back, lock, strike, recovery, or -1.
static func boss_row(f: BossFight) -> int:
	if f.attack == null:
		return -1
	match f.state:
		BossFight.State.WINDUP:
			var lock: int = ceili(float(f.attack.windup) * LOCK_SHARE)
			return CastCardPose.attack_frame(maxi(f.tell_left(), 1), lock, -1)
		BossFight.State.ACTIVE:
			return CastCardPose.attack_frame(0, 0, 0)
		BossFight.State.RECOVER:
			return CastCardPose.attack_frame(0, 0, f.t + 1)
	return -1
