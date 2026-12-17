extends RefCounted
## Crew members listen to whoever has the floor. Rivet's eye slits ride the
## visor and change shape without swapping the shared helmet mesh.
var _look: float = 0.


func react(agent: ShiftActor01, c: ShiftCase01, talking: bool, voice: int) -> void:
	var worried: bool = c.warned or c.debt or c.page == ShiftCase01.Page.REFUSAL
	var relax: bool = c.freed() or c.page == ShiftCase01.Page.CLEARED
	if agent.role == 0:
		var mood := -1. if relax else (1. if worried or c.aired >= 0 else .0)
		_look = move_toward(_look, mood, .07)
		var blink := 1. - .94 * sin(PI * smoothstep(0., 8., posmod(c.tick - 64, 271)))
		agent.head.set_instance_shader_parameter(&"eyes", Vector2(_look, blink))
	if not talking or c.mode == ShiftCase01.Mode.WORK or c.aired >= 0:
		return
	var glance := sin(PI * smoothstep(11., 93., c.age))
	if c.site == ShiftQuay01.Site.DESK:
		if agent.role == 0:
			agent.head.rotation.x += .193 * glance - .072
			agent.head.rotation.z += .161 * glance
			if voice != 3:
				agent.head.rotation.y += .91 * glance
		elif voice == 3:
			agent.head.rotation.y += .469 * glance
			agent.head.rotation.x -= .147 * glance
	elif voice != agent.role:
		agent.head.rotation.y += clampf(agent.rotation.y, -.71, .71) * .647 * glance
		agent.head.rotation.x += (.137 if agent.role == 1 else -.117) * glance
	elif agent.role == 1:
		agent.head.rotation.x += .233 * glance
		agent.chart.rotation.x += .168 * glance
	elif agent.role == 0:
		agent.arms[0].rotation.x -= .413 * glance
		agent.hands[0].rotation.y -= .493 * glance
