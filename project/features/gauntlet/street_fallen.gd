class_name StreetFallen
extends RefCounted
## n45 who-nearer (render only): where the dead of a street or yard fight lie, whoever draws them.
## A killed robot is no figure of the cast any more: its wreck is drawn by RobotDeaths or KillView,
## a man the fight has let go by CorpseLinger, and GauntletPropFront asked the figures only. So the
## wreck behind a stall lay on its roof. Here the ground points are kept and asked instead.

## How far a lying body, its gun and its oil reach from its point: across, up the picture, down (m).
const REACH: Vector3 = Vector3(1.5, 1.9, 0.9)
## So far from Rivet a body is forgotten (m): past every kept one.
const FAR_M: float = 60.0

var _at: Dictionary[int, Vector2] = {}


## This frame's dead among `foes`, with Rivet at `near`; one who stands again is none.
func step(foes: Array[Fighter], near: Vector2) -> void:
	for h: Fighter in foes:
		if h.alive():
			@warning_ignore("return_value_discarded")
			_at.erase(h.id)
		else:
			_at[h.id] = h.pos
	for id: int in _at.keys():
		if _at[id].distance_to(near) > FAR_M:
			@warning_ignore("return_value_discarded")
			_at.erase(id)


## Does one lie behind a piece whose middle is at `mid_y` (m) and whose drawing is `area` (px)?
func behind(mid_y: float, area: Rect2) -> bool:
	for at: Vector2 in _at.values():
		if at.y < mid_y and GauntletFrontage.px(reach(at)).intersects(area):
			return true
	return false


static func reach(at: Vector2) -> Rect2:
	return Rect2(at - Vector2(REACH.x, REACH.y), Vector2(REACH.x * 2.0, REACH.y + REACH.z))
