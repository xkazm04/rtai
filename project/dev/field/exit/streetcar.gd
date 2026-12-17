extends "res://dev/field/exit/loft.gd"
## Articulated night-owl tram. The saloon is recessed, with alternating
## passenger groups, transoms and a curved clerestory over the upper deck.
const RED := Color("bd1c34")
const ROSE := Color("ff4273")
const GLASS := Color("251831")
const LAMP := Color("ffbd69")
const PALE := Color("ffd8aa")
const BRASS := Color("cb8749")
const PASSENGER := Color("171421")


func build() -> Mesh:
	coat(Finish.PAINT)
	_body()
	_roof()
	for j: int in 2:
		var y: float = 1.531 + j * 1.728
		box(Vector3(0, y, 1.377), Vector3(11.817, 1.338, .18), GLASS, .073)
		for i: int in range(-4, 5):
			var x: float = i * 1.283
			var index: int = i + 4 + j * 9
			_window(Vector3(x, y, 1.484), index)
		for side: int in [-1, 1]:
			box(Vector3(5.847 * side, y, 1.397), Vector3(.191, 1.543, .236), BRASS, .036)
	for side: int in [-1, 1]:
		_truck(side)
		_nose(side)
	return finish()


func _body() -> void:
	var rows: Array[PackedVector3Array] = []
	for v: Vector3 in [
		Vector3(5.904, .354, 1.193),
		Vector3(6.183, .488, 1.354),
		Vector3(6.264, .704, 1.409),
		Vector3(6.234, 3.862, 1.366),
		Vector3(6.121, 4.118, 1.313)
	]:
		var ring := PackedVector3Array()
		for j: int in 32:
			var a: float = TAU * j / 32.
			var x: float = signf(cos(a)) * pow(absf(cos(a)), .221)
			var z: float = signf(sin(a)) * pow(absf(sin(a)), .181)
			@warning_ignore("return_value_discarded")
			ring.append(Vector3(x * v.x, v.y, z * v.z))
		rows.append(ring)
	skin(rows, RED, true, true)
	for y: float in [.443, 2.351, 4.021]:
		box(Vector3(0, y, 1.406), Vector3(11.791, .142, .345), BRASS, .068)
		box(Vector3(0, y, 1.588), Vector3(11.684, .057, .086), LAMP, .021)
	box(Vector3(0, .347, 0), Vector3(12.078, .211, 2.861), DARK, .206)


func _window(p: Vector3, index: int) -> void:
	var bulb: Color = PALE if index % 4 == 2 else LAMP
	box(p, Vector3(1.197, 1.177, .074), BRASS, .029)
	box(p + Vector3.BACK * .041, Vector3(1.104, 1.106, .054), bulb, .039)
	box(p + Vector3(.0, .326, .153), Vector3(1.169, .045, .086), IRON, .019)
	box(p + Vector3(-.613, .0, .13), Vector3(.167, 1.384, .158), RED, .031)
	box(p + Vector3(-.612, .0, .228), Vector3(.046, 1.122, .027), BRASS, .008)
	if index in [4, 9]:
		box(p + Vector3(.0, -.093, .138), Vector3(.066, .882, .042), IRON, .024)
	else:
		var x: float = .184 * sin(index * 2.178)
		_rider(p + Vector3(x, -.354, .122), index)
		if index in [1, 6, 13, 16]:
			_rider(p + Vector3(-signf(x) * .312, -.368, .156), index + 191)
	box(p + Vector3(.0, -.568, .178), Vector3(1.227, .091, .149), DARK, .038)


func _rider(p: Vector3, index: int) -> void:
	var h: float = .197 + .027 * sin(index * 3.721)
	var head := p + Vector3(.054 * sin(index * 7.), .249 + h * .42, .0)
	oval(p, Vector3(.192, h, .107), PASSENGER, 6)
	oval(head, Vector3(.124, .147, .117), PASSENGER, 7)
	if index % 3 == 0:
		oval(head + Vector3(0, .099, 0), Vector3(.192, .033, .168), GLASS, 6)
		oval(head + Vector3(0, .147, 0), Vector3(.137, .099, .149), PASSENGER, 6)
	if index % 5 == 1:
		oval(head + Vector3(.087, .117, .0), Vector3(.099, .094, .076), GLASS, 6)
	if index % 4 == 0 or index % 7 == 3:
		var hand := p + Vector3(.317, .482, .0)
		pipe([p, p + Vector3(.274, .134, 0.), hand], .061, PASSENGER)
		oval(hand, Vector3(.077, .087, .063), GLASS, 6)


func _roof() -> void:
	box(Vector3(0, 4.121, 0), Vector3(12.411, .233, 3.176), DARK, .24)
	box(Vector3(0, 4.238, 0), Vector3(12.323, .081, 3.091), BRASS, .241)
	box(Vector3(0, 4.381, 0), Vector3(10.361, .298, 1.877), RED, .23)
	for j: int in range(-7, 8):
		box(Vector3(.654 * j, 4.382, .947), Vector3(.504, .147, .076), LAMP, .036)
	for side: int in [-1, 1]:
		var apex := Vector3(.0, 5.78, .0)
		var knee := Vector3(side * 1.21, 5.151, -.074)
		pipe([Vector3(side * .733, 4.511, -.061), knee, apex], .064, IRON)
		drum(knee, .097, .171, BRASS, FACE)
	box(Vector3(0, 5.788, 0), Vector3(2.023, .074, .237), BRASS)


func _truck(side: int) -> void:
	for j: int in 2:
		var p := Vector3(side * (4.877 - j * 1.087), .382, 1.19)
		drum(p, .402, .411, GLASS, FACE)
		drum(p + Vector3.BACK * .246, .282, .127, IRON, FACE)
		drum(p + Vector3.BACK * .323, .139, .129, BRASS, FACE)
	box(Vector3(4.44 * side, .44, 1.589), Vector3(2.03, .099, .086), IRON)


func _nose(side: int) -> void:
	var p := Vector3(6.011 * side, 1.621, 1.067)
	box(p, Vector3(.309, 1.47, .473), RED, .148)
	oval(p + Vector3(.079 * side, .0, .109), Vector3(.209, .424, .208), GLASS, 8)
	oval(p + Vector3(.031 * side, -.58, .211), Vector3(.134, .134, .137), GLOW, 8)
	oval(p + Vector3(.031 * side, 1.643, .169), Vector3(.201, .39, .188), LAMP, 8)
	for i: int in 3:
		box(Vector3(side * 6.166, 2.287 + .155 * i, .0), Vector3(.241, .093, 1.941), BRASS, .071)
