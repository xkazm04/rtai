extends SilentArt06
## Standard sorting containers. Steel cleats, recessed latches and a worn
## gasket give a repeatable sense of size across the three roofs.


func stack(size: Vector2, layers: int) -> Mesh:
	var nx: int = 2 if size.x > 3.1 else 1
	var nz: int = 2 if size.y > 3.56 else 1
	var w: float = size.x / nx
	var d: float = size.y / nz
	for y: int in layers:
		for i: int in nx:
			for z: int in nz:
				var p := Vector3(
					(i + .5) * w - size.x * .5, .701 + y * 1.396, (z + .5) * d - size.y * .5
				)
				var tint: Color = BONE if (y + i + z) % 2 == 0 else HULL
				_shell(p, w, d, tint)
				_clip(p, w, d)
				if y == layers - 1:
					_top(p, w, d)
	return finish()


func _shell(p: Vector3, w: float, d: float, tone: Color) -> void:
	box(p - Vector3.UP * .021, Vector3(w - .079, 1.176, d - .082), tone, .114)
	box(p - Vector3.UP * .57, Vector3(w - .066, .208, d - .071), HULL, .091)
	box(p + Vector3.UP * .504, Vector3(w - .066, .144, d - .055), ASH, .071)
	box(p + Vector3.UP * .588, Vector3(w - .046, .192, d - .05), EGG, .098)
	for i: int in [-1, 1]:
		var f := p + Vector3(.0, .0, i * (d * .5 - .027))
		box(f + Vector3(0., .365, 0.), Vector3(.444, .336, .089), NAVY, .026)
		box(f + Vector3(0., .369, .045 * i), Vector3(.366, .277, .051), SAFETY, .021)
		box(f + Vector3(0., .418, .078 * i), Vector3(.243, .087, .031), BRASS, .01)
		box(f + Vector3(0., -.531, 0.), Vector3(.563, .265, .123), ASH, .047)
		box(f + Vector3(0., -.562, .062 * i), Vector3(.309, .132, .034), SAFETY, .01)
		for a: int in [-1, 1]:
			var edge := f + Vector3(a * w * .339, .0, .0)
			box(edge, Vector3(.024, 1.049, .011), BOLT, .003)
			if i == 1:
				studs(edge + Vector3(0., -.007, .0), Vector2(.095, .305), NAVY, .024)


func _clip(p: Vector3, w: float, d: float) -> void:
	for u: int in [-1, 1]:
		for v: int in [-1, 1]:
			var q: Vector3 = p + Vector3(u * (w * .5 - .157), .0, v * (d * .5 - .156))
			box(q, Vector3(.208, 1.181, .203), CLIP, .045)
			for k: int in [-1, 1]:
				box(q + Vector3.UP * k * .519, Vector3(.317, .34, .312), NAVY, .048)
				box(q + Vector3.UP * k * .631, Vector3(.26, .133, .283), ASH, .024)
			box(q + Vector3(.0, .011, .0), Vector3(.233, .65, .216), BOLT, .039)
		var side := p + Vector3(u * (w * .5 - .029), .025, .0)
		box(side, Vector3(.059, .355, .49), BRASS, .038)
		box(side + Vector3(u * .041, .0, .0), Vector3(.038, .278, .422), SAFETY, .023)
		box(side + Vector3(u * .065, .036, .0), Vector3(.014, .081, .271), TANGERINE, .008)


func _top(p: Vector3, w: float, d: float) -> void:
	var q := p + Vector3.UP * .683
	for i: int in [-1, 1]:
		var x: float = i * (w * .5 - .393)
		box(q + Vector3(x, .0, .0), Vector3(.045, .018, d - .246), ASH, .008)
		box(q + Vector3(x + i * .097, .012, .0), Vector3(.118, .054, d - .359), HULL, .033)
		for j: int in [-1, 1]:
			box(q + Vector3(x, .0, j * d * .3), Vector3(.062, .037, .149), BOLT, .014)
	box(q + Vector3(.0, .009, -d * .327), Vector3(w * .39, .013, .105), BONE, .009)
