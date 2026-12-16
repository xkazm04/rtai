class_name EditionReveal
extends RefCounted
## The low angle follows the live line of action. Give the camera back before the drop commits.

var _brace: float = 1.
var _stamp: int = -1


func frame(style: DuelStyle3D, d: DuelState3D) -> void:
	if d.tick <= 48 or d.tick >= 109:
		return
	var hold: float = smoothstep(48., 76., d.tick) * (1. - smoothstep(80., 109., d.tick))
	hold *= smoothstep(6.6, 10.4, d.distance()) * (1. - smoothstep(11., 16., d.distance()))
	var cam: DuelCamera3D = style.lens
	var side := Vector2(cam.back.y, -cam.back.x)
	var eye: Vector2 = d.player + cam.back * 11.46 + side * 5.85
	hold *= 1. - smoothstep(19.2, 21.3, eye.length())
	if hold <= 0.:
		return
	var aim: Vector2 = d.player.lerp(d.boss, .5) + side * .32
	_focus(cam, DuelKit3D.at(eye, 1.51), DuelKit3D.at(aim, 2.01 + .36 * d.height()), hold)
	_stretch(style.rig, hold)
	if d.tick == _stamp:
		return
	_stamp = d.tick
	_brace = move_toward(
		_brace, 0. if d.velocity.length() > .1 or d.air or d.parry or d.dodge or d.jab else 1., .11
	)
	_ready_pose(style.hero, _brace * hold)


func _focus(camera: Camera3D, eye: Vector3, aim: Vector3, hold: float) -> void:
	var size: Vector2 = camera.get_viewport().get_visible_rect().size
	var wide: float = maxf(1., size.y / size.x * 1.6)
	var distance: float = camera.position.distance_to(aim)
	var current: Vector3 = camera.position - camera.basis.z * distance
	var cover: float = tan(deg_to_rad(camera.fov * .5)) * distance
	var final: float = tan(deg_to_rad(9.96)) * eye.distance_to(aim) * wide
	camera.position = camera.position.lerp(eye, hold)
	var focus: Vector3 = current.lerp(aim, hold)
	camera.look_at(focus)
	camera.fov = rad_to_deg(
		2. * atan(lerpf(cover, final, hold) / camera.position.distance_to(focus))
	)


func _stretch(hub: DuelRig3D, hold: float) -> void:
	if hub.rotors.size() != 2 or hub.rotor_links.size() != 2:
		return
	for i: int in 2:
		var wheel: MeshInstance3D = hub.rotors[i]
		var side: float = i * 2. - 1.
		var goal := Vector3(side * 2.54, 2.47 + .047 * side, 1.26)
		wheel.position = wheel.position.lerp(goal, hold)
		wheel.basis = Basis(Vector3.RIGHT, .339 * hold) * wheel.basis
		var stem: MeshInstance3D = hub.rotor_links[i]
		DuelKit3D.link(stem, stem.position, wheel.position - wheel.basis.y * .21)
		if hub.vents.size() < 2 or hub.drones.size() < 2:
			continue
		var drone: MeshInstance3D = hub.drones[i]
		var shift := Vector3(-.037 - .445 * side, .68 - .007 * side, -2.13 - .61 * side)
		drone.position += shift * hold
		if i == 0 and hub.projectile and hub.projectile.visible:
			hub.projectile.position += shift * hold
		hub.vents[i].position.x -= side * .21 * hold
		hub.vents[i].rotation.y -= side * .44 * hold


func _ready_pose(body: DuelWorker3D, hold: float) -> void:
	if hold <= 0.:
		return
	var coat: MeshInstance3D = body.coat
	coat.position += Vector3(-.071, -.092, .114) * hold
	coat.rotation += Vector3(.29, -.46, .14) * hold
	body.helmet.position = coat.transform * Vector3(0, .542, .031)
	body.helmet.rotation += Vector3(-.074, -.13, .047) * hold
	for i: int in 2:
		var s: float = i * 2. - 1.
		var upper: MeshInstance3D = body.sleeve[i]
		upper.position = coat.transform * Vector3(.344 * s, .105, 0)
		var angle := Vector3(.38 + .47 * s, -.27 * s, .96 * s)
		upper.rotation = upper.rotation.lerp(angle, hold)
		body.glove[i].rotation = body.glove[i].rotation.lerp(Vector3(-.62, 0., -.24 * s), hold)
		body.thigh[i].position.x += s * .125 * hold
