class_name YardFooting
extends RefCounted
## Sweep the sole through a one-way surface in its moving reference frame.
## A narrow lip forgives a near miss but does not stop upward movement.


static func land(f: YardRunner, old: Vector2) -> void:
	var platform := f.floor_id
	f.floor_id = -1
	var low := maxi(0, f.latest - 1)
	var high := mini(f.latest + 3, f.map.piers.size())
	for i: int in range(low, high):
		var pier := f.map.at(i)
		if _spring(f, pier):
			return
		var riding := platform == i
		if not _touching(pier, f.tick, old, f.p, riding):
			continue
		if not riding:
			f.land = 10
			f.motor.land(f.v.y, false)
		f.floor_id = i
		f.latest = i
		if not pier.moving():
			f.checkpoint = i
		f.p.y = pier.surface(f.tick, f.p.x)
		f.v.y = 0.
		f.boosted = false
		f.cut = false
		f.grace = f.COYOTE
		f.line.block = -1
		return


## During the input buffer, favour a free landing jump over a paid air kick.
## Project the same swept contact and steering the next few ticks will use.
static func approaching(f: YardRunner, direction: float) -> bool:
	if f.v.y < 0. or f.buffer <= 1:
		return false
	var p := f.p
	var v := f.v
	for k: int in f.buffer - 1:
		var old := p
		v = f.next_speed(v, direction, k)
		p += v * f.STEP
		for i: int in range(maxi(0, f.latest - 1), mini(f.latest + 3, f.map.piers.size())):
			var pier := f.map.at(i)
			if i >= f.latest and f.pogo <= k and _pad(pier, p) != Vector2.ZERO:
				return true
			if _touching(pier, f.tick + k, old, p, false):
				return true
	return false


static func _touching(pier: YardPier, tick: int, old: Vector2, p: Vector2, riding: bool) -> bool:
	var point := pier.place(tick)
	var boots := YardRunner.BOOTS
	if p.x < point.x - boots or p.x > point.x + pier.width + boots:
		return false
	if riding:
		return true
	var top := pier.surface(tick, p.x)
	var above := old.y - pier.place(tick - 1).y
	var below := p.y - point.y
	return above <= 16. and p.y >= top and below >= above


static func _pad(pier: YardPier, p: Vector2) -> Vector2:
	var pad := Vector2.ZERO
	if pier.id == 1 and p.x < pier.origin.x + 168.:
		pad = pier.origin + Vector2(94., -60.)
	elif pier.link == YardPier.Link.SPRING:
		pad = pier.pad()
	elif pier.link == YardPier.Link.FORK:
		pad = pier.lower()
	else:
		return Vector2.ZERO
	var edge := 96. if pier.link == YardPier.Link.FORK else 39.
	if absf(p.x - pad.x) > edge or p.y < pad.y - 2. or p.y > pad.y + 74.:
		return Vector2.ZERO
	return pad


static func _spring(f: YardRunner, pier: YardPier) -> bool:
	if f.v.y < 0. or f.pogo or pier.id < f.latest:
		return false
	var pad := _pad(pier, f.p)
	if pad == Vector2.ZERO:
		return false
	var lower := pier.link == YardPier.Link.FORK
	f.p.y = pad.y
	var slam := f.motor.diving
	f.motor.land(f.v.y, true)
	f.v.y = -1100. if lower else -1044.
	f.v.x = maxf(f.v.x, 396.)
	if slam:
		f.v.x = maxf(f.v.x, 487.)
		f.v.y -= 74.
	f.pogo = 30
	f.last_pad = pad
	f.boosted = false
	f.grace = 0
	f.buffer = 0
	f.cut = false
	f.springs += 1
	if lower:
		f.last_pad.x += clampf(f.p.x - pad.x, -64., 64.)
		f.coins.freight(f, pier.id)
		f.recoveries += 1
	return true


static func hit(f: YardRunner) -> void:
	if f.immunity > 0:
		return
	var deck := f.map.at(f.latest)
	if deck.drive != YardPier.Drive.PRESS:
		return
	var rise := deck.pier_arm(f.tick)
	if rise < .28 or absf(f.p.x - deck.press()) > 54.:
		return
	var height := deck.origin.y - 82. * rise
	if f.p.y > height + 5. and f.p.y < deck.origin.y + 32.:
		f.wipe(true)
