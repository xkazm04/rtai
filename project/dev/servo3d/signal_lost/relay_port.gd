class_name RelayPort
extends RefCounted

var _batch: RelayBatch = RelayBatch.new()


func build(parent: Node3D, mat: ShaderMaterial) -> void:
	_rail()
	for i: int in 20:
		var angle: float = i * TAU / 20.
		if i % 4 == 0:
			continue
		# Tall stacks must stay behind the far shoulder camera even at full retreat.
		var radius: float = 20. if i % 5 == 2 else 17.5 + sin(i * .71)
		var point: Vector3 = Vector3.FORWARD.rotated(Vector3.UP, angle) * radius
		_cargo(point, Basis(Vector3.UP, angle))
		if i % 5 == 2:
			_cargo(point + Vector3.UP * 1.24, Basis(Vector3.UP, angle + .13))
		if i % 3 == 0:
			_cargo(point + Vector3.RIGHT.rotated(Vector3.UP, angle) * 2.1, Basis(Vector3.UP, angle))
	for i: int in 3:
		_pier(i * TAU / 3.)
	_batch.attach(parent, mat, true)
	_batch = RelayBatch.new()
	_city()
	_batch.attach(parent, mat)


func _cargo(at: Vector3, b: Basis) -> void:
	var p: Vector3 = at + Vector3.UP * .61
	_batch.box(p, Vector3(1.81, 1.22, 1.36), RelayBatch.STEEL, b)
	_batch.box(p - Vector3.UP * .28, Vector3(1.83, .26, 1.38), RelayBatch.LIVERY, b)
	for side: int in [-1, 1]:
		var decal: Vector3 = p + b.z * .697 + b.x * .126 * side + Vector3.UP * .163
		_batch.box(decal, Vector3(.229, .178, .034), Color("b19d77"), b)
		_batch.box(decal + b.z * .021, Vector3(.116, .059, .012), RelayBatch.DARK, b)
		var bar: Vector3 = Vector3.UP * side * .552
		_batch.box(p + bar, Vector3(1.92, .109, 1.47), RelayBatch.IRON, b)
		_batch.box(p + b.x * side * .77, Vector3(.1, 1.24, 1.48), RelayBatch.DARK, b)
		_batch.box(p + b.x * side * .38, Vector3(.046, 1.24, 1.48), RelayBatch.IRON, b)


func _rail() -> void:
	for i: int in 72:
		var b: Basis = Basis(Vector3.UP, i * TAU / 72.)
		var p: Vector3 = b.z * -21.4
		var next: Vector3 = p.rotated(Vector3.UP, TAU / 72.)
		_batch.box(p + Vector3.UP * .55, Vector3(.14, 1.1, .14), RelayBatch.IRON, b)
		for height: float in [.54, 1.02]:
			var rail: Vector3 = Vector3.UP * height
			_batch.bar(p + rail, next + rail, .078, RelayBatch.DARK)
		if i % 4 == 0:
			_batch.box(p + Vector3.UP * .88, Vector3(.36, 1.76, .36), RelayBatch.IRON, b)
			_batch.box(p + Vector3.UP * 1.95, Vector3(.11, .5, .11), RelayBatch.DARK, b)
			_batch.box(p + Vector3.UP * 2.21, Vector3(.13, .15, .13), RelayBatch.LIGHT, b)
		if i % 3 == 0:
			_batch.box(p + Vector3.UP * .81, Vector3(1.5, .28, .2), RelayBatch.DARK, b)
			for j: int in 3:
				_batch.box(
					p + Vector3.UP * .81 + b.z * .1 + b.x * (j - 1) * .39,
					Vector3(.295, .132, .055),
					RelayBatch.LIGHT,
					b
				)


func _pier(angle: float) -> void:
	var b: Basis = Basis(Vector3.UP, angle)
	var p: Vector3 = b * Vector3(-21.75, 4.77, -19.)
	_batch.box(p, Vector3(4., .53, 19.5), RelayBatch.IRON, b)
	for i: int in 5:
		var end: Vector3 = p + b.x * 1.79 + b.z * (i - 2) * 4.65
		_batch.box(end - Vector3.UP * 10., Vector3(.57, 20., .56), RelayBatch.IRON, b)
		_batch.box(end - Vector3.UP * 4.32, Vector3(.68, 1.1, .68), RelayBatch.LIVERY, b)
		_batch.box(end + Vector3.UP * .91, Vector3(.39, 1.48, .39), RelayBatch.DARK, b)
		_batch.box(end + Vector3.UP * 1.68, Vector3(.18, .24, .18), RelayBatch.LIGHT, b)
		if i == 4:
			continue
		for side: int in [-1, 1]:
			var start: Vector3 = end + b.z * 2.325 * (side + 1)
			_batch.bar(start - Vector3.UP * 1.6, start + b.z * -side * 1.75, .22, RelayBatch.IRON)
		var center: Vector3 = end + b.z * 2.325 - Vector3.UP * .28
		_batch.box(center, Vector3(.44, .49, 1.6), RelayBatch.DARK, b)
		for j: int in 4:
			_batch.box(
				center + b.x * .228 + b.z * (j - 1.5) * .33,
				Vector3(.08, .27, .25),
				RelayBatch.LIGHT,
				b
			)
		for h: float in [.85, 1.43]:
			_batch.box(
				end + Vector3.UP * h + b.z * 2.325, Vector3(.1, .1, 4.65), RelayBatch.DARK, b
			)


func _city() -> void:
	for i: int in 52:
		var b: Basis = Basis(Vector3.UP, i * TAU / 52.)
		var top: float = 3.4 + sin(i * 1.93) * 1.5 + cos(i * .54) * .98
		var p: Vector3 = -b.z * (53. + 8. * sin(i * 3.23)) + Vector3.UP * top
		_batch.box(p - Vector3.UP * 9., Vector3(11., 18., 11.), RelayBatch.IRON, b)
		_batch.box(p + Vector3.UP * .52, Vector3(8., 1., 7.), RelayBatch.IRON, b)
		for j: int in 5:
			if (i + j) % 3:
				_batch.box(
					p + b.z * 5.51 + b.x * (j - 2) * .79 - Vector3.UP * .92,
					Vector3(.54, .25, .13),
					RelayBatch.LIGHT,
					b
				)
		if i % 3:
			continue
		for j: int in 1 + i % 4:
			var mast: Vector3 = p + b.x * (j * 1.4 - 1.)
			var tall: float = 5. + cos(i + j * 3.) * 2.
			_batch.box(mast + Vector3.UP * tall * .5, Vector3(.31, tall, .31), RelayBatch.DARK, b)
			_batch.box(
				mast + Vector3.UP * tall * .28, Vector3(.64, tall * .56, .64), RelayBatch.IRON, b
			)
			_batch.box(mast + Vector3.UP * tall, Vector3.ONE * .225, RelayBatch.LIGHT, b)
