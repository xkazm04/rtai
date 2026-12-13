extends RefCounted
## n39 squad gauge, round 4: a round through a mate as the player sees it. The lanes (SquadLanes)
## and the turret's sweep check the mates where they stand on the fire tick, and the gauge's
## "through a mate" reads the line to Rivet on that tick. Neither sees a mate that walks into a
## round already on its way, nor a sweep that fires along its barrel past Rivet. This follows
## every hostile round in flight and counts, per weapon, the rounds whose path crossed a living
## hostile's body other than at its start (the shooter). Rounds pass through mates (no friendly
## fire): this is what the picture shows, not damage.

## A body this close to where the round was first seen is its shooter.
const ORIGIN_M: float = 0.9

var _from: Dictionary[Shot, Vector2] = {}
var _start: Dictionary[Shot, Vector2] = {}
var _crossed: Dictionary[Shot, bool] = {}
## weapon -> (rounds ended, rounds that crossed a mate)
var _rows: Dictionary[String, Vector2i] = {}


func observe(arena: CombatArena) -> void:
	var live: Dictionary[Shot, bool] = {}
	for s: Shot in arena.shots:
		if s.from_rivet:
			continue
		live[s] = true
		if not _from.has(s):
			_from[s] = s.pos
			_start[s] = s.pos
			_crossed[s] = false
			continue
		_crossed[s] = _crossed[s] or _through(arena, s, _from[s])
		_from[s] = s.pos
	for s: Shot in _from.keys():
		if live.has(s):
			continue
		var w: String = String(s.weapon)
		_rows[w] = _rows.get(w, Vector2i.ZERO) + Vector2i(1, int(_crossed[s]))
		for d: Dictionary in [_from, _start, _crossed]:
			@warning_ignore("return_value_discarded")
			d.erase(s)


func _through(arena: CombatArena, s: Shot, from: Vector2) -> bool:
	for h: Fighter in arena.hostiles:
		if not h.alive() or h.pos.distance_to(_start[s]) <= ORIGIN_M:
			continue
		if s.crossed(from, h.pos, h.radius_m):
			return true
	return false


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for w: String in _rows:
		var row: Vector2i = _rows[w]
		var share: float = snappedf(float(row.y) / row.x, 0.001) if row.x > 0 else 0.0
		out[w] = {"rounds": row.x, "crossed": row.y, "share": share}
	return out
