extends RefCounted
## Compact silhouettes for the land along the airport viaduct. All dimensions in metres.

const PAINT := Color("fff3dc")
const STEEL := Color("afb9d0")
const BLUE := Color("19609f")
const GLASS := Color("1679ae")
const NAVY := Color("284470")
const GOLD := Color("ffbd18")
const AMBER := Color("ee8925")


func tower() -> Mesh:
	var a := ExitCast04.new()
	a.drum(Vector3(0, 6., 0), 3., 27., PAINT)
	a.drum(Vector3(0, 8., 0), 3.12, .64, STEEL)
	a.drum(Vector3(0, 18.3, 0), 3.6, .6, STEEL)
	a.drum(Vector3(0, 18.82, 0), 4.3, .52, NAVY)
	a.drum(Vector3(0, 19.3, 0), 4.92, .57, BLUE)
	a.drum(Vector3(0, 20.56, 0), 5.24, 2.44, GLASS)
	a.drum(Vector3(0, 21.64, 0), 5.72, .47, PAINT)
	a.drum(Vector3(0, 22.43, 0), 5.64, 1.15, GOLD)
	a.drum(Vector3(0, 23.1, 0), 5.78, .23, PAINT)
	a.drum(Vector3(0, 23.75, 0), 3.99, 1.24, BLUE)
	a.drum(Vector3(0, 24.39, 0), 4.07, .23, PAINT)
	for i: int in 24:
		var b := Basis(Vector3.UP, TAU * i / 24.)
		a.tube(b * Vector3(0, 19.1, 4.83), b * Vector3(0, 21.61, 5.48), .078, STEEL)
		a.box(b * Vector3(0, 22.48, 5.647), Vector3(.774, .235, .133), PAINT, .035, b)
		a.box(b * Vector3(0, 23.77, 3.951), Vector3(.085, 1.33, .132), STEEL, .03, b)
		if i % 2 == 0:
			a.box(b * Vector3(0, 10.8, 3.), Vector3(.21, 14.4, .136), STEEL, .04, b)
		if i % 6 == 0:
			var tip: Vector3 = b * Vector3(0, 27.8 + 1.6 * sin(i * 1.4), 3.603)
			a.tube(b * Vector3(0, 24., 3.603), tip, .075, PAINT)
			a.drum(tip, .142, .34, AMBER)
	return a.finish()


func terminal() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, -1., 0), Vector3(32., 13., 13.), PAINT, .71)
	a.box(Vector3(0, 4.96, 0), Vector3(32.4, 1.41, 13.4), NAVY, .55)
	a.box(Vector3(0, 5.6, 0), Vector3(32.9, .45, 13.7), PAINT, .46)
	a.box(Vector3(0, 7.23, 0), Vector3(31.52, 3.215, 12.41), GLASS, .76)
	a.box(Vector3(0, 8.52, 0), Vector3(32.41, .4, 13.17), PAINT, .744)
	a.box(Vector3(0, 9.21, 0), Vector3(32.93, 1.31, 13.41), GOLD, .686)
	a.box(Vector3(0, 9.96, 0), Vector3(32.96, .28, 13.68), PAINT, .727)
	for side: float in [-1., 1.]:
		for i: int in range(-9, 10):
			a.box(Vector3(i * 1.67, 7., side * 6.211), Vector3(.111, 2.92, .126), PAINT)
			if i % 3 == 0:
				a.box(Vector3(i * 1.67, 2., side * 6.611), Vector3(3.83, 4.03, .187), BLUE)
				a.box(Vector3(i * 1.67, 9.16, side * 6.732), Vector3(2.23, .37, .075), PAINT)
		for j: int in range(-3, 4):
			a.box(Vector3(side * 15.731, 7.01, j * 1.778), Vector3(.154, 3.066, .165), PAINT)
	return a.finish()


func crane() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, 12.9, 0), Vector3(16., 1.12, 2.13), GOLD, .21)
	a.box(Vector3(0, 12.18, 0), Vector3(15.8, .26, 1.842), NAVY, .18)
	for x: float in [-1., 1.]:
		var apex := Vector3(x * 5.621, 12.9, 0)
		var base := Vector3(x * 7.42, .212, 0)
		a.box(base, Vector3(1.954, 1.38, 4.07), NAVY)
		a.box(
			base.lerp(apex, .5),
			Vector3(1.133, 13.6, 1.61),
			GOLD,
			.145,
			Basis(Vector3.BACK, .141 * x)
		)
		a.box(apex, Vector3(2.14, 1.56, 2.34), AMBER, .113)
		for z: float in [-1., 1.]:
			a.tube(
				Vector3(2.641 * x, 12.53, z * .87), Vector3(5.83 * x, 9.14, z * .795), .187, GOLD
			)
			a.drum(Vector3(5.701 * x, 12.828, z * 1.205), .37, .11, NAVY, ExitCast04.FACE)
			a.drum(Vector3(5.701 * x, 12.828, z * 1.27), .16, .19, STEEL, ExitCast04.FACE)
			a.tube(
				Vector3(1.52 * x, 12.29, z * .877), Vector3(.96 * x, 8.345, z * .612), .053, NAVY
			)
	a.box(Vector3(0, 11.86, 0), Vector3(3.627, 1.03, 2.263), BLUE)
	a.box(Vector3(0, 8.41, 0), Vector3(2.74, .44, 1.64), AMBER)
	_crate(a, Vector3(0, 7.3, 0), GOLD)
	return a.finish()


