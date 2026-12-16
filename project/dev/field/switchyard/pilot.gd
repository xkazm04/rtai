class_name YardPilot
extends RefCounted
## Steer from the edge and timing signals available to every player.

var hold: int


func command(f: YardRunner, c: YardControl) -> void:
	c.dir = 1.
	c.hook = false
	hold = maxi(0, hold - 1)
	if f.respawn > 0:
		hold = 0
	var deck := f.map.at(f.latest)
	var end := deck.place(f.tick).x + deck.width
	if deck.has_hook():
		c.hook = end - f.p.x < 101.
	if f.floor_id >= 0 and hold == 0:
		var hazard := deck.press() - f.p.x
		if deck.drive == YardPier.Drive.PRESS and hazard > 74. and hazard < 133.:
			hold = 33
		if deck.link == YardPier.Link.HOP and end - f.p.x < 35.:
			hold = 33
	c.jump = hold > 0
