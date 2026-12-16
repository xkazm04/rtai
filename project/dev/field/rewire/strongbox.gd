class_name RewireStrongbox09
extends RewireMetal09
## The hanging vault has a working door, three lamps, a rotary lock and a key.


func frame() -> RewireStrongbox09:
	box(Vector3.ZERO, Vector3(1.47, .913, .63), DARK, .084)
	box(Vector3(.021, 0, .033), Vector3(1.413, .886, .644), HEAT, .072)
	box(Vector3(.012, 0, .318), Vector3(1.245, .722, .117), INK, .023)
	box(Vector3(.012, 0, .38), Vector3(1.094, .591, .027), DARK, .021)
	for s: float in [-1., 1.]:
		box(Vector3(.628 * s, 0, 0), Vector3(.219, .976, .77), INK, .059)
		box(Vector3(.641 * s, 0, .031), Vector3(.132, 1.016, .751), GOLD, .033)
		for y: float in [-1., 1.]:
			var p := Vector3(.641 * s, .393 * y, .413)
			axle(p, Vector3.BACK * .045, .065, DARK, 8)
			axle(p + Vector3.BACK * .027, Vector3.BACK * .034, .04, ALLOY, 6)
		box(Vector3(.583 * s, .535, 0), Vector3(.156, .095, .284), STEEL)
		axle(Vector3(.583 * s, 2.1, 0), Vector3.UP * 3.108, .027, DARK, 8)
	for i: int in 3:
		box(Vector3(.244 * (i - 1), .464, .288), Vector3(.205, .153, .177), DARK, .024)
	box(Vector3(-.571, 0, .424), Vector3(.134, .586, .144), DARK, .032)
	for i: int in 5:
		axle(Vector3(-.583, -.249 + .123 * i, .433), Vector3.UP * .096, .073, STEEL)
	return self


func coins() -> RewireStrongbox09:
	for i: int in 7:
		var y: int = 3 + (3 * i) % 4
		for n: int in y:
			var p := Vector3(-.429 + i * .142, -.225 + n * .062, .391)
			axle(p, Vector3.UP * .057, .078, HEAT if (i + n) % 2 else GOLD)
			box(p + Vector3.BACK * .068, Vector3(.048, .038, .025), LAMP)
	return self


func gate() -> RewireStrongbox09:
	box(Vector3(.578, 0, .019), Vector3(1.055, .758, .126), DARK, .044)
	box(Vector3(.578, 0, .079), Vector3(.995, .701, .094), PALE, .044)
	box(Vector3(.578, 0, .121), Vector3(.935, .655, .061), INK, .031)
	for s: float in [-1., 1.]:
		for i: int in 4:
			box(
				Vector3(.578 + .374 * s, .183 - .12 * i, .154),
				Vector3(.091, .059, .019),
				GOLD,
				.003,
				Basis(Vector3.BACK, -.371)
			)
	return self


func lock() -> RewireStrongbox09:
	axle(Vector3.ZERO, Vector3.BACK * .116, .321, DARK, 18)
	axle(Vector3(0, 0, .063), Vector3.BACK * .054, .284, GOLD, 18)
	axle(Vector3(0, 0, .103), Vector3.BACK * .032, .222, STEEL, 18)
	axle(Vector3(0, 0, .133), Vector3.BACK * .044, .187, PALE, 18)
	for i: int in 8:
		var angle: float = TAU * i / 8.
		var p := Vector3(cos(angle) * .248, sin(angle) * .248, .092)
		axle(p, Vector3.BACK * .021, .021, INK, 7)
	axle(Vector3(0, .039, .159), Vector3.BACK * .021, .07, DARK)
	box(Vector3(0, -.045, .159), Vector3(.06, .104, .026), DARK)
	return self


func key() -> RewireStrongbox09:
	axle(Vector3(-.356, 0, 0), Vector3.RIGHT * .718, .051, GOLD)
	box(Vector3(-.101, -.086, 0), Vector3(.069, .146, .094), GOLD)
	box(Vector3(-.219, -.064, 0), Vector3(.067, .119, .083), HEAT)
	axle(Vector3(-.621, 0, 0), Vector3.RIGHT * .09, .088, HEAT)
	for i: int in 12:
		var a: float = TAU * i / 12
		var b: float = TAU * (i + 1) / 12
		var start := Vector3(-.86 + .185 * cos(a), .185 * sin(a), 0)
		var end := Vector3(-.86 + .185 * cos(b), .185 * sin(b), 0)
		wire(start, end, .049, LAMP if i == 4 else GOLD)
	return self