func stack() -> Mesh:
	var a := ExitCast04.new()
	for i: int in range(-2, 3):
		_crate(a, Vector3(i * 3.116, 1., 0), STEEL if i == 0 else PAINT)
		_crate(a, Vector3(i * 3.116, 2.817, 0), AMBER if i % 2 == 0 else STEEL)
		if i == 1 or i == -2:
			_crate(a, Vector3(i * 3.116, 4.641, 0), PAINT)
	return a.finish()


func _crate(a: ExitCast04, p: Vector3, c: Color) -> void:
	a.box(p, Vector3(2.93, 1.78, 1.948), c, .132)
	for u: float in [-1., 1.]:
		a.box(p + Vector3(u * 1.194, 0, 0), Vector3(.136, 1.856, 2.021), NAVY, .033)
		a.box(p + Vector3(.552, .133, u * .99), Vector3(.653, .418, .078), PAINT)
		a.box(p + Vector3(.552, .124, u * 1.034), Vector3(.362, .105, .034), BLUE)


func pier() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, -.56, 0), Vector3(19.2, 1.122, 19.1), STEEL, .14)
	a.box(Vector3(0, -1.41, 0), Vector3(18.9, .82, 18.82), NAVY, .14)
	for x: float in [-1., 1.]:
		for z: float in [-1., 1.]:
			_pile(a, Vector3(x * 7.65, .0, z * 7.611), .747)
			a.drum(Vector3(x * 7.65, -2.14, z * 7.611), 1.21, .813, STEEL)
	return a.finish()


func support() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, -1.61, 0), Vector3(15.41, 1.67, 2.35), STEEL, .18)
	a.box(Vector3(0, -2.52, 0), Vector3(10.24, 1.03, 2.04), NAVY, .08)
	for x: float in [-1., 1.]:
		var at := Vector3(x * 3.78, 0, 0)
		_pile(a, at, 1.025)
		var brace := Basis(Vector3.BACK, -x * .823)
		a.box(Vector3(x * 4.9, -3.96, 0), Vector3(1.28, 4.24, 1.72), STEEL, .13, brace)
		a.box(Vector3(x * 5.97, -2.62, 0), Vector3(1.51, .472, 1.817), NAVY, .08)
	return a.finish()


func _pile(a: ExitCast04, p: Vector3, r: float) -> void:
	a.drum(p + Vector3.DOWN * 19.431, r, 33.16, PAINT)
	a.drum(p + Vector3.DOWN * 4.38, r * 1.074, 4.21, STEEL)
	a.drum(p + Vector3.DOWN * 3.24, r * 1.293, 2.18, NAVY)
	for y: float in [6.68, 13.43, 20.18, 26.93]:
		a.drum(p + Vector3.DOWN * y, r * 1.021, .18, STEEL)
	a.drum(p + Vector3.DOWN * 7.18, r * 1.038, .623, GOLD)
	a.drum(p + Vector3.DOWN * 16.74, r * 1.147, 2.14, STEEL)
	a.drum(p + Vector3.DOWN * 17.84, r * 1.284, .494, NAVY)


func apron() -> Mesh:
	var a := ExitCast04.new()
	a.box(Vector3(0, -1., 0), Vector3(87., 2., 36.), STEEL, .73)
	a.box(Vector3(0, -2.16, 0), Vector3(84.62, .84, 34.41), NAVY, .57)
	a.box(Vector3(0, .026, 1.3), Vector3(86.97, .05, 30.23), BLUE)
	for i: int in range(-4, 5):
		a.box(Vector3(i * 9.39, .075, 1.3), Vector3(4.41, .03, .447), PAINT)
		for edge: int in [-1, 1]:
			var p := Vector3(i * 9.42, .0, edge * 15.3)
			a.box(p + Vector3.UP * .46, Vector3(6.217, .88, .674), NAVY, .124)
			a.box(p + Vector3.UP * .68, Vector3(4.397, .374, .787), GOLD)
			a.drum(p + Vector3.UP * .738, .174, 1.576, PAINT)
			a.drum(p + Vector3.UP * 1.63, .196, .24, BLUE)
			if i % 2 == 0:
				_pile(a, p, 1.244)
				a.drum(p + Vector3.DOWN * 1.607, 1.873, 3.126, STEEL)
	return a.finish()
