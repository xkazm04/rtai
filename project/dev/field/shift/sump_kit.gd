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
	var sides := maxi(5, n >> 1)
	for i: int in n:
		var azimuth: float = i * TAU / n
		var a := Vector3(sin(azimuth), 0., cos(azimuth))
		var z := a.rotated(Vector3.UP, TAU / n)
		var prev := p - b.y * radii.y
		var last := prev
		var first := -b.y
		var second := first
		for j: int in range(1, sides + 1):
			var t: float = j * PI / sides
			var low := a * sin(t) - Vector3.UP * cos(t)
			var high := z * sin(t) - Vector3.UP * cos(t)
			var left := p + b * (low * radii)
			var right := p + b * (high * radii)
			var third := b * (low / radii).normalized()
			var fourth := b * (high / radii).normalized()
			if j > 1:
				point(prev, first)
				point(left, third)
				point(last, second)
			if j < sides:
				point(last, second)
				point(left, third)
				point(right, fourth)
			prev = left
			last = right
			first = third
			second = fourth


func hoop(p: Vector3, r: float, gauge: float, tone: Color, b: Basis = FACE) -> void:
	var sides: int = 20 if r < .18 else 40
	var a := b.z
	_surface.set_color(tone.srgb_to_linear())
	for i: int in range(1, sides + 1):
		var theta := TAU * i / sides
		var z := b.z * cos(theta) + b.x * sin(theta)
		var first := a
		var second := z
		for j: int in range(1, 9):
			var angle := TAU * j / 8.
			var third := z * cos(angle) + b.y * sin(angle)
			var fourth := a * cos(angle) + b.y * sin(angle)
			quad(
				p + a * r + first * gauge,
				p + z * r + second * gauge,
				p + z * r + third * gauge,
				p + a * r + fourth * gauge,
				[first, second, third, fourth]
			)
			first = fourth
			second = third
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
