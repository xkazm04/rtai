class_name VaultHulls
extends RefCounted
## Cars that lie off their kerb, for Rivet's vault (n45 --street-wrecks-n45 fills it; null
## otherwise). A thrown wreck lies at any angle, so it is asked in its own frame, at the size it is
## drawn and solid at. He goes over it by the rules of a parked car: across, never along.

const KIND: String = "car_wreck"
const BODY: Rect2 = Rect2(-VehicleCover.HALF, VehicleCover.HALF * 2.0)
## A body pushed out of a turned hull rests on it to within this.
const REST_M: float = 0.02

var frames: Array[Transform2D] = []
## The upright pieces that stand for these cars elsewhere: not asked again as boxes.
var pieces: Dictionary[Rect2, bool] = {}


func lay(frame: Transform2D, boxes: Array[Rect2]) -> void:
	frames.append(frame)
	for box: Rect2 in boxes:
		pieces[box] = true


## The Contact bits of the hulls a circle touches; the one `hit` goes over is the target.
func contacts(p: Vector2, r: float, hit: VaultProbe.Hit) -> int:
	var mask: int = 0
	for frame: Transform2D in frames:
		var at: Vector2 = frame.affine_inverse() * p
		if at.distance_to(at.clamp(BODY.position, BODY.end)) < r - REST_M:
			var target: bool = hit != null and hit.over_hull and hit.hull == frame
			mask |= VaultProbe.Contact.TARGET if target else VaultProbe.Contact.OTHER
	return mask


## Way in, way out and squareness of a ray through `frame`'s hull grown by `by` (INF = misses).
static func through(p: Vector2, dir: Vector2, frame: Transform2D, by: float = 0.0) -> Vector3:
	var inv: Transform2D = frame.affine_inverse()
	return VaultProbe._interval(inv * p, inv.basis_xform(dir), BODY.grow(by))


## Writes the first hull nearer than `before` and within `near_m` into `hit`. False = none.
func first(p: Vector2, dir: Vector2, r: float, near: Vector2, hit: VaultProbe.Hit) -> bool:
	var best: Vector3 = Vector3(near.x, INF, 0.0)
	for frame: Transform2D in frames:
		var ray: Vector3 = through(p, dir, frame)
		if ray.x < best.x and ray.x * ray.z <= near.y:
			best = ray
			hit.over_hull = true
			hit.hull = frame
	if not hit.over_hull:
		return false
	hit.entry = p + dir * best.x
	hit.depth = best.y - best.x
	hit.square = best.z
	hit.kind = KIND
	hit.box = hit.hull * BODY
	hit.landing = p + dir * through(p, dir, hit.hull, r + 0.001).y
	return true


## Is another hull than the one he goes over in the way to `end`?
func bars(p: Vector2, r: float, end: Vector2, hit: VaultProbe.Hit) -> bool:
	for frame: Transform2D in frames:
		if hit.over_hull and frame == hit.hull:
			continue
		if through(p, p.direction_to(end), frame, r - REST_M).x <= p.distance_to(end):
			return true
	return false


## `boxes` without the pieces of these hulls: the solids a press asks one by one.
func others(boxes: Dictionary[Rect2, String]) -> Dictionary[Rect2, String]:
	var out: Dictionary[Rect2, String] = boxes.duplicate()
	for box: Rect2 in pieces:
		@warning_ignore("return_value_discarded")
		out.erase(box)
	return out
