class_name CloudHangar03
extends RefCounted
## The sorting bay and its two working cranes sit behind the party.


static func bay() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.box(Vector3(0, 3, -2.61), Vector3(10.21, 6, 5.42), m.CREAM, .21)
	m.box(Vector3(0, 2.38, .21), Vector3(8.7, 4.59, .49), m.NIGHT, .17)
	m.box(Vector3(0, 2.17, .476), Vector3(8.43, 4.226, .19), m.SLATE, .051)
	for i: int in 18:
		m.box(Vector3(0, .29 + i * .211, .596), Vector3(8.41, .054, .084), m.INK)
	m.box(Vector3(0, 4.732, .911), Vector3(9.519, .689, 2.733), m.MILK, .23)
	m.box(Vector3(0, 5.238, .842), Vector3(9.913, .439, 2.82), m.EDGE, .16)
	m.box(Vector3(-.43, 6.122, -1.27), Vector3(8.311, .992, 3.98), m.INK, .29)
	m.box(Vector3(-.43, 6.817, -1.27), Vector3(8.641, .42, 4.018), m.CREAM, .19)
	m.box(Vector3(-.43, 7.284, -1.45), Vector3(6.116, .61, 3.46), m.SLATE, .18)
	_docks(m)
	return m.finish()


static func _docks(m: CloudMetal03) -> void:
	for i: int in 9:
		var x: float = -3.88 + i * .86
		m.box(Vector3(x, 6.121, .729), Vector3(.774, .79, .142), m.OCEAN)
		m.box(Vector3(x, 6.121, .81), Vector3(.711, .62, .042), m.SKY)
		m.box(Vector3(x, 5.09, 2.255), Vector3(.836, .115, .066), m.IRON)
		m.bolt(Vector3(x + .322, 5.087, 2.291), .032)
	for i: int in 5:
		m.box_light(Vector3(-3.65 + 1.77 * i, 4.321, 2.239), Vector3(1.122, .086, .093), m.SUN)
	for s: float in [-1., 1.]:
		m.box(Vector3(4.707 * s, 2.196, .986), Vector3(.87, 4.392, 2.214), m.MILK, .172)
		m.box(Vector3(4.66 * s, 1.43, 2.061), Vector3(.621, 2.992, .166), m.IRON, .063)
		m.box(Vector3(4.76 * s, .48, 2.028), Vector3(.919, .924, .414), m.GOLD, .061)
		m.bar(
			Vector3(3.347 * s, 4.397, 1.862),
			Vector3(4.432 * s, 3.295, 1.86),
			Vector2(.472, .416),
			m.CREAM
		)
	m.box(Vector3(1.43, 4.95, 2.314), Vector3(2.694, 1.496, .158), m.GOLD, .099)
	for s: float in [-1., 1.]:
		m.bar(
			Vector3(1.43, 4.83, 2.412),
			Vector3(1.43 + s * 1.204, 5.548, 2.415),
			Vector2(.122, .061),
			m.MILK
		)
	for i: int in 4:
		_parcel(m, Vector3(2.462 + 1.29 * (i % 3), .566 + 1.141 * floori(i / 3.), 3.327), 1.122)


static func _parcel(m: CloudMetal03, at: Vector3, w: float) -> void:
	m.box(at, Vector3.ONE * w, m.IRON, .061)
	m.box(at, Vector3.ONE * w + Vector3(.045, .012, -.124), m.EDGE, .054)
	for x: float in [-.42, .42]:
		m.box(at + Vector3(x * w, 0, 0), Vector3(.063, w + .04, w + .044), m.GOLD)
		m.box(at + Vector3(0, x * w, 0), Vector3(w + .035, .064, w + .034), m.LEMON)
	m.box(at + Vector3.BACK * w * .502, Vector3(w * .45, w * .29, .031), m.CREAM)
	for s: float in [-1., 1.]:
		m.bar(
			at + Vector3(0, -.041, w * .534),
			at + Vector3(s * w * .221, .11, w * .534),
			Vector2(.038, .019),
			m.GOLD
		)


static func crane() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.box(Vector3(0, .41, 0), Vector3(1.536, .824, 1.244), m.NIGHT, .154)
	for s: float in [-1., 1.]:
		var a := Vector3(.741 * s, 0, 0)
		var b := Vector3(.195 * s, 5.964, 0)
		m.bar(a, b, Vector2(.391, .546), m.GOLD, .061)
		m.bar(a.lerp(b, .119), a.lerp(b, .348), Vector2(.456, .592), m.SLATE)
		m.drum(b, .206, .694, m.NIGHT, m.FACE)
		m.drum(b, .139, .724, m.IRON, m.FACE)
	m.box(Vector3(1.123, 6.035, 0), Vector3(5.415, .396, .693), m.GOLD, .065)
	m.box(Vector3(1.376, 5.789, 0), Vector3(4.864, .122, .498), m.INK)
	m.box(Vector3(-1.264, 5.631, 0), Vector3(.814, .943, .862), m.SLATE)
	for j: int in 5:
		var p := Vector3(.512 + j * .665, 5.986, 0)
		m.box(p, Vector3(.065, .428, .72), m.BRASS)
		m.bolt(p + Vector3.BACK * .372, .047)
	m.bar(Vector3(-1.58, 6.169, 0), Vector3(.114, 6.904, 0), Vector2(.041, .062), m.TAR)
	m.bar(Vector3(.114, 6.904, 0), Vector3(3.639, 6.119, 0), Vector2(.041, .062), m.TAR)
	return m.finish()


static func lift() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.box(Vector3.ZERO, Vector3(.521, .32, .646), m.INK)
	m.drum(Vector3(0, -.164, 0), .119, .12, m.RUST)
	m.drum(Vector3(0, -.693, 0), .025, 1.07, m.TAR)
	m.tube(Vector3(0, -1.173, 0), Vector3(-.302, -1.43, 0), .022, m.NIGHT)
	m.tube(Vector3(0, -1.173, 0), Vector3(.302, -1.43, 0), .022, m.NIGHT)
	_parcel(m, Vector3(0, -1.779, 0), .712)
	return m.finish()


static func letter() -> ArrayMesh:
	var m := CloudMetal03.new()
	m.box(Vector3.ZERO, Vector3(.414, .234, .021), m.CREAM, .007)
	for s: float in [-1., 1.]:
		m.bar(Vector3(0, -.022, .016), Vector3(.205 * s, .111, .016), Vector2(.015, .008), m.BRASS)
	m.drum(Vector3(0, -.025, .018), .031, .016, m.ORANGE, m.FACE)
	return m.finish()
