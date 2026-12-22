class_name StreetExtras
extends RefCounted
## What a front may have besides its scenes (n43 street): a passer-by, somebody in the doorway,
## pigeons, a steaming grate. Each on about `share` of the places, picked by the place's key.

const PX: float = SimConst.PX_PER_M


## Back and forth in the lane by the kerb, over the widest stretch with nothing standing in it.
static func pass_by(place: StreetPlace, share: float) -> void:
	if StreetEnv.unit(place.key, 13) >= share:
		return
	var strip: Rect2 = place.strip
	var from: float = strip.position.x
	var best: Vector2 = Vector2.ZERO
	place.fixed.sort()
	for f: Vector2 in place.fixed + ([Vector2(strip.end.x, strip.end.x)] as Array[Vector2]):
		if f.x - from > best.y - best.x:
			best = Vector2(from, f.x)
		from = maxf(from, f.y)
	if best.y - best.x < 4.0 * PX:
		return
	var scene: StreetLifeTable.Scene = StreetLifeTable.shared().scenes[&"errand"]
	if place.stage(scene, 50, (best.x + best.y) * 0.5):
		place.people[-1].keep_to(Rect2(best.x, strip.position.y, best.y - best.x, strip.size.y))


## Leaning in a door of the front; he needs no umbrella, and on the alarm he is inside at once.
static func doorman(place: StreetPlace, share: float) -> void:
	if place.doors.is_empty() or StreetEnv.unit(place.key, 14) >= share:
		return
	var t: StreetLifeTable = StreetLifeTable.shared()
	var foot: Vector2 = place.exits.near(place.centre)
	if place.fixed.any(func(f: Vector2) -> bool: return foot.x > f.x and foot.x < f.y):
		return
	var role: StreetLifeTable.Role = t.scenes[&"doorway"].roles[0]
	place.join(StreetPerson.new(t, role, foot, Rect2(foot, Vector2(1.0, 1.0)), place.key * 19))
	place.people[-1].sheltered = true


static func roost(place: StreetPlace, share: float) -> void:
	var x: float = place.slot(42.0, 78)
	if StreetEnv.unit(place.key, 15) < share and x != INF:
		var y: float = place.strip.position.y + place.strip.size.y * 0.75
		place.flock = StreetFlock.new(Vector2(x, y), place.key)
		place.block(x, 42.0)


static func breathe(place: StreetPlace, share: float) -> void:
	var x: float = place.slot(20.0, 77)
	if StreetEnv.unit(place.key, 12) < share and x != INF:
		place.vent = Vector2(x, place.strip.position.y + place.strip.size.y * 0.6)
		place.block(x, 24.0)
