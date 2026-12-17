class_name MailRoll
extends RefCounted
## Evading spends a short burst of afterburner. Holding a button never
## consumes the next charge.

const SPAN := 39
const RELOAD := 119
var age := RELOAD
var attempts: int
var landed: int
var side: float
var _held: bool


func advance(c: MailControls, x: float) -> void:
	age = mini(age + 1, RELOAD)
	if c.evade and not _held and age == RELOAD:
		age = 0
		attempts += 1
		side = signf(c.steer.x) if absf(c.steer.x) > .05 else (-1. if x > 0 else 1.)
	_held = c.evade


func active() -> bool:
	return age < SPAN


func angle() -> float:
	return -side * TAU * smoothstep(0., SPAN, age)


func strength() -> float:
	return sin(PI * age / SPAN) if active() else .0
