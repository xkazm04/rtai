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
var overdrive: bool
var shearing: bool
var column: bool = false
var marks: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]


func aim(center: Vector2, axis: Vector2, target: Vector2, radius: float) -> void:
	origin = center
	forward = axis
	var line: Vector2 = forward if column else right() * side
	if overdrive:
		line = line.rotated(.36 * side)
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


func arm() -> float:
	return 3.42 if overdrive else ARM


func sweep_at(elapsed: int) -> Vector2:
	# Brake at the exit. In overdrive the coiled arm lingers before whipping across.
	var t: float = clampf(float(elapsed) / SWING, 0., 1.)
	t = smoothstep(0., 1., t * t if overdrive else t)
	var turn: float = side * ARC * (1. - 2. * t)
	return origin + (forward * cos(turn) + right() * sin(turn)) * arm()


func clamp_at(index: int, elapsed: int) -> Vector2:
	var early: bool = (index == 1) == (side > 0.)
	var a: int = 4 if overdrive and not early else 0
	var b: int = CLOSE - 4 if overdrive and early else CLOSE
	var width: float = lerpf(OPEN, stop(), smoothstep(a, b, elapsed))
	return origin + forward * PRESS_Z + right() * width * (2 * index - 1)


func stop() -> float:
	return 1.174 if shearing else SHUT


func vent_tip() -> Vector2:
	return origin + forward * JET
