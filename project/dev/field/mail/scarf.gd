class_name MailScarf
extends Node3D
## Short fabric tag fixed to the collar. Each joint follows the movement
## of its neighbor, so a change of direction travels from knot to tip.

const PIECES := 7
const SPAN := .114
var _knot: MeshInstance3D
var _links: Array[MeshInstance3D] = []
var _angles := PackedVector3Array()


func setup(paint: ShaderMaterial) -> void:
	var m := MailMetal.new()
	m.box(Vector3.ZERO, Vector3(.173, .15, .097), MailRivet.STRIPE, .036)
	_knot = MailMetal.mount(self, m.finish(), paint)
	for i: int in PIECES:
		m = MailMetal.new()
		var tone := MailRivet.STRIPE if i % 2 == 0 else MailMetal.CARBON
		var b := Vector3(.157 - .004 * i, .035, SPAN + .032)
		m.cuboid(Vector3.BACK * SPAN * .5, b, tone)
		if i == PIECES - 1:
			m.cuboid(Vector3(0, .006, .094), Vector3(b.x, .038, .023), MailRivet.CREAM)
		_links.append(MailMetal.mount(self, m.finish(), paint))
		@warning_ignore("return_value_discarded")
		_angles.append(Vector3(0, -.96, 0))


func advance(ride: MailRide) -> void:
	position = ride.body * Vector3(-.25, .25, .287)
	var p := Vector3.ZERO
	var drift := ride.force.x * .465
	var flex := ride.flap * (.193 + ride.thrust * .109)
	var current := Vector3(ride.brake * .356 + .09 + flex, -.949 - drift, -.268 + flex)
	for i: int in PIECES:
		var old := _angles[i]
		var angle := old.lerp(current, .418)
		current = old
		_angles[i] = angle
		var cloth := _links[i]
		cloth.rotation = angle
		cloth.position = p
		p += cloth.basis.z * SPAN
