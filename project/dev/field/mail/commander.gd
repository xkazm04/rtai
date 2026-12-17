class_name MailCommander
extends RefCounted
## The leader flies a heavier canard delta. Its jaw inlets are visible in
## the head-on pass. The same gold line carries around each nacelle to the
## exhausts so the leader stays identifiable after banking away.

const COAL := Color("171728")
const CARMINE := Color("8c151f")
const SLATE := Color("40364a")
const COPPER := Color("bb7334")
const GOLD := Color("ffd462")
const SIGNAL := Color("fff5ad")
var _m: MailMetal


func build(m: MailMetal) -> void:
	_m = m
	for side: int in [-1, 1]:
		_canard(side)
		_intake(side)
		_engine(side)
		_crown(side)
	_belly()
	_beak()


func _canard(s: int) -> void:
	var a := Vector3(.431 * s, .027, -3.32)
	var b := Vector3(2.42 * s, .143, -1.897)
	var c := Vector3(2.33 * s, .19, -1.514)
	var d := Vector3(.596 * s, .136, -2.251)
	var offset := Vector3.DOWN * .081
	_m.quad(a, b, c, d, COAL)
	_m.quad(a + offset, d + offset, c + offset, b + offset, CARMINE)
	_m.quad(a, a + offset, b + offset, b, GOLD)
	_m.quad(b, b + offset, c + offset, c, GOLD)
	_m.quad(c, c + offset, d + offset, d, SLATE)
	for j: int in 2:
		var y := Vector3.UP * .014 + (offset + Vector3.DOWN * .028) * j
		var h := a.lerp(d, .163) + y
		var k := b.lerp(c, .213) + y
		_m.quad(a + y, b + y, k, h, GOLD)
		_m.quad(h.lerp(k, .681), k, c + y, d.lerp(c, .72) + y, COPPER)
	_m.girder(c, b, .087, GOLD)
	_m.drum(b, .067, .267, SIGNAL, _m.FACE)


func _intake(s: int) -> void:
	var axis := Basis(Vector3.BACK, s * .246)
	var p := Vector3(s * .888, -.251, -1.022)
	_m.box(p, Vector3(.961, .831, 1.666), CARMINE, .164, axis)
	var rim := p + Vector3.FORWARD * .826
	_m.box(rim, Vector3(.991, .866, .294), GOLD, .141, axis)
	rim += Vector3.FORWARD * .119
	_m.box(rim, Vector3(.921, .696, .181), COAL, .112, axis)
	for j: int in 4:
		var vent := rim + axis.y * (j - 1.5) * .117 + Vector3.FORWARD * .097
		_m.cuboid(vent, Vector3(.747, .029, .069), COPPER if j % 2 == 0 else SLATE, axis)
	var slot := p + axis.x * s * .417 + Vector3.UP * .172
	_m.box(slot, Vector3(.191, .116, 1.343), COAL, .023, axis)
	_m.box(slot + Vector3.RIGHT * s * .087, Vector3(.043, .047, 1.162), GOLD, .008, axis)


func _engine(s: int) -> void:
	var p := Vector3(s * .993, -.042, .627)
	_m.drum(p, .481, 2.284, CARMINE, _m.FACE)
	for i: int in 4:
		var z := p + Vector3.BACK * (.257 + i * .134)
		_m.drum(z, .487, .067, COPPER, _m.FACE)
	var tip := p + Vector3.BACK * 1.073
	_m.drum(tip, .488, .214, COAL, _m.FACE)
	_m.drum(tip + Vector3.BACK * .13, .451, .151, GOLD, _m.FACE)
	_m.drum(tip + Vector3.BACK * .22, .43, .127, COAL, _m.FACE)
	_m.drum(tip + Vector3.BACK * .307, .371, .097, COPPER, _m.FACE)
	_m.drum(tip + Vector3.BACK * .369, .294, .136, SIGNAL, _m.FACE)
	_m.drum(tip + Vector3.BACK * .436, .172, .074, _m.CITRUS, _m.FACE)
	for i: int in 12:
		var theta := TAU * i / 12.
		var ridge := tip + Vector3(sin(theta) * .442, cos(theta) * .442, .312)
		_m.cuboid(ridge, Vector3(.177, .059, .438), SLATE, Basis(Vector3.BACK, -theta))


func _crown(s: int) -> void:
	var a := Vector3(.876 * s, .348, .043)
	var b := Vector3(1.256 * s, .376, 1.771)
	var c := Vector3(1.486 * s, 1.897, 2.381)
	var d := Vector3(1.351 * s, 1.933, 1.967)
	for layer: int in [-1, 1]:
		var shift := Vector3.RIGHT * .042 * layer
		_m.quad(a + shift, b + shift, c + shift, d + shift, COAL)
		var upper := shift + Vector3.RIGHT * .019 * layer
		var u := a.lerp(d, .71) + upper
		var v := b.lerp(c, .71) + upper
		_m.quad(u, v, c + upper, d + upper, GOLD)
		_m.stripe(a.lerp(d, .576) + upper, b.lerp(c, .514) + upper, Vector3.RIGHT, .063, COPPER)
	_m.girder(a, d, .099, GOLD)
	_m.girder(d, c, .083, CARMINE)
	_m.girder(b, c, .085, COPPER)


func _beak() -> void:
	_m.drum(Vector3(.0, -.153, -5.43), .043, .751, COAL, _m.FACE)
	_m.drum(Vector3(.0, -.15, -5.779), .042, .083, GOLD, _m.FACE)
	for side: int in [-1, 1]:
		var p := Vector3(.486 * side, .317, -2.671)
		var q := Vector3(.354 * side, .147, -3.93)
		_m.girder(p, q, .064, GOLD)
		for j: int in 5:
			var blade := p.lerp(q, .148 * j)
			_m.girder(blade, blade + Vector3(.094 * side, -.228, .161), .052, COPPER)


func _belly() -> void:
	var p := Vector3(0., -.611, -.551)
	_m.box(p, Vector3(.941, .289, 1.778), COAL, .129)
	for i: int in 6:
		var vent := p + Vector3(0., -.143, -.681 + i * .233)
		_m.cuboid(vent, Vector3(.641, .064, .083), COPPER)
	for side: int in [-1, 1]:
		_m.girder(
			p + Vector3(side * .43, -.121, -.761), Vector3(side * .167, -.354, -3.226), .093, SLATE
		)
