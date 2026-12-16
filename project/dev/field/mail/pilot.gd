class_name MailPilot
extends RefCounted
## An input-only racer. Prefer the narrow route when the exit still leaves
## enough time to change lanes. Feather speed before steep approaches.

const GOLD_RUN: Array[int] = [2, 9, 13, 16, 19, 22]

var dives: Array[int] = [15]


func marker(index: int) -> Vector3:
	return MailChart.under(index) if index in dives else MailChart.target(index, index in GOLD_RUN)


func steer(f: MailFlight, c: MailControls) -> void:
	c.roll = false
	var i := f.index
	var target := marker(i)
	var offset := MailChart.xy(target - f.p)
	var distance := f.p.z - target.z
	var eta := distance / f.speed
	var t := f.tick / 60.
	var wake := Vector2(sin(t * 1.77), cos(t * 1.69)) * .168 * smoothstep(.22, 1.3, eta)
	var ahead := marker(i + 1)
	var next := (MailChart.xy(ahead - target) * .158).limit_length(6.)
	var request := offset / maxf(.188, eta * .746) + next * (1. - smoothstep(.0, .53, eta))
	c.steer = (request / f.RATE + wake).limit_length()
	c.brake = eta < 1.38 and offset.length() > eta * 15. + .64
	if i in dives:
		c.steer.y = clampf((offset.y / maxf(.21, eta * .429)) / f.RATE.y, -1., 1.)
	if f.parcel.aboard:
		if MailChart.target(i - 1).z - f.p.z < 21.:
			c.steer.y = minf(c.steer.y, .16)
		c.brake = eta > .96 and offset.length() > eta * 13.2
		c.roll = eta < .465
	c.steer = c.steer.limit_length()
	c.boost = not f.parcel.aboard and (distance > 37. and (i % 3 == 1 or i > 19)) and f.energy > .16
