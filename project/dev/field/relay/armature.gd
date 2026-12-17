class_name RelayArmature02
extends Node3D
## A wrist, three pressure fingers and one opposing thumb. Solve the forearm
## after staging the wrist. The tool's sockets have final authority on contact.

const HAND := Vector3(.116, .0, -.062)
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
		root.position = Vector3(RelayGauntlet02.SHOULDER, RelayGauntlet02.WIDTH * (index - 1), .004)
		if index == 3:
			root.position = Vector3(.042, -.055, -.016)
		if index == 0 or index == 3:
			@warning_ignore("return_value_discarded")
			_mount(root, RelayGauntlet02.new().splint(), surface)
		tip.position.x = RelayGauntlet02.SPAN
		_roots.append(root)
		_tips.append(tip)


func pose(slot: Transform3D, motion: RelayGesture02, parcel: Vector3) -> void:
	var dock := motion.dock if _side < 0 else Vector2.ZERO
	var open := motion.open if _side < 0 else .0
	var grip := slot.basis * Basis(Vector3.RIGHT, motion.flex * .16)
	var wrist := slot.origin - grip * HAND
	var anchor := Vector3(.325 * _side, -.206, -.159)
	if motion.pull > 0. and _side < 0:
		grip = _offer(grip, motion)
		var target := Vector3(-.131, -.153, -.637)
		target.y -= sin(motion.pull * PI) * .068 + .027 * motion.seat
		target.y += (.03 - .032 * motion.arc) * open
		target.x -= .012 * motion.arc
		wrist = slot.origin.lerp(target, motion.pull) - grip * HAND
	elif open > .0:
		var arc := sin(open * PI)
		grip = grip * Basis.from_euler(Vector3(.32, .03, -.34) * open)
		wrist = wrist.lerp(Vector3(-.221, -.203, -.589), open)
		wrist += Vector3(-.022, .027, .035) * arc
	if dock.x > .0:
		grip = grip.slerp(_receive(), dock.x)
		wrist = wrist.lerp(parcel - grip * HAND, dock.x)
	wrist = anchor + (wrist - anchor).limit_length(UPPER + FOREARM - .002)
	_palm.transform = Transform3D(grip, wrist)
	seat = Transform3D(grip, wrist + grip * HAND)
	_wrap(lerpf(open, dock.y, dock.x), motion)
	var pole := Vector3(.872 * _side, -.946 if _side < 0 else -1.08, -.103)
	var joint := elbow(anchor, wrist, pole)
	_align(_forearm, wrist, joint)
	if _side < .0:
		_forearm.rotate_object_local(Vector3.UP, -motion.pull * 1.506 - dock.x * 1.444)
	_align(_upper, joint, anchor)


## Supinate the palm and hold it below the approaching relay.
func _receive() -> Basis:
	var axis := Vector3(.689, .041, -.797).normalized()
	var lateral := Vector3(.733, -.086, .681).slide(axis).normalized()
	return Basis(axis, lateral, axis.cross(lateral))


func _offer(grip: Basis, motion: RelayGesture02) -> Basis:
	# Turn the palm up before the spool leaves the hand. Rotation about
	# wrist-to-finger, followed by a little follow-through at the tips.
	var u := clampf((motion.winding - .1) / .77, .0, 1.)
	var lift := .023 + .337 * sin(PI * u) - .286 * motion.seat
	var x := Vector3(.626, lift, -.784).normalized()
	var y := Vector3(.733, -.05, .681).slide(x).normalized()
	var palm := Basis(x, y, x.cross(y))
	return grip.slerp(palm, motion.pull)


func _wrap(spread: float, motion: RelayGesture02) -> void:
	for index: int in 3:
		var lead := clampf(spread * (1.28 - index * .16), 0., 1.)
		var brace := motion.squeeze * (.357 if _side < 0 else 1.)
		var reach := .0
		if index == 0 and _side > 0:
			reach = .922 * (1. - motion.squeeze) - .29 * motion.sight
		var sway := sin(motion.spool * 2. + index * 1.6) * .023
		var tilt := (index - 1) * (.02 + .27 * lead) - .19 * reach
		var hook := -.041 * (1. - lead) if _side < 0 else 0.
		var curl := .471 + sway + hook - .594 * lead + .094 * brace - .33 * reach
		_roots[index].rotation = Vector3(.089 * lead, curl, tilt)
		_tips[index].rotation.y = 1.341 + hook - 1.143 * lead + .175 * brace - reach
	var thumb := _roots[3]
	var pitch := .094 + .081 * motion.squeeze + (.811 * motion.pull - .217) * spread
	var angle := -.737 - (.159 + .548 * motion.pull) * spread
	thumb.basis = (
		Basis(Vector3.BACK, angle) * Basis(Vector3.UP, pitch) * Basis(Vector3.RIGHT, PI * .5)
	)
	_tips[3].rotation.y = 1.147 - .533 * spread + .073 * motion.squeeze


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
