class_name MailChart
extends RefCounted
## Units in metres. All aircraft fly along negative Z above the viaducts.

const BOUNDS := Rect2(-32., -9., 64., 32.)
const RUN := 920.
const SPEED := 87.
const RATE := Vector2(32., 25.)
const QUOTA := 16
const ACE_TIME := 3600
const DEADLINE := 100 * 60
const CALL := [0, 3, 1, 4, 2, 1, 0, 4, 3, 2]
const FORMATION := [
	Vector3(-23., 14., -59.),
	Vector3(19., 11., -83.),
	Vector3(3., 4., -51.),
	Vector3(-13., 5., -96.),
	Vector3(22., 2., -67.)
]


static func xy(point: Vector3) -> Vector2:
	return Vector2(point.x, point.y)


static func gap(tick: int) -> int:
	if tick >= ACE_TIME:
		return 78
	return 126 - floori(tick / 1200.) * 14


static func path(t: float, slot: int, ace: bool) -> Vector3:
	var root: Vector3 = FORMATION[slot]
	var phase := slot * 1.53
	var swing := sin(t * .753 + phase)
	var lift := sin(t * 1.42 + phase)
	var p := root
	p.x += (17. if ace else 9.) * swing + 4.3 * sin(t * 1.85 + phase)
	p.y += 6.1 * lift + 3.2 * cos(t * .54 - phase)
	p.z += 13. * sin(t * .85 + phase) + 7. * cos(t * 1.32)
	if ace:
		p.y += 3.
		p.z += 7.
	return p


static func block(z: float, copy: int) -> float:
	# Two copies leapfrog one another only once the rear edge clears the camera.
	var start := ceili((z + 31.) / RUN)
	return (start - posmod(start - copy, 2)) * RUN


static func road(z: float) -> float:
	var a := z * TAU / RUN
	return -8. + 13. * sin(a * 2. + .8) - 5. * sin(a * 4.)
