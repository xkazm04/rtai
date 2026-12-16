class_name KronkPads
extends RefCounted
## The two visible pads of each 288 px drawing, left to right. Walk order
## is row then facing. Landmarks are the centres of the bottom nine rows
## of ink, with the raised toe marked separately where two feet overlap.
## 144,222 is the actor origin in the sheet, before the twofold body scale.

const CELL: float = 288.0
const MID: Vector2 = Vector2(144.0, 222.0)
const WALK: Array[Vector4] = [
	Vector4(107, 273, 184, 223),
	Vector4(140, 270, 170, 213),
	Vector4(61, 237, 194, 259),
	Vector4(89, 254, 207, 237),
	Vector4(107, 264, 179, 226),
	Vector4(106, 258, 184, 221),
	Vector4(124, 258, 184, 214),
	Vector4(76, 223, 174, 259),
	Vector4(94, 227, 190, 249),
	Vector4(108, 238, 179, 241),
	Vector4(106, 242, 183, 236),
	Vector4(111, 248, 198, 226),
	Vector4(94, 221, 155, 259),
	Vector4(112, 208, 173, 259),
	Vector4(107, 215, 178, 258),
	Vector4(103, 220, 182, 264),
	Vector4(98, 231, 211, 253),
	Vector4(117, 234, 136, 259),
	Vector4(133, 210, 164, 270),
	Vector4(107, 212, 178, 273),
	Vector4(106, 209, 182, 273),
	Vector4(92, 222, 210, 262),
	Vector4(120, 247, 122, 234),
	Vector4(130, 223, 161, 261),
	Vector4(107, 226, 178, 264),
	Vector4(107, 211, 182, 258),
	Vector4(101, 221, 198, 251),
	Vector4(100, 247, 153, 227),
	Vector4(116, 240, 175, 242),
	Vector4(108, 242, 178, 239),
	Vector4(106, 233, 183, 242),
	Vector4(113, 233, 184, 240),
	Vector4(80, 247, 182, 224),
	Vector4(104, 252, 200, 216),
	Vector4(108, 258, 178, 215),
	Vector4(106, 264, 182, 215),
	Vector4(126, 260, 171, 227),
	Vector4(62, 247, 194, 236),
	Vector4(90, 263, 212, 215),
	Vector4(108, 273, 178, 213),
]
const WIDE: Array[Vector4] = [
	Vector4(68, 272, 222, 271),
	Vector4(86, 269, 220, 254),
	Vector4(51, 250, 197, 258),
	Vector4(79, 253, 212, 244),
	Vector4(74, 263, 218, 263),
]
const LUNGE: Array[Vector4] = [
	Vector4(88, 272, 193, 219),
	Vector4(86, 225, 217, 269),
	Vector4(18, 249, 208, 258),
	Vector4(62, 253, 208, 238),
	Vector4(92, 263, 180, 202),
]
const STUMBLE: Array[Vector4] = [
	Vector4(102, 272, 168, 222),
	Vector4(112, 229, 218, 270),
	Vector4(59, 244, 204, 257),
	Vector4(92, 253, 210, 254),
	Vector4(104, 263, 176, 223),
]
const BUCKLE: Array[Vector4] = [
	Vector4(94, 272, 210, 269),
	Vector4(109, 269, 192, 269),
	Vector4(94, 257, 178, 258),
	Vector4(94, 253, 216, 251),
	Vector4(90, 263, 218, 248),
]


static func pair(source: StringName, face: int, row: int) -> Vector4:
	var col: int = face % 5
	var both: Vector4 = WALK[row * 5 + col]
	match source:
		&"wide":
			both = WIDE[col]
		&"lunge":
			both = LUNGE[col]
		&"stumble":
			both = STUMBLE[col]
		&"buckle":
			both = BUCKLE[col]
	if face >= 5:
		both = Vector4(CELL - both.z, both.w, CELL - both.x, both.y)
	return (both - Vector4(MID.x, MID.y, MID.x, MID.y)) * KronkBodyView.BODY_SCALE


## Prefer the pair closest to the carried feet, then the live gait row.
## Penalise snapping to a narrow drawing while the wide leg is still out.
static func match_feet(face: int, step: int, target: Vector4, last: int, age: int) -> int:
	var score: float = INF
	var choice: int = step
	for row: int in 8:
		var natural: Vector4 = pair(&"", face, row)
		var residual: Vector4 = natural - target
		var lag: float = smoothstep(7.0, 17.0, float(age))
		var gait: float = lerpf(8.0, 45.0, lag) * _gap(row, step)
		var change: float = 0.0 if last < 0 else 28.0 * _gap(last, row)
		var gap: float = natural.z - natural.x
		var seal: float = (
			(1.0 - smoothstep(104.0, 184.0, gap)) * maxf(target.z - target.x - gap, 0.0)
		)
		var shin: Vector2 = Vector2(
			maxf(0.0, absf(residual.y) - 26.0), maxf(0.0, absf(residual.w) - 26.0)
		)
		var cost: float = (
			residual.length_squared()
			+ shin.length_squared() * 3.0
			+ gait * gait
			+ change * change
			+ seal * seal * 3.0
		)
		if cost < score:
			choice = row
			score = cost
	return choice


static func _gap(a: int, b: int) -> int:
	return mini(posmod(a - b, 8), posmod(b - a, 8))
