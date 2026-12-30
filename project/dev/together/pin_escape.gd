class_name PinEscape
extends RefCounted
## What a hand could do to get out: one direction held, with roll (a vault where something low is in
## the way) or dash pressed again and again.

const TURNS: int = 16
const PRESSES: Array[StringName] = [&"roll", &"dash", &""]
const EVERY: int = 12

var cut: int
var press: StringName
var dir: Vector2
var actions: PlayerActions


static func make(p_cut: int, index: int) -> PinEscape:
	var p: PinEscape = PinEscape.new()
	p.cut = p_cut
	p.press = PRESSES[index / TURNS]
	p.dir = Vector2.from_angle(TAU * (index % TURNS) / TURNS)
	return p


func said() -> String:
	return "%s %.0f deg" % [press if press != &"" else &"walk", rad_to_deg(dir.angle())]


func sample(tick: int) -> TickInput:
	var bits: int = 0
	if press != &"" and (tick - cut) % EVERY == EVERY - 1:
		bits |= 1 << actions.bit(press)
	var push: Vector2 = dir * TickInput.AXIS_MAX
	return TickInput.new(bits, roundi(push.x), roundi(push.y))
