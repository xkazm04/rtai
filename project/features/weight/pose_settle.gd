class_name PoseSettle
extends RefCounted
## n43 weight (render only): where a drawing's marks may go. The body turns and shifts as one stiff
## piece, the best fit to where its limbs are; each limb then pulls away from that piece on a
## short leash, the feet (or the hem) on a longer one so they stay on the ground. A bend that would
## fold the paper is taken back towards the stiff piece, so an in-between is always a whole man.

## A limb's leash, and a foot's share of it more, in heights of the drawing.
const LEASH_K: float = 0.2
const FOOT_K: float = 2.2
## A mark that keeps this pace is a foot or a hem.
const FOOT_PACE: float = 1.3
const STRETCH: float = 0.35
const SCALE_MIN: float = 0.6
const SCALE_MAX: float = 1.45
const EASE: Array[float] = [1.0, 0.6, 0.3, 0.0]

## The lab's other arm: the card carried as one stiff piece, no limb of its own.
static var whole: bool = OS.get_environment("GTAI_WEIGHT_WHOLE") == "1"


## Bends `mesh`, whose marks rest at `from`, as near to `to` as it may go (px of the cell).
static func bend(
	mesh: PoseMesh, from: PackedVector2Array, to: PackedVector2Array, m: Leash
) -> void:
	var stiff: PackedVector2Array = fit(from, to) * from
	var at: PackedVector2Array = stiff.duplicate()
	for ease_k: float in [0.0] if whole else EASE:
		for i: int in to.size():
			var pull: Vector2 = to[i] - stiff[i]
			var far: float = pull.length()
			var leash: float = m.of(i)
			if far > 0.001:
				at[i] = stiff[i] + pull * (leash * tanh(far / leash) / far * ease_k)
		if not mesh.bend(at):
			return


## The turn, shift and (partly) the scale that bring `from` nearest to `to`. A limb that goes much
## further than the rest of the body (an arm swung across it) hardly counts.
static func fit(from: PackedVector2Array, to: PackedVector2Array) -> Transform2D:
	var far: PackedFloat32Array = []
	for i: int in from.size():
		far.append_array([from[i].distance_to(to[i])])
	var sorted: PackedFloat32Array = far.duplicate()
	sorted.sort()
	var usual: float = 1.5 * sorted[sorted.size() / 2] + 2.0
	var sum: float = 0.0
	var a: Vector2 = Vector2.ZERO
	var b: Vector2 = Vector2.ZERO
	for i: int in from.size():
		far[i] = 1.0 / (1.0 + far[i] * far[i] / (usual * usual))
		sum += far[i]
		a += from[i] * far[i]
		b += to[i] * far[i]
	a /= sum
	b /= sum
	var turn: Vector2 = Vector2.ZERO
	var spread: float = 0.001
	for i: int in from.size():
		var p: Vector2 = from[i] - a
		var q: Vector2 = to[i] - b
		turn += Vector2(p.dot(q), p.cross(q)) * far[i]
		spread += p.length_squared() * far[i]
	var k: float = clampf(turn.length() / spread, SCALE_MIN, SCALE_MAX)
	k = lerpf(1.0, k, STRETCH)
	var out: Transform2D = Transform2D(turn.angle(), Vector2(k, k), 0.0, Vector2.ZERO)
	out.origin = b - out * a
	return out


## How far each mark of a sheet may leave the stiff piece (px).
class Leash:
	extends RefCounted
	var _pace: PackedFloat32Array
	var _long: float

	func _init(marks: PoseMarks, cell: Vector2i) -> void:
		_pace = marks.pace
		_long = LEASH_K * marks.give * marks.box(cell).size.y

	func of(i: int) -> float:
		return _long * (FOOT_K if _pace[i] >= FOOT_PACE else 1.0)
