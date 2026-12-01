class_name CopDiagonalStep
extends RefCounted
## Roll the drawing about its planted sole, within the silhouette's total lean and stretch.


## Centre each contact between its painted depth and the near shoe at the cell feet line.
static func centre(marks: Array[Vector4], base: int, count: int) -> Vector2:
	var mean := Vector2.ZERO
	for index: int in range(base, base + count):
		mean += Vector2(marks[index].x, marks[index].y)
	return Vector2(mean.x, mean.y * 0.5) / count


## Backpedalling uses the same shoe in reverse through its four drawings. Choose at touchdown.
static func drawing(pose: StreetPatrolPose, cell: int, facing: Vector2i, travel: Vector2) -> int:
	if not pose.plants(facing.x):
		return cell
	var phase: int = posmod(cell, pose.half)
	if pose.new_stance:
		var ahead := Vector2(-1 if facing.y else 1, 1 if facing.x == 1 else -1).normalized()
		pose.reverse_contact = travel.dot(ahead) < -0.25
	return cell - phase + (pose.half - 1 - phase) if pose.reverse_contact else cell


## The diagonal plates have a shorter stride than the SWAT side walk.
static func drawing_metres(pose: StreetPatrolPose, column: int, side_step: float) -> float:
	return (
		minf(side_step, StreetPatrolAnchors.WALK_M)
		if pose != null and pose.plants(column)
		else side_step
	)


static func settle(
	pose: StreetPatrolPose, placed: Transform2D, local: Vector2, ppm: float, continuous: bool
) -> Transform2D:
	var ink: Vector4 = pose.marks[pose.face * pose.count + pose.row]
	var upright := Vector2.DOWN * pose.texel.y
	var support := Vector2(-ink.x if pose.texel.x < 0.0 else ink.x, ink.y)
	var sole: Vector2 = placed * support + pose.landing
	var cap: Vector2 = pose.actor_position + Vector2(ink.z, ink.w) * pose.texel
	var limit := Vector2(pose.MAX_LEAN, pose.MAX_STRETCH) * pose.texel.abs()
	placed.y = upright
	placed.origin = sole - placed.basis_xform(support)
	var lever: float = local.y - support.y
	if continuous:
		var previous: Vector2 = pose.previous_body + pose.eased_landing
		cap = previous.move_toward(cap, ppm * 0.25)
	if pose.new_stance:
		# Move the foothold only at touchdown, by what the bounded roll cannot reach.
		var gap: Vector2 = cap - placed * local
		var reached: Vector2 = (gap / lever).clamp(-limit, limit) * lever
		pose.stance_shift = gap - reached if continuous else Vector2.ZERO
		pose.new_stance = false
	placed.origin += pose.stance_shift
	var tilt: Vector2 = ((cap - placed * local) / lever).clamp(-limit, limit)
	placed.y += tilt
	placed.origin -= tilt * support.y
	pose.eased_landing = pose.landing
	pose.previous_body = placed * local - pose.eased_landing
	return placed
