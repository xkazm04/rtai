class_name MailPilot
extends RefCounted
## A legal left stick and three buttons. Hunt the closest lane first,
## switch to the ace on arrival and save the roll for a real threat.

var _prey: MailInterceptor


func steer(f: MailFlight, c: MailControls) -> void:
	if f.captain and not f.cleared():
		_prey = f.captain
	elif not _prey or _prey.down > 0:
		_pick(f)
	var delta := Vector2.ZERO
	if _prey:
		delta = MailChart.xy(_prey.p - f.p) + MailChart.xy(_prey.velocity) * .19
	if f.salvo > 16 and f.roll.age < f.roll.RELOAD - 12:
		var escape := MailChart.xy(f.p - f.danger)
		delta = (
			escape.normalized() * 18. if escape.length() > 1. else Vector2.LEFT * signf(f.p.x) * 20.
		)
	c.steer = (delta / 5.2).limit_length()
	c.fire = f.tick >= 24 and (delta.length() < 12. or f.target != null)
	c.evade = f.salvo == 15 and not f.cleared()
	c.missile = f.lock >= f.LOCK - 1 and _prey != null and _prey.hp >= 4


func _pick(f: MailFlight) -> void:
	var best := INF
	_prey = null
	for jet: MailInterceptor in f.squad:
		if jet.down:
			continue
		var cost := MailChart.xy(jet.p - f.p).length() + absf(jet.p.z - f.p.z) * .041
		if cost < best:
			_prey = jet
			best = cost
