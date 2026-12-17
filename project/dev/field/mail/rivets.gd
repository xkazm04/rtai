extends RefCounted
## Detail pass on the suspension frame. The wind bracing and walkways use
## the same datums as the main piers so the load paths meet at their shoes.

const RED := Color("bd4032")
const METAL := Color("885152")
const FLASH := Color("ff3222")
const LAMP := Color("ffb971")
const PALE := Color("ffe6ae")
const TRIM := Color("ab9671")
const WIRE := Color("627491")
const INK := Color("1f1b34")
var m: MailMetal
var _pier: float


## The end shoes collect both strands and the work lamps. Each steel
## saddle is keyed into the same concrete outcrop as the deck approach.
static func anchor(weld: MailMetal, at: Vector3, side: float, end: float) -> void:
	var core := at + Vector3.RIGHT * side * .47
	weld.box(core - Vector3.UP * .72, Vector3(8.61, 3.1, 8.44), INK, .793)
	weld.box(core + Vector3.UP * .81, Vector3(8.91, .491, 8.72), TRIM, .76)
	for dir: int in [-1, 1]:
		var bearing := core + Vector3.RIGHT * dir * 2.67
		weld.cuboid(bearing + Vector3.UP * 1.783, Vector3(1.34, 3.49, 5.962), METAL)
		var pin := bearing + Vector3(.0, 2.67, -end * 1.44)
		weld.drum(pin, .981, 1.77, INK, weld.AXLE)
		weld.drum(pin, .723, 1.96, TRIM, weld.AXLE)
		weld.drum(pin, .427, 2.14, RED, weld.AXLE)
		weld.cuboid(bearing + Vector3.UP * 3.708, Vector3(1.22, .42, 4.12), LAMP)
		for j: int in [-1, 1]:
			var p := bearing + Vector3(dir * 1.341, .39, j * 3.321)
			weld.drum(p, .397, 1.71, METAL)
			weld.drum(p + Vector3.UP, .47, .263, RED)
	var drum := core + Vector3(.0, 2.187, -end * 1.16)
	weld.drum(drum, 1.67, 3.957, WIRE, weld.AXLE)
	for offset: float in [-1.76, -.11, 1.86]:
		weld.drum(drum + Vector3.RIGHT * offset, 1.74, .247, INK, weld.AXLE)
	weld.cuboid(core + Vector3(.0, 1.43, end * 2.86), Vector3(4., 1.081, .781), RED)


func fit(assembly: MailMetal, pier: float, length: float) -> void:
	m = assembly
	_pier = pier
	for station: float in [.0, length]:
		var origin := Vector3.FORWARD * station
		for side: int in [-1, 1]:
			_shaft(origin, side)
		for y: float in [55., 76., 93.]:
			_walkway(origin + Vector3.UP * y)
			if y != 93.:
				_gussets(origin + Vector3.UP * y)
	for side: int in [-1, 1]:
		_tracks(side)


func _walkway(p: Vector3) -> void:
	var sill := p + Vector3(0., -.17, 4.)
	m.cuboid(sill, Vector3(89., .41, 2.21), METAL)
	m.cuboid(sill + Vector3.BACK, Vector3(89., .397, .341), INK)
	m.cuboid(sill + Vector3.UP * 1.53 + Vector3.BACK, Vector3(89., .137, .134), TRIM)
	for i: int in range(-14, 15):
		var rail := sill + Vector3(i * 3.091, .637, 1.)
		m.cuboid(rail, Vector3(.136, 1.72, .171), WIRE)
		if i % 2:
			continue
		var fix := rail + Vector3.DOWN * .64
		m.girder(fix, fix + Vector3(0., -1.78, -1.44), .276, INK)
		m.cuboid(fix, Vector3(1.36, .741, .589), METAL)
		m.cuboid(fix + Vector3.BACK * .393, Vector3(.971, .38, .217), LAMP)
		m.cuboid(fix + Vector3(0., -2.167, -4.92), Vector3(1.29, .793, 7.6), RED)
		m.cuboid(fix + Vector3(0., -2.621, -4.94), Vector3(.524, .227, 5.38), PALE)


