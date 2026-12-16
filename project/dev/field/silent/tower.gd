extends SilentArt06
## A bonded warehouse under the open deck. The lower service landing carries
## the floor out of frame and keeps the roof connected to the port.


func support() -> Mesh:
	box(Vector3(1.882, -13.21, -1.969), Vector3(23.363, 25.535, 23.175), ASH, .151)
	for i: int in 4:
		var y: float = -1.674 - 5.73 * i
		_level(y)
	for i: int in range(-2, 3):
		_strut(Vector3(1.77 + i * 5.619, -.378, 9.962))
	_front()
	return finish()


func _level(y: float) -> void:
	var p := Vector3(1.923, y, -2.047)
	box(p, Vector3(24.213, .479, 24.341), BOLT, .103)
	box(p + Vector3.UP * .248, Vector3(24.161, .092, 24.252), SAFETY, .057)
	box(p - Vector3.UP * 2.013, Vector3(23.665, 2.218, 23.736), DEEP, .075)
	for d: int in [-1, 1]:
		var edge := p + Vector3(12.078 * d, .0, .0)
		for j: int in range(-2, 3):
			var pillar := edge + Vector3(.0, -1.745, 5.691 * j)
			box(pillar, Vector3(.653, 5.45, .748), HULL, .076)
			box(pillar + Vector3.UP * 2.187, Vector3(.738, .861, .937), SKY, .065)


func _strut(p: Vector3) -> void:
	box(p - Vector3.UP * 9.101, Vector3(.724, 18.27, .477), SKY, .085)
	box(p - Vector3.UP * 1.013, Vector3(.813, 1.832, .637), BOLT, .043)
	for i: int in 4:
		var bracket := p + Vector3(.0, -2.501 - i * 4.182, .0)
		box(bracket, Vector3(1.237, .74, .643), NAVY, .061)
		box(bracket + Vector3(.0, .0, .356), Vector3(.657, .264, .14), SAFETY, .049)


func _front() -> void:
	var q := Vector3(2.391, -.264, 11.311)
	box(q, Vector3(12.123, .44, 2.944), ASH, .044)
	for n: int in 38:
		var slat := q + Vector3((n - 18.5) * .291, .264, .0)
		box(slat, Vector3(.185, .103, 2.599), BOLT, .026)
	for d: int in [-1, 1]:
		box(q + Vector3(d * 5.751, .203, .0), Vector3(.394, .166, 2.996), SAFETY, .027)
		box(q + Vector3(0., .229, 1.107 * d), Vector3(11.727, .141, .161), CLIP, .031)
	box(Vector3(11.216, -.271, 11.43), Vector3(5.961, .547, 3.456), BOLT, .05)
	for i: int in 7:
		var rise: float = -.116 * i
		box(Vector3(10.462, rise, 10.392 + i * .336), Vector3(3.682, .183, .334), ASH, .032)
		box(
			Vector3(10.462, rise + .079, 10.511 + i * .336), Vector3(3.621, .033, .074), LEMON, .013
		)
