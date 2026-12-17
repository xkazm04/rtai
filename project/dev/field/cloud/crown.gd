class_name CloudCrown03
extends RefCounted
## Model the raised, articulated brow separately from the orange fuselage.
## Paired cheeks carry intake fins down toward a single polished prow.


static func mask() -> ArrayMesh:
	var m := CloudMetal03.new()
	var path := PackedVector2Array(
		[
			Vector2(0, -1.08),
			Vector2(.482, -.53),
			Vector2(.929, -.17),
			Vector2(1.033, .434),
			Vector2(.532, .762),
			Vector2(0, .697),
			Vector2(-.532, .762),
			Vector2(-1.033, .434),
			Vector2(-.929, -.17),
			Vector2(-.482, -.53)
		]
	)
	m.plate(path, Transform3D.IDENTITY, .55, m.LEMON, m.BRASS)
	var inside := Transform3D(Basis.from_scale(Vector3(.88, .888, 1)), Vector3(0, .021, .285))
	m.plate(path, inside, .101, m.NIGHT, m.GOLD)
	m.ball(Vector3(0, .123, .282), Vector3(.778, .418, .213), m.TAR)
	for s: float in [-1., 1.]:
		_cheek(m, s)
		_brow(m, s)
	m.box(
		Vector3(0, .698, -.203),
		Vector3(.101, .152, 1.107),
		m.LEMON,
		.04,
		Basis(Vector3.RIGHT, .346)
	)
	return m.finish()


static func _cheek(m: CloudMetal03, s: float) -> void:
	var turn := Basis(Vector3.UP, s * .416)
	var p := Vector3(s * .758, -.033, .209)
	var path := PackedVector2Array(
		[
			Vector2(-.276, -.368),
			Vector2(.009, -.482),
			Vector2(.516, -.15),
			Vector2(.609, .238),
			Vector2(-.022, .542)
		]
	)
	var edge := Transform3D(turn.scaled_local(Vector3(s, 1., 1.)), p)
	for i: int in path.size():
		path[i].x *= s
	m.plate(path, Transform3D(turn, p), .161, m.LEMON, m.BRASS)
	for j: int in 3:
		var y: float = -.192 + .106 * j
		m.bar(
			edge * Vector3(.034, y, .084),
			edge * Vector3(.421, y + .201, .092),
			Vector2(.076, .03),
			m.NIGHT
		)
	m.bar(
		Vector3(.089 * s, -.895, .393), Vector3(.199 * s, -.392, .527), Vector2(.108, .105), m.BRASS
	)
	m.bar(Vector3(0, -1.071, .473), Vector3(.166 * s, -.394, .538), Vector2(.063, .082), m.LEMON)
	m.bar(
		Vector3(.156 * s, -.408, .524), Vector3(.637 * s, -.261, .471), Vector2(.062, .077), m.GOLD
	)
	m.bar(
		Vector3(.997 * s, .245, .21), Vector3(1.233 * s, .414, -1.265), Vector2(.173, .218), m.GOLD
	)
	m.drum(Vector3(1.173 * s, .254, -.613), .314, .188, m.NIGHT, m.AXLE)
	m.drum(Vector3(1.285 * s, .254, -.613), .233, .107, m.LEMON, m.AXLE)
	m.drum(Vector3(1.346 * s, .254, -.613), .163, .041, m.TAR, m.AXLE)
	m.drum(Vector3(1.375 * s, .254, -.613), .089, .024, m.SUN, m.AXLE)


static func _crest(m: CloudMetal03, s: float) -> void:
	var b := Basis(Vector3.BACK, -.257 * s) * Basis(Vector3.RIGHT, .298)
	var center := Vector3(.343 * s, .587, .247)
	m.box(center, Vector3(.562, .204, .295), m.NIGHT, .074, b)
	m.box(center + b.y * .107, Vector3(.499, .052, .291), m.OCEAN, .033, b)
	m.bar(Vector3(.033 * s, .506, .469), Vector3(.646 * s, .423, .378), Vector2(.062, .062), m.GOLD)
	m.bar(
		Vector3(.627 * s, .443, .386), Vector3(.812 * s, .966, -1.162), Vector2(.082, .121), m.GOLD
	)
	m.bar(
		Vector3(.282 * s, .517, .417), Vector3(.374 * s, .952, -1.113), Vector2(.086, .048), m.BRASS
	)
	m.bar(Vector3(0, .528, .437), Vector3(.035 * s, .903, -1.324), Vector2(.064, .102), m.LEMON)
	for k: int in 3:
		var z: float = -.186 - .331 * k
		m.box(
			Vector3(.686 * s, .826 - .246 * (z + 1.), z),
			Vector3(.117, .147, .089),
			m.LEMON,
			.029,
			b
		)


static func _brow(m: CloudMetal03, s: float) -> void:
	var brow := Vector3(.521 * s, .158, .477)
	m.bar(Vector3(0, -.073, .498), brow, Vector2(.096, .074), m.SUN)
	m.bar(Vector3(0, -.962, .344), Vector3(.6 * s, -.319, .343), Vector2(.091, .118), m.GOLD)
	m.bar(Vector3(.61 * s, -.314, .348), Vector3(.936 * s, .423, .361), Vector2(.109, .119), m.GOLD)
	m.bar(
		Vector3(.646 * s, .427, .368), Vector3(.886 * s, .814, -.672), Vector2(.119, .132), m.LEMON
	)
	for p: Vector2 in [Vector2(.638, -.261), Vector2(.79, .069), Vector2(.851, .367)]:
		m.bolt(Vector3(s * p.x, p.y, .411), .041)
	var ridge := Basis(Vector3.BACK, -.24 * s) * Basis(Vector3.RIGHT, .286)
	m.box(Vector3(.311 * s, .676, -.316), Vector3(.538, .141, 1.119), m.OCEAN, .083, ridge)
	for k: int in 4:
		m.box(
			Vector3(.311 * s, .676, -.316) + ridge * Vector3(0, .073, k * .248 - .339),
			Vector3(.518, .016, .018),
			m.SKY,
			.004,
			ridge
		)
	_crest(m, s)


## Steer the face independently of the wing bank. The helm tracks Rivet until
## a targeted cast shifts to another ally. Return to level on departure.
static func sight(d: CloudBattle03, body: CloudManta03, angle: float) -> void:
	var id: int = 0
	if d.actor == d.FOE and d.kind != d.Action.TIDE:
		id = d.victim
	var desired: Basis = _lock(body, id)
	if id > 0:
		var turn: float = (
			smoothstep(0, 21, d.age) * (1. - smoothstep(d.duration - 25, d.duration, d.age))
		)
		desired = _lock(body, 0).slerp(desired, turn)
	if d.stage == d.Stage.END:
		desired = desired.slerp(Basis.IDENTITY, smoothstep(0, 53, d.age))
	body.prow.basis = desired * Basis(Vector3.BACK, .092 * sin(angle * .87))


static func _lock(body: CloudManta03, id: int) -> Basis:
	var p: Vector3 = CloudFighter03.HOME[id] + Vector3.UP * (CloudFighter03.WAIST[id] + .26)
	var dir: Vector3 = body.prow.global_position.direction_to(p)
	return body.global_basis.inverse() * Basis.looking_at(dir, Vector3.UP, true)
