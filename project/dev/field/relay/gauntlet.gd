class_name RelayGauntlet02
extends RelayPaint02
## Castings for Rivet's segmented claw. In palm space X runs from cuff to pads,
## Y follows the pin through the fingers and Z points out through the service plate.

const IVORY := Color("efd6af")
const COPPER := Color("a35436")
const BONE := Color("ffe6be")
const OXIDE := Color("b33c1c")
const SOCKET := Color("292836")
const JAW := Color("968c9a")
const PORCELAIN := Color("fae8d0")
const RED := Color("fc3b13")
const SHOULDER := .122
const SPAN := .073
const HOOK := .058
const WIDTH := .047
const CUFF := .08


func palm() -> ArrayMesh:
	var p := Vector3.RIGHT * .066
	_cap(p, Vector3(.128, .152, .083), SOCKET)
	_cap(p + Vector3.BACK * .024, Vector3(.121, .148, .073), COPPER)
	_cap(p + Vector3.BACK * .034, Vector3(.116, .144, .062), IVORY)
	_cap(p + Vector3.BACK * .047, Vector3(.111, .14, .045), PORCELAIN)
	for x: float in [-1., 1.]:
		for y: float in [-1., 1.]:
			var stud := p + Vector3(.035 * x, .047 * y, .07)
			drum(stud, .01, .004, COPPER, FACE)
			hex_head(stud + Vector3.BACK * .002, .007, FACE)
	for i: int in 3:
		var notch := Vector3(.123, (1 - i) * WIDTH, .056)
		box(notch, Vector3(.024, .033, .011), SOCKET, .003)
		box(notch + Vector3.BACK * .005, Vector3(.012, .029, .006), JAW, .002)
	_badge(p + Vector3.BACK * .071)
	_knuckle()
	_scuffs(p + Vector3.BACK * .071)
	return finish()


func _cap(p: Vector3, size: Vector3, tone: Color) -> void:
	var x := size.x * .5
	var y := size.y * .5
	var path := PackedVector2Array(
		[
			Vector2(x * .74, y),
			Vector2(x, y * .74),
			Vector2(x, -y * .74),
			Vector2(x * .74, -y),
			Vector2(-x * .58, -y * .921),
			Vector2(-x, -y * .49),
			Vector2(-x, y * .49),
			Vector2(-x * .58, y * .921)
		]
	)
	_extrude(Transform3D(FACE, p), path, size.z, Vector3(.87, .008, .91), tone)


func _knuckle() -> void:
	drum(Vector3.ZERO, .057, .093, SOCKET, FACE)
	drum(Vector3.ZERO, .051, .109, IVORY, FACE)
	drum(Vector3.BACK * .056, .038, .013, COPPER, FACE)
	drum(Vector3.BACK * .06, .033, .014, SOCKET, FACE)
	hoop(Vector3.BACK * .066, .028, .0027, JAW, FACE)
	drum(Vector3.BACK * .065, .023, .013, CHROME, FACE)
	hex_head(Vector3.BACK * .073, .013, FACE)
	drum(Vector3.RIGHT * SHOULDER, .029, .153, SOCKET)
	for index: int in 3:
		var root := Vector3(SHOULDER, WIDTH * (1 - index), .004)
		box(root, Vector3(.045, .044, .067), JAW, .009)
		box(root + Vector3.BACK * .027, Vector3(.029, .033, .028), SOCKET, .006)


func _badge(p: Vector3) -> void:
	# Two luminous slits in a square bezel, like Rivet's welding visor.
	box(p, Vector3(.061, .007, .041), COPPER, .008, FACE)
	box(p + Vector3.BACK * .004, Vector3(.058, .008, .037), SOCKET, .006, FACE)
	for x: float in [-1., 1.]:
		box(p + Vector3(.012 * x, 0, .009), Vector3(.017, .004, .006), LAMP, .002, FACE)
	for i: int in 3:
		box(p + Vector3(.026 - .01 * i, -.028, .002), Vector3(.005, .002, .009), COPPER, .001, FACE)


func _scuffs(p: Vector3) -> void:
	for i: int in 15:
		var s := -1. if i % 2 else 1.
		var at := p + Vector3(.039 * sin(i * 9.15), s * (.053 + .008 * sin(i * 1.7)), 0)
		var stain := COPPER if i % 3 else BONE
		panel(at, Vector3(.003, .004, 0), Vector3(-.001, .001, 0), stain)


