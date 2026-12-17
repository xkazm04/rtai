extends "res://dev/field/exit/loft.gd"
## Articulated port cranes and the excursion launches beneath the bridge.
const BONE := Color("bd9561")
const RUST_RED := Color("9b3d2c")
const JADE := Color("64ebfa")
const ROSE := Color("fe3462")
const GLASS := Color("172337")


func shore() -> Mesh:
	coat(Finish.PAINT)
	box(Vector3(0, .39, 0), Vector3(23., 4.1, 23.24), INK, .634)
	box(Vector3(0, 2.4, 0), Vector3(23.87, .31, 23.24), IRON, .073)
	box(Vector3(0, 2.864, 0), Vector3(23.16, .518, 23.03), DARK)
	for j: int in range(-2, 3):
		var p := Vector3(11.57, 2.91, j * 4.63)
		box(p, Vector3(.801, .211, 1.763), JADE if j else GLOW)
		drum(p + Vector3.UP * 2.881, .137, 5.866, IRON)
		oval(p + Vector3.UP * 5.96, Vector3(.344, .449, .311), GLOW, 7)
	for i: int in 2:
		var tint: Color = RUST_RED if i else GLASS
		var p := Vector3(2.61, 4.655, (i - .5) * 8.634)
		box(p, Vector3(5.831, 3.512, 7.838), tint, .281)
		box(p + Vector3.UP * 1.72, Vector3(5.93, .273, 7.943), STEEL)
		for j: int in range(-4, 5):
			box(p + Vector3(2.91, 0., j * .812), Vector3(.242, 3.546, .154), IRON)
	return finish()


func crane() -> Mesh:
	coat(Finish.PAINT)
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			var p := Vector3(4.91 * x, .0, 4.16 * z)
			var q := Vector3(2.146 * x, 19., 1.61 * z)
			pipe([p, q], .497, RUST_RED)
			pipe([p, Vector3(2.146 * x, 19., -1.61 * z)], .21, IRON)
			pipe([q, Vector3(0., 29., .0)], .239, BONE)
	box(Vector3(0, 17., 0), Vector3(8.7, 1.115, 8.36), IRON, .348)
	box(Vector3(-2.51, 20.06, 0), Vector3(9.43, 4.37, 5.78), RUST_RED, .311)
	var top := Vector3(0, 29.24, 0)
	oval(top, Vector3(.317, .433, .317), ROSE, 8)
	for hand: int in [-1, 1]:
		var windows := Vector3(-2.1, 20.672, 2.911 * hand)
		for i: int in range(-2, 3):
			box(windows + Vector3.RIGHT * i * 1.377, Vector3(1.241, 1.44, .115), GOLD)
		var pin := Vector3(0, 19.89, 1.37 * hand)
		var tip := pin + Vector3(22.84, 8.131, .0)
		pipe([pin, tip], .357, BONE)
		pipe([pin + Vector3.UP * 1.74, tip], .278, RUST_RED)
		pipe([tip, top], .091, IRON)
		pipe([pin - Vector3.RIGHT * 6.452, top], .097, IRON)
		for j: int in 9:
			var p := pin.lerp(tip, j * .105)
			pipe([p, p + Vector3.UP * (1.72 - j * .164)], .137, BONE)
		pipe([tip, Vector3(tip.x, 8., tip.z)], .072, STEEL)
		oval(tip, Vector3.ONE * .237, ROSE, 7)
	box(Vector3(22.84, 7.946, 0), Vector3(2.17, 1.36, 5.26), RUST_RED, .224)
	return finish()


func launch() -> Mesh:
	coat(Finish.PAINT)
	var hull: Array[PackedVector3Array] = []
	for i: int in 19:
		var u: float = i / 18.
		var size: float = minf(1., .04 + sin(u * 2.48) * 1.48)
		var z: float = u * 25. - 13.
		hull.append(
			PackedVector3Array(
				[
					Vector3(-3.87 * size, 2.14, z),
					Vector3(-3.63 * size, .44, z),
					Vector3(-2.39 * size, -1.23, z),
					Vector3(2.39 * size, -1.23, z),
					Vector3(3.63 * size, .44, z),
					Vector3(3.87 * size, 2.14, z)
				]
			)
		)
	skin(hull, GLASS)
	oval(Vector3(0, 2., -.646), Vector3(3.84, .527, 11.413), BONE, 12)
	for level: int in 2:
		var p := Vector3(0, 3.26 + level * 2.273, 1.01)
		var n: int = 6 - level * 2
		box(p, Vector3(5.81, 2.214, 16.78 - level * 4.273), INK, .425)
		box(p + Vector3.UP * 1.047, Vector3(6.496, .416, 17.221 - level * 4.43), IRON, .245)
		for hand: int in [-1, 1]:
			for i: int in range(-n, n + 1):
				var at := p + Vector3(hand * 2.909, 0, i * 1.292)
				box(at, Vector3(.214, 1.44, 1.102), GLOW if i % 2 else GOLD)
				oval(at + Vector3(.367 * hand, 1.13, 0), Vector3.ONE * .146, JADE, 6)
	drum(Vector3(0, 8.53, 0), .133, 4.732, IRON)
	oval(Vector3(0, 10.94, 0), Vector3.ONE * .247, ROSE, 7)
	return finish()
