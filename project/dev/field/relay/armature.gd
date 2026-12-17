class_name RelayArmature02
extends Node3D
## A wrist, three pressure fingers and one opposing thumb. Solve the forearm
## after staging the wrist. The tool's sockets have final authority on contact.

const HAND := Vector3(.173, 0, -.021)
const FOREARM := .267
const UPPER := .35

var seat := Transform3D.IDENTITY
var _side: float
var _palm: MeshInstance3D
var _forearm: MeshInstance3D
var _upper: MeshInstance3D
var _roots: Array[MeshInstance3D] = []
var _tips: Array[MeshInstance3D] = []


func build(side: float, surface: Material) -> void:
	_side = side
	var base := RelayGauntlet02.new().segment(RelayGauntlet02.SPAN, true)
	var pad := RelayGauntlet02.new().segment(RelayGauntlet02.HOOK, false)
	_palm = _mount(self, RelayGauntlet02.new().palm(), surface)
	_forearm = _mount(self, RelayGauntlet02.new().forearm(), surface)
	_upper = _mount(self, RelayGauntlet02.new().upper(), surface)
	for index: int in 4:
		var root := _mount(_palm, base, surface)
		var tip := _mount(root, pad, surface)
		root.position = Vector3(RelayGauntlet02.SHOULDER, RelayGauntlet02.WIDTH * (1 - index), .004)
		if index == 3:
			root.position = Vector3(.064, .052, -.012)
		tip.position.x = RelayGauntlet02.SPAN
		_roots.append(root)
		_tips.append(tip)


func pose(slot: Transform3D, motion: RelayGesture02, parcel: Vector3) -> void:
	var dock := motion.dock if _side < 0 else Vector2.ZERO
	var open := motion.open if _side < 0 else .0
	var grip := slot.basis * Basis(Vector3.RIGHT, motion.flex * .26)
	var wrist := slot.origin - grip * HAND
	var anchor := Vector3(.359 * _side, -.331, -.143)
	if motion.pull > 0. and _side < 0:
		var tilt := Vector3(-.386 * open, .15 * open, .556 * open - .47 * motion.pull)
		grip = grip * Basis.from_euler(tilt)
		var target := Vector3(-.187, -.105, -.614)
		target.y -= sin(motion.pull * PI) * .079 + .026 * motion.seat
		wrist = slot.origin.lerp(target, motion.pull) - grip * HAND
	elif open > .0:
		var arc := sin(open * PI)
		grip = grip * Basis.from_euler(Vector3(-.42, .24, .446) * open)
		wrist = wrist.lerp(Vector3(-.312, -.163, -.639), open)
		wrist += Vector3(-.022, .027, .035) * arc
	if dock.x > .0:
		var turn := Vector3(-.24, .148, .42) * dock.x
		grip = grip * Basis.from_euler(turn)
		wrist = wrist.lerp(parcel - grip * HAND, dock.x)
	wrist = anchor + (wrist - anchor).limit_length(UPPER + FOREARM - .002)
	_palm.transform = Transform3D(grip, wrist)
	seat = Transform3D(grip, wrist + grip * HAND)
	_wrap(lerpf(open, dock.y, dock.x), motion)
	var pole := Vector3(.66 * _side, -1., -.51)
	var joint := elbow(anchor, wrist, pole)
	_align(_forearm, wrist, joint)
	_align(_upper, joint, anchor)


func _wrap(spread: float, motion: RelayGesture02) -> void:
	for index: int in 3:
		var lead := clampf(spread * (1.28 - index * .16), 0., 1.)
		var brace := motion.squeeze * (.71 if _side < 0 else 1.)
		var reach := .0
		if index == 0 and _side > 0:
			reach = 1.11 * (1. - motion.squeeze) - .39 * motion.sight
		var sway := sin(motion.spool * 2. + index * 1.6) * .036
		var tilt := (1 - index) * (.019 + .24 * lead) + .21 * reach
		var curl := -.19 + sway - .416 * lead + .22 * brace - .44 * reach
		_roots[index].rotation = Vector3(.089 * lead, curl, tilt)
		_tips[index].rotation.y = 1.6 - 1.22 * lead + .262 * brace - reach
	var thumb := _roots[3]
	var pitch := 1.016 - .176 * motion.squeeze + .41 * spread
	thumb.basis = (
		Basis(Vector3.UP, .19) * Basis(Vector3.BACK, pitch) * Basis(Vector3.RIGHT, -PI * .5)
	)
	_tips[3].rotation.y = .906 - .61 * spread + .47 * motion.squeeze


static func _mount(parent: Node3D, shape: Mesh, surface: Material) -> MeshInstance3D:
	var piece := RelayPaint02.mount(parent, shape, surface)
	piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return piece


static func elbow(anchor: Vector3, wrist: Vector3, pole: Vector3) -> Vector3:
	return RivetArmIK3D.elbow(anchor, wrist, pole, Vector2(UPPER, FOREARM))


static func _align(part: MeshInstance3D, base: Vector3, end: Vector3) -> void:
	var y := end.direction_to(base)
	var x := y.cross(Vector3.BACK).normalized()
	part.transform = Transform3D(Basis(x, y, x.cross(y)), base)
