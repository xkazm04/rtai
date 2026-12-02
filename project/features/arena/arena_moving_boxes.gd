class_name ArenaMovingBoxes
extends RefCounted
## The arena's moving solids (w07 VC-02: cars) as oriented boxes, rewritten every tick by their
## owner (ArenaCarCombat): each a frame (rotation + centre, metres) and half extents, with an owner
## id. ArenaWalls reads them after its static boxes: they stop rounds both ways, count as cover_low
## for blast sight lines and push bodies out, except the box of the car Rivet sits in
## (`pass_owner`). An oriented box follows the drawn hull at every heading (three axis-aligned boxes
## stopped a third of the rounds that ended 0.3 m short of a car turned 45 degrees). Empty = the
## before.

const FACE_NUDGE_M: float = 0.05

var frames: Array[Transform2D] = []
var halves: PackedVector2Array = PackedVector2Array()
var owners: PackedInt32Array = PackedInt32Array()
var pass_owner: int = -1


func clear() -> void:
	frames.clear()
	halves.clear()
	owners.clear()


func add(centre: Vector2, head: Vector2, half: Vector2, owner: int) -> void:
	var x: Vector2 = head.normalized()
	frames.append(Transform2D(x, x.orthogonal(), centre))
	@warning_ignore("return_value_discarded")
	halves.append(half)
	@warning_ignore("return_value_discarded")
	owners.append(owner)


func size() -> int:
	return frames.size()


func is_empty() -> bool:
	return frames.is_empty()


## The first box (in list order) the segment a-b passes through, or -1.
func hit(a: Vector2, b: Vector2) -> int:
	for i: int in frames.size():
		var inv: Transform2D = frames[i].affine_inverse()
		if ArenaWalls._crosses(_rect(i), inv * a, inv * b):
			return i
	return -1


## Blast sight: a burst inside a box ignores it; on its face, a short probe toward the victim tells
## entering the box (blocked) from leaving it on the near side.
func blocks_blast(a: Vector2, b: Vector2) -> bool:
	for i: int in frames.size():
		var inv: Transform2D = frames[i].affine_inverse()
		var la: Vector2 = inv * a
		var lb: Vector2 = inv * b
		var r: Rect2 = _rect(i)
		if ArenaWalls._inside(r, la):
			continue
		if la == la.clamp(r.position, r.end):
			if ArenaWalls._inside(r, la.move_toward(lb, FACE_NUDGE_M)):
				return true
		elif ArenaWalls._crosses(r, la, lb):
			return true
	return false


## `p` (a circle of radius r) out of every box but the passed owner's.
func push_out(p: Vector2, r: float) -> Vector2:
	var out: Vector2 = p
	for i: int in frames.size():
		if owners[i] == pass_owner:
			continue
		var local: Vector2 = frames[i].affine_inverse() * out
		out = frames[i] * ArenaWalls.eject_circle(local, _rect(i), r)
	return out


## Each box's world-axis bounding rect (a burst's first wall, the AI's cover boxes).
func bounds() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for i: int in frames.size():
		var f: Transform2D = frames[i]
		var h: Vector2 = halves[i]
		var ext: Vector2 = (f.x * h.x).abs() + (f.y * h.y).abs()
		out.append(Rect2(f.origin - ext, ext * 2.0))
	return out


func _rect(i: int) -> Rect2:
	return Rect2(-halves[i], halves[i] * 2.0)
