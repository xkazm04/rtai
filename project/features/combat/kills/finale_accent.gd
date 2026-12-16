class_name FinaleAccent
extends RefCounted
## First timing study. Add the impulse to the existing track and give it back before rest.
## Every pose is absolute in the arena clock, so a held tick stays still.

const SPAN: int = 36


static func pose(cue: FinaleCue, age: int) -> Transform2D:
	if age <= 0 or age >= SPAN or cue.fixed:
		return Transform2D.IDENTITY
	var t: float = float(age)
	var lean: float = 0.0
	var lift: float = 0.0
	var forward: float = 0.0
	var k: float = 1.0 if cue.carried else 0.0
	match cue.family:
		&"impact":
			lean = 0.22 * _pulse(t, 0, 3, 10) + 0.15 * k * _pulse(t, 5, 9, 19)
		&"heavy":
			lean = 0.38 * _pulse(t, 0, 8, 24)
			lift = (6.0 + 8.0 * k) * _pulse(t, 0, 8, 19)
		&"claw":
			lean = -0.25 * _pulse(t, 0, 4, 8) + 0.29 * _pulse(t, 5, 10, 26)
			forward = 10.0 * k * _pulse(t, 4, 14, 33)
		&"blade":
			lean = 0.23 * _pulse(t, 6, 12, 24) + 0.08 * k * _pulse(t, 0, 2, 6)
		&"electric":
			lean = -0.14 * _pulse(t, 0, 3, 9) + 0.16 * _pulse(t, 10, 16, 29)
		&"fire":
			lean = 0.17 * _pulse(t, 0, 9, 21) - 0.14 * _pulse(t, 11, 23, 36)
		&"energy":
			lift = (8.0 + k * 5.0) * _pulse(t, 0, 8, 28)
			lean = 0.1 * sin(t * 0.7) * _pulse(t, 0, 5, 23)
	var carry: Vector2 = cue.velocity.limit_length(4.0) * _pulse(t, 0, 6, 23) * 2.5
	var shift: Vector2 = carry + forward * cue.forward - lift * Vector2.DOWN
	var weight: float = 0.7 if cue.machine else 1.0
	return Transform2D(cue.side * lean * weight, shift * weight)


static func _pulse(t: float, start: float, peak: float, end: float) -> float:
	return smoothstep(start, peak, t) * (1.0 - smoothstep(peak, end, t))