func segment(length: float, outer: bool) -> ArrayMesh:
	var half := .02 if outer else .018
	var p := Vector3.RIGHT * length * .5
	drum(Vector3.ZERO, .022, .044, SOCKET)
	drum(Vector3.ZERO, .016, .045, CHROME)
	hex_head(Vector3.UP * .023, .009)
	var trim := Vector3(.879, .005, .72)
	var path := _link(length, half)
	var bed := Transform3D(FACE, p - Vector3.BACK * .006)
	_extrude(bed, path, .057, trim, SOCKET)
	var armor := Transform3D(FACE, p + Vector3.BACK * .017)
	_extrude(armor, path, .029, trim, COPPER if outer else JAW)
	armor.origin.z += .005
	_extrude(armor, path, .026, trim, IVORY if outer else CHROME)
	if outer:
		_hinge(p)
	else:
		var pad := p + Vector3(.022, 0, -.015)
		box(pad, Vector3(.047, .031, .032), SOCKET, .006, Basis(Vector3.UP, .27))
		box(pad + Vector3(.009, 0, -.012), Vector3(.027, .029, .016), JAW, .005)
	return finish()


func _link(length: float, h: float) -> PackedVector2Array:
	var x := length * .47
	return PackedVector2Array(
		[
			Vector2(x * .64, h * .72),
			Vector2(x, h * .39),
			Vector2(x, -h * .39),
			Vector2(x * .64, -h * .72),
			Vector2(-x * .13, -h),
			Vector2(-x * .71, -h),
			Vector2(-x, -h * .6),
			Vector2(-x, h * .6),
			Vector2(-x * .71, h),
			Vector2(-x * .13, h)
		]
	)


func _hinge(p: Vector3) -> void:
	var lock := p + Vector3(-.011, 0, .035)
	drum(lock, .012, .007, COPPER, FACE)
	drum(lock + Vector3.BACK * .003, .01, .006, SOCKET, FACE)
	drum(lock + Vector3.BACK * .006, .006, .003, CHROME, FACE)
	box(lock + Vector3.BACK * .008, Vector3(.008, .002, .001), SLATE, .0004)
	var tip := p + Vector3(.019, 0, .036)
	box(tip, Vector3(.013, .023, .005), RED, .003)
	box(tip + Vector3.RIGHT * .009, Vector3(.004, .016, .004), SOCKET, .001)


func forearm() -> ArrayMesh:
	drum(Vector3.DOWN * .125, .039, .266, SOCKET)
	drum(Vector3.DOWN * .063, .044, .079, CHROME)
	drum(Vector3.DOWN * .166, .067, .145, SLATE)
	drum(Vector3.DOWN * .16, .071, .112, IVORY)
	drum(Vector3.DOWN * .147, .073, .06, PORCELAIN)
	drum(Vector3.DOWN * .109, .073, .019, SOCKET)
	hoop(Vector3.DOWN * .109, .071, .003, COPPER)
	drum(Vector3.DOWN * CUFF, .067, .057, SOCKET)
	drum(Vector3.DOWN * .052, .069, .009, COPPER)
	drum(Vector3.DOWN * .049, .066, .011, IVORY)
	for i: int in 8:
		var rot := Basis(Vector3.UP, i * TAU / 8.)
		hex_head(rot * Vector3(0, -.052, .065), .005, rot * FACE)
	_hazard()
	box(Vector3.DOWN * .229, Vector3(.118, .081, .116), SOCKET, .016)
	for x: float in [-1., 1.]:
		var stud := Vector3(.031 * x, -.162, .064)
		hex_head(stud, .009, FACE)
	return finish()


func _hazard() -> void:
	# Real diagonal wraps on a round collar. Duplicate the band on both arms.
	for i: int in 16:
		var theta := i * TAU / 16.
		for j: int in 3:
			var a := theta + j * .062
			var b := a + .062
			var u := _edge(a - .146, -.022)
			var v := _edge(b - .146, -.022)
			var w := _edge(b + .146, .022)
			var x := _edge(a + .146, .022)
			_surface.set_color((RED if j else OXIDE).srgb_to_linear())
			_triangle(u, v, w)
			_triangle(u, w, x)


func _edge(a: float, h: float) -> Vector3:
	return Vector3(sin(a) * .0685, h - CUFF, cos(a) * .0685)


func upper() -> ArrayMesh:
	drum(Vector3.DOWN * .174, .049, .35, SOCKET)
	drum(Vector3.DOWN * .169, .061, .273, IVORY)
	drum(Vector3.ZERO, .066, .118, NAVY, AXLE)
	drum(Vector3.ZERO, .057, .127, IVORY, AXLE)
	return finish()
