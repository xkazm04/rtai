extends SumpKit01
## Chaises and their occupants are separate rigid assemblies. Middle-aged
## machine lords sprawl, cross one boot, or lounge with a glass of engine oil.


func chair() -> Mesh:
	var tilt := Basis(Vector3.RIGHT, -.276)
	box(Vector3(0, .351, 0), Vector3(1.379, .571, 1.14), LEATHER, .191)
	box(Vector3(0, .262, 0), Vector3(1.399, .063, 1.16), INLAY, .274)
	oval(Vector3(0, .648, 0), Vector3(.717, .223, .741), VELVET, Basis.IDENTITY, 16)
	box(Vector3(0, 1.042, -.438), Vector3(1.384, 1.597, .319), VELVET, .116, tilt)
	for side: float in [-1., 1.]:
		var arm := Vector3(.604 * side, 1., .125)
		box(arm, Vector3(.243, .494, 1.178), OXBLOOD, .097)
		drum(arm + Vector3.UP * .187, .149, 1.332, LEATHER, FACE)
		spigot(arm + Vector3(0, .183, .661), .136, INLAY)
		var back := Vector3(side * .631, 1.384, -.553)
		drum(back, .084, 1.124, PLATE, tilt)
		oval(back + tilt.y * .564, Vector3(.107, .124, .107), INLAY)
		for j: int in 11:
			var p := arm + Vector3(side * .126, .102, (j - 5) * .107)
			oval(p, Vector3.ONE * .03, INLAY, Basis.IDENTITY, 6)
		for j: int in [-1, 1]:
			drum(Vector3(side * .491, .091, j * .411), .123, .182, PLATE)
	arc(Vector3(-.591, 1.81, -.65), Vector3(0, 2.139, -.70), Vector3(.591, 1.81, -.65), .073, INLAY)
	return finish()


func legs(kind: int) -> Mesh:
	var toss: float = [0., 1., -.57, .24][kind]
	for side: float in [-1., 1.]:
		var cross_leg := toss > 0.5 and side > 0
		var knee := Vector3(side * .273 - .212 * toss, .849 + (.215 if cross_leg else 0.), .967)
		var boot := Vector3(side * .326 - .43 * toss, .173, 1.393 + .118 * side * toss)
		if cross_leg:
			boot += Vector3(-.69, .404, -.169)
		var leg := Vector3(side * .227, .865, .127)
		tube(leg, knee, .173, LEATHER)
		oval(knee, Vector3(.177, .196, .181), PATINA)
		var b := Basis(Quaternion(Vector3.UP, knee.direction_to(boot)))
		tube(knee, boot, .114, PLATE)
		for j: int in 4:
			drum(knee.lerp(boot, .23 + j * .19), .129, .051, INLAY, b)
		var axis := Basis(Vector3.UP, side * .164 - .498 * toss)
		if cross_leg:
			axis *= Basis(Vector3.RIGHT, -.476)
		box(boot, Vector3(.327, .251, .517), LEATHER, .087, axis)
		box(boot - axis.y * .111, Vector3(.339, .068, .536), JET, .023, axis)
		box(boot + axis.y * .097 + axis.z * .076, Vector3(.316, .067, .107), INLAY, .017, axis)
	return finish()


func jacket(kind: int) -> Mesh:
	var paint: Color = [AUBERGINE, LEATHER, VELVET, OXBLOOD][kind]
	var tilt := Basis(Vector3.RIGHT, -.263)
	oval(Vector3(0, 1.316, .11), Vector3(.539, .582, .473), paint, tilt, 18)
	oval(Vector3(0, 1.446, .389), Vector3(.222, .327, .194), Color("90725d"), tilt, 16)
	for j: int in 3:
		drum(Vector3(0, 1.484 - j * .059, .602), .017, .02, PLATE, FACE)
	for t: float in [-1., 1.]:
		oval(Vector3(t * .06, 1.551, .592), Vector3(.077, .043, .039), JET)
	oval(Vector3(0, 1.551, .619), Vector3(.039, .039, .037), INLAY)
	for s: float in [-1., 1.]:
		var fold := Basis(Vector3.BACK, -s * .452)
		oval(Vector3(s * .219, 1.475, .415), Vector3(.134, .351, .086), paint, fold)
		arc(
			Vector3(s * .367, 1.734, .38),
			Vector3(s * .146, 1.609, .684),
			Vector3(.036 * s, 1.117, .545),
			.019,
			INLAY
		)
		var arm := Vector3(.398 * s, 1.526, .011)
		var elbow := Vector3(.607 * s, 1.368, .193)
		var hand := Vector3(.564 * s, 1.378, .608)
		if s < 0 and kind % 2:
			hand += Vector3(.093, .217, .024)
			glass(hand)
		oval(arm, Vector3(.169, .171, .179), paint)
		tube(arm, elbow, .141, paint)
		oval(elbow, Vector3(.149, .132, .146), PLATE)
		tube(elbow, hand, .108, paint)
		var cuff := Basis(Quaternion(Vector3.UP, elbow.direction_to(hand)))
		drum(elbow.lerp(hand, .783), .131, .064, INLAY, cuff)
		_hand(hand, s)
	drum(Vector3(0, 1.779, -.136), .224, .246, BOTTLE)
	_chain()
	return finish()


func _hand(p: Vector3, s: float) -> void:
	oval(p, Vector3(.118, .091, .133), PATINA)
	for j: int in 4:
		var digit := p + Vector3((j - 1.5) * .053 * s, -.073, .102)
		box(digit, Vector3(.047, .14, .064), INLAY, .013)
		oval(digit + Vector3.UP * .057, Vector3.ONE * .031, PLATE, Basis.IDENTITY, 8)
		if j == 2:
			drum(digit, .037, .039, BRASS)
			drum(digit + Vector3.BACK * .041, .023, .013, LILAC, FACE)
	oval(p + Vector3(-.12 * s, -.023, .065), Vector3(.046, .052, .079), INLAY)


func glass(p: Vector3) -> void:
	var bowl := p + Vector3(.011, .166, .057)
	drum(bowl, .074, .148, PATINA)
	drum(bowl + Vector3.UP * .069, .081, .017, INLAY)
	drum(bowl + Vector3.UP * .077, .065, .009, VELVET)


func _chain() -> void:
	for j: int in 17:
		var t: float = (j - 8.) * .125
		var p := Vector3(t * .366, 1.266 + .429 * t * t, .615 - .26 * t * t)
		var b := Basis(Vector3.BACK, t * 1.126)
		oval(p, Vector3(.041, .024, .021), BRASS if j % 2 else INLAY, b, 8)
	drum(Vector3(0, 1.214, .622), .081, .039, INLAY, FACE)
	drum(Vector3(0, 1.214, .655), .049, .021, LILAC, FACE)
