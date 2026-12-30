class_name StreetCut
extends RefCounted
## n45 road-ahead: a front whose building goes on behind the next block's (RouteTail). What lies
## west of the cut stays as it was, people on their way included; the rest was never in the picture.

const EDGE_PX: float = 0.4 * StreetPlace.PX


## Takes everything east of `x` (world px) off `spot`.
static func trim(spot: StreetPlace, x: float) -> void:
	spot.strip.end.x = minf(spot.strip.end.x, x - EDGE_PX)
	_clip(spot.doors, x)
	_clip(spot.shutters, x)
	_clip(spot.awnings, x)
	for f: StreetFace in spot.faces.duplicate():
		if f.rect.get_center().x >= x:
			spot.faces.erase(f)
	for p: StreetPlace.Prop in spot.props.duplicate():
		if p.foot.x >= x:
			spot.props.erase(p)
	for person: StreetPerson in spot.people.duplicate():
		if person.pos.x >= x:
			spot.people.erase(person)
		else:
			_keep_west(person, x - EDGE_PX)
	if spot.flock != null and _flown(spot.flock, x):
		spot.flock = null
	if spot.vent != StreetEnv.NOWHERE and spot.vent.x >= x:
		spot.vent = StreetEnv.NOWHERE
	spot.dirty = true


static func _flown(flock: StreetFlock, x: float) -> bool:
	for b: StreetFlock.Bird in flock.birds:
		if b.pos.x < x:
			return false
	return true


## His spot, his lane and his door lie before `x`.
static func _keep_west(person: StreetPerson, x: float) -> void:
	person._strip.end.x = minf(person._strip.end.x, x)
	person._home.x = minf(person._home.x, x)
	if person.door != StreetEnv.NOWHERE:
		person.door.x = minf(person.door.x, x)


## In place: the front's exits hold the same list of doors.
static func _clip(rects: Array[Rect2], x: float) -> void:
	for i: int in range(rects.size() - 1, -1, -1):
		var r: Rect2 = rects[i]
		if r.position.x >= x:
			rects.remove_at(i)
		else:
			r.end.x = minf(r.end.x, x)
			rects[i] = r
