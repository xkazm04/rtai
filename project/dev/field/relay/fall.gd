class_name RelayFall02
extends RefCounted
## Deterministic carriage-space flight of loose parts. The deck moves
## relative to the viewer. Parts that clear its rim fall to the water.

const MAX_AGE := 102
const DT := 1. / 60.
const GRAVITY := 19.8
const RIM := 3.63
const BELT := 2.26

var pose: Transform3D
var velocity: Vector3
var spin: Vector3
var scale: float
var age: int
var contacts: int
var bounced: bool
var sparks: int
var radius: float
var alive: bool
var previous: Vector3


func toss(at: Transform3D, impulse: Vector3, turn: Vector3, extent: float) -> void:
	pose = at
	velocity = impulse
	spin = turn
	radius = extent
	age = 0
	contacts = 0
	sparks = 0
	bounced = false
	alive = true
	previous = pose.origin
	scale = 1.


func step(advance: float) -> void:
	if not alive:
		return
	age += 1
	sparks = maxi(0, sparks - 1)
	previous = pose.origin
	velocity.y -= GRAVITY * DT
	pose.origin += velocity * DT + Vector3.BACK * advance
	pose.basis = Basis.from_euler(spin * DT) * pose.basis
	var across := absf(pose.origin.x)
	var surface := radius + (.89 if across > BELT else .0)
	bounced = false
	if across < RIM and velocity.y < 0. and pose.origin.y < surface and previous.y >= surface:
		pose.origin.y = surface
		velocity *= Vector3(.73, -.452, .73)
		spin *= .68
		if velocity.y > .16:
			contacts += 1
		bounced = velocity.y > 1.05
		if bounced:
			sparks = 7
		else:
			velocity.y = 0.
			spin *= .64
	var near := smoothstep(.96 + radius, 2.24 + radius, -pose.origin.z)
	scale = near * (1. - smoothstep(66., float(MAX_AGE), float(age)))
	alive = scale > .002 and pose.origin.y > -6.4 and age < MAX_AGE
