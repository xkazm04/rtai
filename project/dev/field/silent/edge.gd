extends SilentArt06
## Yellow safety rails, steel upstands, cable channels and service cut-outs.


func roof() -> Mesh:
	box(Vector3(1.94, -.425, -2.05), Vector3(24.38, .85, 24.8), BOLT, .103)
	return finish()


func railings() -> Mesh:
	for x: float in [-10.161, 14.028]:
		_edge(x)
		for z: float in [-8.854, -.321, 7.36]:
			_base(Vector3(x, .0, z))
	_back()
	_parapet()
	return finish()


func _edge(x: float) -> void:
	var p := Vector3(x, .0, -2.05)
	box(p, Vector3(.32, .288, 24.8), HULL, .038)
	box(p + Vector3.UP * .914, Vector3(.092, .083, 24.794), NAVY, .019)
	box(p + Vector3.UP * .584, Vector3(.092, .082, 24.794), NAVY, .02)
	box(p + Vector3.UP * 1.252, Vector3(.114, .128, 24.824), SAFETY, .026)
	for i: int in 14:
		var q := p + Vector3(.0, .0, (i - 6.5) * 1.893)
		box(q + Vector3.UP * .641, Vector3(.121, 1.211, .119), NAVY, .03)
		box(q + Vector3.UP * .185, Vector3(.331, .245, .396), ASH, .036)


func _back() -> void:
	var p := Vector3(1.94, .0, -14.327)
	box(p + Vector3.UP * .119, Vector3(24.4, .258, .361), HULL, .043)
	box(p + Vector3.UP * .616, Vector3(24.4, .079, .12), NAVY, .037)
	box(p + Vector3.UP * 1.122, Vector3(24.4, .119, .149), LEMON, .024)
	for i: int in 12:
		box(p + Vector3((i - 5.5) * 2.19, .644, .0), Vector3(.123, 1.056, .123), NAVY, .03)


func _base(p: Vector3) -> void:
	for u: int in [-1, 1]:
		var bolt := p + Vector3(.0, .125, u * .137)
		drum(bolt, .116, .302, BOLT)
		drum(bolt + Vector3.UP * .165, .048, .045, ASH)


func _parapet() -> void:
	var q := Vector3(-6.64, .517, 10.06)
	box(q, Vector3(7.46, 1.058, .428), BOLT, .063)
	for i: int in 7:
		var block := q + Vector3((i - 3) * 1.062, .0, .0)
		box(block, Vector3(1.039, 1.043, .455), HULL, .023)
		studs(block + Vector3(0., 0., .236), Vector2(.382, .319), ASH, .037)
	box(q + Vector3(3.681, .0, .0), Vector3(.103, 1.075, .461), LEMON, .03)
	for x: float in [10.449, 13.811]:
		var base := Vector3(x, .0, 10.084)
		box(base + Vector3(.0, 1.13, -1.024), Vector3(.137, .167, 3.667), SAFETY, .026)
		box(base + Vector3(.0, .681, -1.024), Vector3(.119, .088, 3.591), SAFETY, .028)
		for z: float in [-2.821, -1.571, -.411, .712]:
			box(base + Vector3(.0, .621, z), Vector3(.126, 1.109, .117), SAFETY, .023)
