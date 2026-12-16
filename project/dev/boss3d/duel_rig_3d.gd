class_name DuelRig3D
extends Node3D
## A boss supplies art and sockets. Only the simulation determines contacts.
## Required: body, local eye offset and a pair of sole markers. Other arrays may be empty.
var body: MeshInstance3D
var feet: Array[MeshInstance3D] = []
var impacts: Array[MeshInstance3D] = []
var vents: Array[MeshInstance3D] = []
var rotor_links: Array[MeshInstance3D] = []
var rotors: Array[MeshInstance3D] = []
var drones: Array[MeshInstance3D] = []
var projectile: MeshInstance3D
var eye_offset: Vector3
var portrait_eye: Vector3 = Vector3(-.68, .68, 3.99)


func setup(_kit: DuelKit3D) -> void:
	pass


func animate(_d: DuelState3D) -> void:
	pass


## A struck casing moves on contact, including the first held frame. Deflect
## in world space, roll across the hit, then let the springs overshoot rest.
func react(d: DuelState3D) -> void:
	if not d.recoil:
		return
	var dir: Vector2 = d.impulse.rotated(rotation.y)
	var travel: float = 1. - .1 * d.recoil
	var weight: float = (1. - travel) * cos(PI * travel) * d.weight
	var hook: float = -1. if d.striking == 2 else 1.
	var compress: float = .24 if d.striking == 3 else -.095
	body.position -= Vector3(dir.x * .5, compress, dir.y * .48) * weight
	body.rotation += Vector3(-dir.y * .32, hook * .29, dir.x * .27 - hook * .13) * weight


## Fade the low tools only when they cross the camera's ray to Rivet. The
## obstructing surface stays visible while the suit remains legible behind it.
func clear_sight(camera: Vector3, chest: Vector3) -> void:
	var ray: Vector3 = camera.direction_to(chest)
	for tool: MeshInstance3D in impacts:
		var offset: Vector3 = tool.global_position - chest
		var depth: float = -offset.dot(ray)
		var gap: float = (offset + ray * depth).length()
		var cover: float = smoothstep(-.24, .56, depth) * (1. - smoothstep(.96, 1.65, gap))
		tool.transparency = move_toward(tool.transparency, .94 * cover, .28)


## A short arc grounds a charged glove on the nearest knee or cuirass.
func conductor(hand: Vector3) -> Vector3:
	var plate: Vector3 = body.to_global(Vector3(0., -.61, .26))
	plate += plate.direction_to(hand) * .91
	for foot: MeshInstance3D in feet:
		var knee: Vector3 = foot.global_position + Vector3.UP * 1.12
		if knee.distance_squared_to(hand) < plate.distance_squared_to(hand):
			plate = knee
	return plate


func draw_overhead(_canvas: Node2D, _center: Vector2, _px: float, _angle: float) -> void:
	pass


func eye() -> Vector3:
	return body.to_global(eye_offset)


func draw_token(canvas: Node2D, point: Vector2, angle: float, size: float) -> void:
	canvas.draw_circle(point, size * .51, Color("231f30"))
	canvas.draw_circle(point, size * .43, Color("f9551c"))
	canvas.draw_circle(point, size * .31, Color("ffdb58"))
	var ray: Vector2 = Vector2.RIGHT.rotated(angle) * size * .28
	canvas.draw_line(point - ray, point + ray, Color("fff7db"), size * .13, true)
