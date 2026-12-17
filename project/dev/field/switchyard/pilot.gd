class_name YardPilot
extends RefCounted
## Steer from the edge and timing signals available to every player.

var hold: int


func command(f: YardRunner, c: YardControl) -> void:
	c.dir = 1.
	c.hook = false
	c.down = false
	hold = maxi(0, hold - 1)
	if f.respawn > 0:
		hold = 0
	var deck := f.map.at(f.latest)
	var end := deck.place(f.tick).x + deck.width
	if deck.has_hook():
		c.hook = end - f.p.x < 101.
	if f.floor_id >= 0 and hold == 0:
		var hazard := deck.press() - f.p.x
		if (
			deck.drive == YardPier.Drive.PRESS
			and hazard > 74.
			and hazard < 133.
			and not f.rescue.isolated(deck.id, f.tick)
		):
			hold = 33
		if deck.link == YardPier.Link.HOP and end - f.p.x < 35.:
			hold = 33
	c.jump = hold > 0
	_variation(f, c, deck, end - f.p.x)


## Sample the lower route, two precision kicks and a late cable throw.
## All the choices here use ordinary input and visible geometry.
func _variation(f: YardRunner, c: YardControl, deck: YardPier, edge: float) -> void:
	if deck.link == YardPier.Link.FORK and deck.id in [4, 17, 30]:
		c.hook = false
		if edge < 39. and f.floor_id >= 0:
			hold = 32
			c.jump = true
		if f.floor_id < 0 and f.v.y > 322. and f.pogo == 0:
			c.down = true
			c.jump = false
	if f.line.enabled and deck.id in [7, 11, 14, 22, 26, 33] and f.line.angle > .237:
		c.jump = true
	if deck.id in [5, 20] and f.coins.charge >= 3 and f.v.y > 230. and edge < -93.:
		if not f.boosted and f.floor_id < 0:
			c.jump = true
