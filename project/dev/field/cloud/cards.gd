extends RefCounted
## Keep the leading portrait tied to the acting model through recovery.
## Forecast ticks update at contact, before the next selection is available.


func order(d: CloudBattle03, p: CloudInk03) -> void:
	var lead: Color = p.GOLD if d.actor == d.FOE else p.CYAN
	p.film.glaze(Rect2(10, 32, 716, 15), p.INK, p.BLUE)
	p.slab(Rect2(18, 38, 714, 3), p.PAPER)
	p.diamond(Vector2(734, 39), 10, p.INK)
	p.diamond(Vector2(734, 39), 8, lead)
	p.diamond(Vector2(734, 39), 5, p.PAPER)
	p.film.glaze(Rect2(-24, 17, 134, 46), p.INK, p.BLUE)
	for i: int in 2:
		p.arrow(
			Vector2(22 + i * 13 + sin(d.tick * .113) * 2.2, 39), 12, lead if i == 0 else p.PAPER
		)
	var x: float = 59.
	var recovery: bool = d.stage == d.Stage.CAST and d.age >= d.contact
	for i: int in d.watch.order.size():
		var id: int = d.watch.order[i - int(recovery)] if i > 0 else d.actor
		var foe: bool = id == d.FOE
		var h: float = 58. if i == 0 else (49. if i < 4 else 34.)
		var w: float = h * 1.798
		var at := Vector2(x, 40. - h * .5)
		var edge: Color = p.HOT if foe else p.PAPER
		var card := Rect2(at, Vector2(w, h))
		if i == 0:
			edge = lead
		var bg: Color = Color("4b2440") if foe else p.BLUE
		p.plate(card, bg if i < 4 else p.INK, edge)
		p.avatar(id, at + Vector2(h * .342, 0.), h * .989)
		if i == 0:
			p.film.shine(card, edge)
			p.slab(Rect2(at + Vector2(4, h - 4), Vector2(w - h * .51, 4)), lead)
		x += w - h * .33


func party(d: CloudBattle03, p: CloudInk03, i: int, size: Vector2, lift: float) -> void:
	var active: bool = d.actor == i
	var x: float = size.x - 638. + i * 198.
	var y: float = size.y - 110. - 7. * lift
	var edge: Color = p.CYAN if active else Color("cedeef")
	var alive: bool = d.hp[i] > 0
	if not alive:
		edge = p.ROSE
	var card := Rect2(x, y, 234, 96)
	p.plate(card, p.TEAL if active else p.NAVY, edge)
	if active:
		p.film.shine(card, edge)
	p.slab(Rect2(x + 6, y + 52, 28, 39), p.HOT)
	p.slab(Rect2(x + 17, y + 52, 23, 39), p.INK)
	p.slab(Rect2(x + 21, y + 52, 22, 39), p.GOLD)
	p.avatar(i, Vector2(x + 17, y - 39), 96, p.PAPER if alive else Color("697392"))
	p.text(tr(p.NAMES[i]), Vector2(x + 101, y + 23), 105, 17)
	p.text(str(d.hp[i]), Vector2(x + 111, y + 49), 69, 24, p.MINT if alive else p.ROSE)
	for j: int in 3:
		var pip := Vector2(x + 135 + 18 * j, y - 2)
		p.diamond(pip, 8.52, p.INK)
		var cut: bool = d.salvage.taken[i] >= 0
		if d.salvage.ruined():
			p.diamond(pip, 4.7, p.ROSE if cut else p.INK)
		else:
			p.diamond(pip, 5.63, p.CYAN if j < d.tuned[i] else Color("8b98b7"))
			if j < d.tuned[i]:
				p.diamond(pip, 2.4, p.PAPER)
	var hp: float = float(d.hp[i]) / d.MAX_HP[i]
	var at := Vector2(x + 36, y + 56)
	p.meter(at, 157, 12, hp, p.MINT if hp > .31 else p.ROSE)
	CloudWarning03.risk(d, p, i, at)
	p.meter(Vector2(x + 29, y + 75), 130, 10, d.energy[i] * .01, p.HOT)
	p.slab(Rect2(x + 105, y + 73, 2, 14), p.PAPER, .27)
	p.text(str(d.energy[i]), Vector2(x + 158, y + 85), 31, 14, p.GOLD)
