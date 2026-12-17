class_name SumpKit01
extends ShiftKit01
## The reservoir uses broad enamel shapes for figures and a second, finer
## layer of copper rings, lamp cages and gold braid for local scale.

const AUBERGINE := Color("50205e")
const VELVET := Color("852057")
const OXBLOOD := Color("691d37")
const GRAPE := Color("391847")
const LEATHER := Color("411626")
const INLAY := Color("c67c35")
const PLATE := Color("814027")
const PATINA := Color("246b66")
const BOTTLE := Color("0d3741")
const WOOD := Color("74362b")
const LANTERN := Color("fff491")
const LILAC := Color("d086fc")
const JET := Color("180f22")
const SILK := Color("ffe6ba")


func oval(p: Vector3, radii: Vector3, tone: Color, b: Basis = Basis.IDENTITY, n: int = 12) -> void:
	_surface.set_color(tone.srgb_to_linear())
	var sides := maxi(4, n >> 1)
	for i: int in n:
		var azimuth: float = i * TAU / n
		var a := Vector3(sin(azimuth), 0., cos(azimuth))
		var z := a.rotated(Vector3.UP, TAU / n)
		var prev := p - b.y * radii.y
		var last := prev
		for j: int in range(1, sides + 1):
			var t: float = j * PI / sides
			var offset := p - b.y * cos(t) * radii.y
			var left := offset + b * (a * radii) * sin(t)
			var right := offset + b * (z * radii) * sin(t)
			if j > 1:
				_triangle(prev, last, left)
			if j < sides:
				_triangle(last, right, left)
			prev = left
			last = right


func hoop(p: Vector3, r: float, gauge: float, tone: Color, b: Basis = FACE) -> void:
	var a := p + b.z * r
	for i: int in range(1, 21):
		var theta := TAU * i / 20.
		var z := p + (b.z * cos(theta) + b.x * sin(theta)) * r
		tube(a, z, gauge, tone)
		a = z


func spigot(p: Vector3, r: float, tone: Color) -> void:
	drum(p, r, .084, JET, FACE)
	drum(p + Vector3.BACK * .048, r * .836, .08, tone, FACE)
	drum(p + Vector3.BACK * .075, r * .592, .06, JET, FACE)
	for i: int in 6:
		var axis := Basis(Vector3.BACK, i * PI / 3.)
		drum(p + axis.x * r * .75 + Vector3.BACK * .092, .029, .028, BRASS, FACE)


func lantern(p: Vector3, r: float, color: Color = LANTERN) -> void:
	drum(p, r * .84, r * 2.63, color)
	for s: float in [-1., 1.]:
		drum(p + Vector3.UP * 1.32 * r * s, r, .076, INLAY)
		drum(p + Vector3.UP * 1.66 * r * s, r * .65, .063, PLATE)
	for i: int in 5:
		var a := TAU * i / 5.
		drum(p + Vector3(sin(a), 0, cos(a)) * r * .86, r * .078, r * 2.76, JET)


func decanter(p: Vector3, tone: Color) -> void:
	drum(p + Vector3.UP * .156, .099, .286, tone)
	drum(p + Vector3.UP * .311, .041, .203, tone)
	drum(p + Vector3.UP * .418, .052, .044, INLAY)
	drum(p + Vector3.UP * .142, .102, .093, SILK)
