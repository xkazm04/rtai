class_name DuelPattern3D
extends RefCounted
## Locked world geometry shared by poses, warnings, contact tests and the pilot.
const SWING: int = 30
const CLOSE: int = 16
const FIRE: int = 38
const PITCH: float = 3.42
const INTERVAL: int = 20
const ARM: float = 3.25
const ARC: float = 1.25
const PRESS_Z: float = 2.85
const OPEN: float = 4.2
const SHUT: float = .87
const JET: float = 17.
const THROAT: float = .85

var origin: Vector2
var forward: Vector2 = Vector2.DOWN
var side: float = 1.
var column: bool = false
var marks: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]


func aim(center: Vector2, axis: Vector2, target: Vector2, radius: float) -> void:
	origin = center
	forward = axis
	var line: Vector2 = forward if column else right() * side
	var offset: Vector2 = line * PITCH
	var middle: Vector2 = target
	if maxf((target - offset).length(), (target + offset).length()) > radius:
		# Translate the entire line into the circle. Clipping individual parcels stacks
		# two near-identical impacts on Rivet when retreating against the rim.
		var along: float = target.dot(line)
		var across: Vector2 = (target - line * along).limit_length(
			sqrt(radius * radius - PITCH * PITCH)
		)
		var room: float = maxf(0., sqrt(radius * radius - across.length_squared()) - PITCH)
		middle = across + line * clampf(along, -room, room)
	marks[0] = middle - offset
	marks[1] = middle
	marks[2] = middle + offset


func right() -> Vector2:
	return Vector2(forward.y, -forward.x)


func sweep_at(elapsed: int) -> Vector2:
	var turn: float = side * ARC * (1. - 2. * smoothstep(0., SWING, elapsed))
	return origin + (forward * cos(turn) + right() * sin(turn)) * ARM


func clamp_at(index: int, elapsed: int) -> Vector2:
	var width: float = lerpf(OPEN, SHUT, smoothstep(0., CLOSE, elapsed))
	return origin + forward * PRESS_Z + right() * width * (2 * index - 1)


func vent_tip() -> Vector2:
	return origin + forward * JET
