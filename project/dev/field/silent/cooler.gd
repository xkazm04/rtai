extends SilentArt06
## HVAC bank. All side louvres are modelled, so the deck shadow catches the fins.


func shell(size: Vector2) -> Mesh:
	var w: float = size.x
	var d: float = size.y
	var at := Vector3(0., 1.745, .0)
	box(at, Vector3(w - .098, 3.456, d - .121), SKY, .218)
	box(at - Vector3.UP * .62, Vector3(w - .057, 1.994, d - .058), BOLT, .16)
	box(at - Vector3.UP * 1.13, Vector3(w - .037, .117, d - .01), SAFETY, .057)
	box(at - Vector3.UP * 1.57, Vector3(w - .066, .335, d - .043), ASH, .147)
	box(at + Vector3.UP * 1.572, Vector3(w + .041, .239, d + .037), DEEP, .134)
	var n: int = 3 if d > 7. else 2
	for side: int in [-1, 1]:
		for i: int in n:
			var width: float = (d - 1.42) / n
			var z: float = (i - (n - 1) * .5) * width - .215
			_slats(Vector3(w * .5 * side, 1.774, z), width, side)
		_side(Vector3(0., 1.681, d * .5 * side), w, side)
	_top(size)
	_rungs(Vector3(.19, 0., d * .5 + .186))
	return finish()


func _slats(at: Vector3, w: float, sign_x: int) -> void:
	box(at, Vector3(.121, 2.994, w - .095), DEEP, .054)
	box(at + Vector3(sign_x * .08, .0, .0), Vector3(.169, 2.672, w - .204), COAL, .079)
	for j: int in 7:
		var y: float = (j - 3) * .361
		var fin := Vector3(.277, .147, w - .227)
		var rot := Basis(Vector3.BACK, -.359 * sign_x)
		box(at + Vector3(.241 * sign_x, y, .0), fin, ASH, .026, rot)
		box(
			at + Vector3(.254 * sign_x, y + .072, .0),
			Vector3(.214, .046, w - .231),
			CLIP,
			.022,
			rot
		)
	for i: int in [-1, 1]:
		box(
			at + Vector3(.187 * sign_x, 0., i * (w * .5 - .032)),
			Vector3(.312, 3.153, .125),
			SKY,
			.034
		)


func _side(p: Vector3, w: float, sign_z: int) -> void:
	for i: int in [-1, 1]:
		var at := p + Vector3(i * (w * .5 - .389), 0., 0.)
		box(at, Vector3(.368, 3.31, .154), SKY, .068)
		box(at - Vector3.UP * .594, Vector3(.381, 1.902, .163), HULL, .056)
		box(at - Vector3.UP * 1.062, Vector3(.401, .114, .181), SAFETY, .03)
		for j: int in 5:
			drum(at + Vector3(0., .646 * (j - 2), sign_z * .096), .033, .048, NAVY, FACE)
		box(p + Vector3(w * .236 * i, .176, .0), Vector3(.036, 2.925, .071), CLIP, .014)
	box(p + Vector3(-w * .283, .534, .03), Vector3(.861, .335, .106), HULL, .04)
	box(p + Vector3(w * .313, -.631, .044), Vector3(.599, .461, .132), NAVY, .036)
	for i: int in 3:
		box(p + Vector3(w * .313, -.506 - .116 * i, .131), Vector3(.47, .037, .075), BOLT, .014)


func _rungs(p: Vector3) -> void:
	for i: int in [-1, 1]:
		var q := p + Vector3(i * .415, 0., 0.)
		box(q + Vector3.UP * 1.726, Vector3(.082, 3.411, .12), SAFETY, .027)
		tube(q + Vector3.UP * 3.395, q + Vector3(0., 3.519, -.247), .061, LEMON)
		for y: float in [.43, 1.89, 3.292]:
			box(q + Vector3(.0, y, -.089), Vector3(.109, .145, .287), NAVY, .02)
	for j: int in 9:
		box(p + Vector3(0., j * .346 + .242, 0.), Vector3(.848, .086, .091), LEMON, .028)


func _top(size: Vector2) -> void:
	box(Vector3.UP * 3.424, Vector3(size.x - .095, .123, size.y - .103), SKY, .075)
	var area: float = (size.y - .837) * .5
	var r: float = area * .418
	for side: int in [-1, 1]:
		var p := Vector3(0., 3.537, area * .5 * side)
		box(p, Vector3(size.x - .642, .273, area - .103), BONE, .17)
		drum(p + Vector3.UP * .176, r + .087, .186, ASH)
		drum(p + Vector3.UP * .287, r + .045, .223, EGG)
		drum(p + Vector3.UP * .411, r, .108, COAL)
		for i: int in 8:
			var q := p + Vector3(cos(i * PI * .25) * (r + .21), .153, sin(i * PI * .25) * (r + .21))
			drum(q, .059, .046, NAVY)


func blades() -> Mesh:
	for j: int in 10:
		var angle: float = j * TAU * .1
		var axes := Basis(Vector3.UP, angle)
		var rotor := Vector3(.126, .024, .766)
		box(axes * Vector3(0., 0., .533), rotor, ASH, .035, axes * Basis(Vector3.UP, .23))
	drum(Vector3(.0, .03, .0), .243, .086, HULL)
	drum(Vector3(.0, .08, .0), .067, .061, NAVY)
	return finish()