func _gussets(p: Vector3) -> void:
	for i: int in 6:
		var u := p + Vector3.RIGHT * (i - 3.) * _pier / 3.
		var v := u + Vector3.RIGHT * _pier / 3.
		var peak := Vector3.UP * 18.
		var mid := (u + v + peak) * .5
		for j: int in [-1, 1]:
			var edge := Vector3(j * .821, .0, .943)
			m.girder(u + edge, v + edge + peak, .252, METAL)
			m.girder(v + edge, u + edge + peak, .252, METAL)
		m.cuboid(
			mid + Vector3.BACK * 1.57, Vector3(2.84, 2.84, .71), INK, Basis(Vector3.BACK, PI * .25)
		)
		m.cuboid(
			mid + Vector3.BACK * 1.973, Vector3(1., 1., .42), LAMP, Basis(Vector3.BACK, PI * .25)
		)
		var led := u.lerp(v, .5) + Vector3.UP * 2.78
		m.cuboid(led, Vector3(6.7, .754, 2.61), INK)
		m.cuboid(led + Vector3.UP * .463, Vector3(5.96, .347, 1.27), LAMP)


func _shaft(root: Vector3, side: int) -> void:
	var low := root + Vector3((_pier + 6.) * side, -54., 0.)
	var high := root + Vector3(_pier * side, 99., 0.)
	for sign_z: float in [-1., 1.]:
		var d := Vector3(4.361 * side, 0., sign_z * 2.96)
		m.girder(low + d, high + d, .653, METAL)
		m.girder(low + d * 1.076, high + d * 1.076, .252, TRIM)
		m.girder(low + d * 1.161, high + d * 1.161, .177, WIRE)
		var bar := Vector3(-3.867 * side, .0, sign_z * 2.91)
		m.girder(low + bar, high + bar, .918, INK)
		m.girder(low + bar * 1.123, high + bar * 1.123, .264, TRIM)
	var spine := Vector3.BACK * 4.132
	m.girder(low + spine, high + spine, .43, INK)
	for k: int in range(2, 10):
		var d := low.lerp(high, .14 + k * .09)
		var upper := d + Vector3(5.84 * side, .0, .0)
		m.cuboid(upper, Vector3(3.13, .52, 9.02), METAL)
		m.cuboid(
			upper + Vector3.BACK * 4.676, Vector3(2.33, .319, .427), FLASH if k % 3 == 0 else LAMP
		)
		for j: int in [-1, 1]:
			var rib := d + Vector3(j * 3., 0., 4.012)
			m.girder(rib, rib + Vector3(-j * 2.92, 6.62, .0), .317, METAL)
			m.girder(rib, rib + Vector3(-j * 2.92, -6.62, .0), .317, METAL)
			var bolt := d + Vector3(j * 3.168, -.876, 4.607)
			m.cuboid(bolt, Vector3(.763, 2.53, .493), INK)
			m.cuboid(bolt + Vector3.BACK * .292, Vector3(.379, .447, .14), TRIM)


func _tracks(side: int) -> void:
	# Lamps sit above the maintenance lane, outboard of the maximum bank.
	for i: int in 37:
		var p := Vector3(44.47 * side, -19.3, 188. - i * 23.4)
		var h := 5.61 if i % 3 == 0 else 3.78
		var top := p + Vector3.UP * h
		m.girder(p - Vector3.UP * 2., top, .294, INK)
		m.girder(top, top + Vector3.RIGHT * side * 1.741, .412, METAL)
		m.cuboid(top + Vector3.RIGHT * side * .984, Vector3(1.571, .561, .624), LAMP)
		m.cuboid(p, Vector3(.948, 2.561, .943), INK)
		m.cuboid(p + Vector3.UP * 1.26, Vector3(1., .261, 1.), TRIM)
		if i % 3 == 0:
			m.cuboid(top + Vector3.UP * .565, Vector3(.526, .59, .54), FLASH)
