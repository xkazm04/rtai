class_name FinaleMount
extends RefCounted
## Bolted sentry at both street pitches. Keep the apron, plate and clock from the
## original drawing. Start on exactly the visible cell before the power goes out.


static func cool(card: Sprite2D, cold: Texture2D) -> void:
	if cold != null and card.texture != cold:
		card.frame = 0
		card.vframes = 1
		card.texture = cold


# The drawing has eight bearings but the plate stays fixed. Once a layer of the
# shell has gone, don't put it back on the next beat, even on a heavy rebound.
static func sample(m: FinaleMotion, cue: FinaleCue) -> void:
	var yaw: float = 0.0
	match cue.family:
		&"impact":
			var repeated: bool = (
				cue.weapon in [&"machine_pistol", &"assault_rifle", &"assault-rifle", &"gatling"]
			)
			yaw = m._arc(1, 4, 9)
			if repeated:
				yaw -= m._arc(9, 13, 18)
			m._fall(9 if repeated else 4, 22 if repeated else 14)
		&"heavy":
			yaw = 2.0 * m._ramp(1, 8) - m._ramp(8, 15)
			m._fall(2, 13)
		&"claw":
			yaw = 3.0 * m._ramp(1, 17)
			m._fall(7, 22)
		&"blade":
			yaw = -m._ramp(13, 18)
			m._fall(13, 23)
		&"electric":
			yaw = -m._ramp(1, 4) + m._ramp(21, 28)
			m._fall(17, 29)
		&"fire":
			yaw = m._arc(2, 12, 21) - m._ramp(19, 38)
			m._fall(20, 46)
		&"energy":
			yaw = -2.0 * m._ramp(12, 29)
			m._fall(25, 36)
	m.heading += roundf(yaw) * cue.side * PI / 4.0
