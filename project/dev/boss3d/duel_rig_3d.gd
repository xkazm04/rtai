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
