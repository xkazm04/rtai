class_name MailPilot
extends RefCounted
## An input-only racer. Prefer the narrow route when the exit still leaves
## enough time to change lanes. Feather speed before steep approaches.

const GOLD_RUN: Array[int] = [2, 9, 13, 16, 19, 22]


func steer(f: MailFlight, c: MailControls) -> void:
	c.roll = false
	var i := f.index
	var gold := i in GOLD_RUN
	var target := MailChart.target(i, gold)
	var offset := MailChart.xy(target - f.p)
	var distance := f.p.z - target.z
	var eta := distance / f.speed
	var t := f.tick / 60.
	var wake := Vector2(sin(t * 1.77), cos(t * 1.69)) * .168 * smoothstep(.22, 1.3, eta)
	var ahead := MailChart.target(i + 1, i + 1 in GOLD_RUN)
	var next := (MailChart.xy(ahead - target) * .158).limit_length(6.)
	var request := offset / maxf(.188, eta * .746) + next * (1. - smoothstep(.0, .53, eta))
	c.steer = (request / f.RATE + wake).limit_length()
	c.brake = eta < 1.38 and offset.length() > eta * 15. + .64
	c.boost = (distance > 37. and (i % 3 == 1 or i > 19)) and f.energy > .16
