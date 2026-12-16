class_name CloudWarning03
extends RefCounted
## Incoming hits give an exact per-card risk preview. Each arrow shrinks
## against its target at the same rate as the optional parry ring.


static func targets(d: CloudBattle03, i: int) -> bool:
	if d.hp[i] == 0:
		return false
	if d.actor == d.FOE:
		return d.age < d.contact and (d.kind == d.Action.TIDE or d.victim == i)
	return d.tell() == d.Action.TIDE or d.target() == i


static func risk(d: CloudBattle03, p: CloudInk03, i: int, pos: Vector2) -> void:
	if not targets(d, i):
		return
	var casting: bool = d.actor == d.FOE
	var soon: bool = d.watch.order[1] == d.FOE
	if not casting and not (d.stage == d.Stage.CHOOSE and soon):
		return
	var shield: int = d.cover
	if d.stage == d.Stage.CHOOSE and d.cursor == d.Action.COVER:
		shield = maxi(1, shield)
	var wave: bool = d.tell() == d.Action.TIDE
	var loss: int = CloudImpact03.incoming(wave, d.angry, shield, casting and d.perfect)
	var start: float = 152. * maxi(0, d.hp[i] - loss) / d.MAX_HP[i]
	var width: float = 152. * mini(d.hp[i], loss) / d.MAX_HP[i]
	var pulse: float = .69 + .18 * sin(d.tick * .25)
	var tint: Color = p.ROSE if loss >= d.hp[i] else p.GOLD
	p.slab(Rect2(pos + Vector2(start, 0), Vector2(width + 5., 12.)), Color(tint, pulse))


static func lock(d: CloudBattle03, p: CloudInk03, actors: Array[Vector2]) -> void:
	var remain: float = 1. - smoothstep(0, d.contact - d.flight.window, d.age)
	var rise: float = 79. + remain * 31.
	var span: float = 14. + remain * 11.
	var tint: Color = p.MINT if d.perfect else (p.ROSE if d.angry else p.HOT)
	for i: int in 3:
		if targets(d, i):
			var pos: Vector2 = actors[i] - Vector2(0, rise)
			pos.y = maxf(122., pos.y)
			p.warning(pos, span, tint)
