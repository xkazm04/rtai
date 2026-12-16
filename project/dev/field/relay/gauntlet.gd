extends "paint.gd"
## Finger joints wrap around each of the recovery spool's offset handles.


func build() -> ArrayMesh:
	_hand(Vector3(-.041, -.164, -.48), -1.)
	_hand(Vector3(.14, -.219, -.417), 1.)
	return finish()


func _hand(p: Vector3, side: float) -> void:
	var pose := Basis.from_euler(Vector3(-.48, side * -.37, side * .56))
	var joint := p - pose.y * .056
	var end := joint + Vector3(side * .097, -.166, .089)
	var up := end.direction_to(joint)
	var axes := Basis(Quaternion(Vector3.UP, up))
	var cuff := joint - up * .031
	tube(joint + up * .039, end, .057, RUBBER)
	drum(cuff - up * .064, .069, .081, SLATE, axes)
	drum(cuff - up * .071, .071, .061, SHELL, axes)
	drum(cuff, .073, .064, NAVY, axes)
	drum(cuff + up * .02, .074, .013, SHELL, axes)
	drum(cuff - up * .02, .074, .013, SHELL, axes)
	drum(cuff, .075, .025, TEAL, axes)
	hoop(cuff, .072, .009, MINT, axes)
	for k: float in [-1., 1.]:
		var bolt := cuff - up * .072 + axes.x * .069 * k
		hex_head(bolt, .009, axes * AXLE)
	_palm(p, pose)
	for i: int in 4:
		var offset := side * (.036 - i * .024)
		_finger(p + pose.x * offset, pose, i)
	_thumb(p, pose, side)


func _palm(p: Vector3, pose: Basis) -> void:
	box(p, Vector3(.1, .094, .069), RUBBER, .017, pose)
	box(p + pose.z * .032, Vector3(.087, .071, .019), SHELL, .009, pose)
	for x: float in [-1., 1.]:
		for y: float in [-1., 1.]:
			var bolt := p + pose * Vector3(.034 * x, .026 * y, .041)
			hex_head(bolt, .0043, pose * FACE)
	for i: int in 3:
		box(
			p + pose * Vector3(0, -.04 - .008 * i, .016), Vector3(.087, .006, .02), NAVY, .002, pose
		)


func _finger(p: Vector3, pose: Basis, index: int) -> void:
	var p0 := p + pose * Vector3(0, .034, .014)
	var p1 := p + pose * Vector3(0, .071, .008)
	var p2 := p + pose * Vector3(0, .082, -.029)
	var p3 := p + pose * Vector3(0, .058, -.053)
	for pt: Vector3 in [p0, p1, p2]:
		drum(pt, .014, .024, NAVY, pose * AXLE)
	tube(p0, p1, .013, SLATE)
	tube(p1, p2, .013, RUBBER)
	tube(p2, p3, .012, RUBBER)
	if index == 2:
		box(p1 + pose.z * .01, Vector3(.015, .031, .009), SHELL, .004, pose)
		hex_head(p1 + pose.z * .014, .003, pose * FACE)


func _thumb(p: Vector3, pose: Basis, side: float) -> void:
	var axis := pose.x * -side
	var base := p + axis * .041 - pose.y * .016
	var mid := p + axis * .062 + pose.y * .007 - pose.z * .031
	var end := p + axis * .042 + pose.y * .039 - pose.z * .053
	tube(base, mid, .021, RUBBER)
	tube(mid, end, .019, NAVY)
	drum(mid, .021, .036, SLATE, pose * AXLE)
	var frame := Basis(Quaternion(Vector3.UP, base.direction_to(mid)))
	box((base + mid) * .5 + axis * .014, Vector3(.021, .046, .023), SHELL, .005, frame)
	hex_head(mid + axis * .018, .006, pose * AXLE)
