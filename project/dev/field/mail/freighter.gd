class_name MailFreighter
extends RefCounted
## Working coastal traffic. One hull carries stacked boxes. Its sister has
## a short run of pressure vessels and twin vapour lines on deck.

const WATER := Color("a3302a")
const COAL := Color("2f4253")
const OCHRE := Color("e08432")
const TEAL := Color("36817c")
const LINEN := Color("bfb59a")
const ALLOY := Color("6c768b")
const DARK := Color("283044")
const BULB := Color("ffc879")
const PALETTE := [WATER, TEAL, DARK, OCHRE, LINEN, COAL]
var _m := MailMetal.new()


func build(steel: ShaderMaterial, tanker: bool) -> ArrayMesh:
	_keel()
	_bridge()
	if tanker:
		_vessels()
	else:
		_freight()
	return MailBlock.layer(_m, steel)


func _keel() -> void:
	var plan := PackedVector2Array(
		[
			Vector2(7., 52.),
			Vector2(10., 48.),
			Vector2(10., -36.),
			Vector2(8., -44.),
			Vector2(3., -52.),
			Vector2(0., -54.)
		]
	)
	for side: int in [-1, 1]:
		for i: int in range(1, plan.size()):
			var fore := Vector3(plan[i].x * side, 6., plan[i].y)
			var aft := Vector3(plan[i - 1].x * side, 6., plan[i - 1].y)
			var u := aft * Vector3(.94, .13, .981)
			var v := fore * Vector3(.94, .13, .981)
			_m.quad(aft, fore, v, u, COAL)
			_m.quad(u, v, v - Vector3.UP * 5., u - Vector3.UP * 5., WATER)
			_m.quad(aft, fore, Vector3(0., 6., fore.z), Vector3(0., 6., aft.z), DARK)
			_m.girder(aft, fore, .372, LINEN)
		for j: int in 18:
			var p := Vector3(side * 10., 6., 44. - 4.65 * j)
			_m.cuboid(p + Vector3.UP * .43, Vector3(.191, .883, .19), ALLOY)
			_m.cuboid(
				p - Vector3.UP * .816, Vector3(.168, .364, .567), BULB if j % 5 == 1 else DARK
			)
		_m.cuboid(Vector3(side * 10., 6.918, 6.), Vector3(.112, .131, 80.), ALLOY)
	_m.cuboid(Vector3(0., 1., 51.), Vector3(14., 9.98, 2.), COAL)
	_m.cuboid(Vector3(0., 9., -43.), Vector3(.641, 7., .641), ALLOY)
	_m.cuboid(Vector3(0., 12.5, -43.), Vector3(1., .616, 1.), BULB)


func _bridge() -> void:
	for j: int in 3:
		var deck := Vector3(0., 7.5 + 3. * j, 35.)
		var gap := j * 1.27
		var wall := Vector3(16. - gap, 3., 18. - gap)
		_m.box(deck, wall, LINEN, 1.)
		_m.box(deck + Vector3.UP * .643, wall * Vector3(1.02, .224, 1.02), DARK, .8)
		_m.box(deck + Vector3.UP * 1.476, wall * Vector3(1.1, .153, 1.14), ALLOY, .8)
		for side: int in [-1, 1]:
			for i: int in 4:
				var p := deck + Vector3(side * (wall.x * .5 + .131), .541, -4. + i * 2.7)
				_m.cuboid(p, Vector3(.151, .577, 1.377), BULB if (i + j) % 3 else OCHRE)
	var mast := Vector3(0., 22., 33.)
	_m.cuboid(mast, Vector3(.589, 17., .583), COAL)
	for i: int in 3:
		_m.cuboid(mast + Vector3.UP * 3.2 * i, Vector3(9. - 2. * i, .47, .491), ALLOY)
	_m.drum(mast + Vector3.UP * 8.6, .48, .87, MailTower.DIODE)
	for side: int in [-1, 1]:
		var duct := Vector3(3.47 * side, 13., 45.)
		_m.drum(duct, 2.1, 14.4, WATER)
		_m.drum(duct + Vector3.UP * 5.8, 2.23, 1.1, LINEN)
		_m.drum(duct + Vector3.UP * 7., 2.23, 2., DARK)
		_m.cuboid(Vector3(8.264 * side, 13.4, 32.), Vector3(.61, .74, 1.), BULB)


func _vessels() -> void:
	for i: int in 4:
		var p := Vector3(0., 6.33, 15.2 - i * 14.)
		_m.ellipse(p, Vector3(7.7, 6.83, 6.713), LINEN, 14)
		_m.drum(p + Vector3.UP * 6.62, 1.32, .81, OCHRE)
		for s: float in [-1., 1.]:
			_m.cuboid(p + Vector3(s * 8.47, 1.53, .0), Vector3(.676, 1.36, 8.29), DARK)
			_m.cuboid(p + Vector3(s * 8.47, 2.217, .0), Vector3(.683, .196, 9.3), TEAL)
	for s: float in [-1., 1.]:
		_m.drum(Vector3(s * 8.47, 8.97, -7.), .381, 64., ALLOY, _m.FACE)


func _freight() -> void:
	for i: int in 5:
		for j: int in 5:
			var bay := Vector3((j - 2.) * 3.39, 7.53, 17.74 - i * 11.349)
			var level := 1 + floori(MailDistrict.variation(i, j) * 2.918)
			for k: int in level:
				var color: Color = PALETTE[(i + 2 * j + 3 * k) % PALETTE.size()]
				var pos := bay + Vector3.UP * k * 3.086
				_m.cuboid(pos, Vector3(3.274, 3.012, 11.16), color)
				_m.cuboid(pos + Vector3.BACK * 5.624, Vector3(.117, 2.85, .115), DARK)
				if k == level - 1:
					for edge: int in [-1, 1]:
						var rail := pos + Vector3(edge * 1.457, 1.536, .0)
						_m.cuboid(rail, Vector3(.167, .157, 11.157), ALLOY)
