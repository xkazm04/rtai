class_name RoofWatch
extends RefCounted
## n45 stall-roof (dev): every tick, whose feet are inside a prop's solid box and how he came there;
## and who stands clear behind a prop with his feet under its drawn top. The second one is somebody
## the street paints on the roof as long as its props lie under everybody.

## Deeper than this is inside (a body on the edge is not).
const DEEP_M: float = 0.05
## No man walks this far in a tick.
const SNAP_M: float = 0.2


class Thing:
	var name: String
	var box: Rect2
	var art: Rect2


var stage: ArenaStage
var street: GauntletStreet = null
## "who: how" -> ticks inside, and -> how many times.
var inside: Dictionary[String, int] = {}
var visits: Dictionary[String, int] = {}
## "who" -> ticks, and "who on a what" -> ticks, behind and under the drawn top.
var behind: Dictionary[String, int] = {}
var on_what: Dictionary[String, int] = {}
var spells: Array[String] = []
var _was: Dictionary[int, Vector2] = {}
var _how: Dictionary[int, String] = {}
var _since: Dictionary[int, int] = {}


func _init(p_stage: ArenaStage, p_street: GauntletStreet = null) -> void:
	stage = p_stage
	street = p_street


func step() -> void:
	var things: Array[Thing] = _things()
	var arena: CombatArena = stage.arena
	var now: Dictionary[int, Vector2] = {}
	for f: Fighter in arena.hostiles + ([arena.rivet] as Array[Fighter]):
		now[f.id] = f.pos
		_inside(f, things)
		_behind(f, things)
	_was = now


func _things() -> Array[Thing]:
	var out: Array[Thing] = []
	if street != null:
		for block: GauntletSegment in street.window:
			for p: ArenaStation.Prop in block.station.props:
				if not p.kind.begins_with("cover") or p is GauntletCars.CarFootprint:
					continue
				var entry: String = "high" if p.kind == "cover_high" else "low"
				var t: Thing = _thing(p, Vector2.ZERO)
				t.name = block.dressing[entry]
				var k: float = block.dressing[entry + "_scale"]
				if not block.dressing["landmark"] in ["barriers", "viaduct"]:
					t.art = GauntletPropArt.cover_rect(t.name, t.box, k)
				out.append(t)
		return out
	for s: ArenaStation in stage.stations.stations:
		for p: ArenaStation.Prop in s.props:
			if p.kind.begins_with("cover"):
				var t: Thing = _thing(p, stage.plan.base)
				var px: Rect2 = Rect2(Ink.px(t.box.position), t.box.size * Ink.PX_PER_M)
				var art: Rect2 = ArenaPropCards.stand_rect(p.kind, px)
				t.art = Rect2(art.position / Ink.PX_PER_M, art.size / Ink.PX_PER_M)
				out.append(t)
	return out


static func _thing(p: ArenaStation.Prop, base: Vector2) -> Thing:
	var t: Thing = Thing.new()
	t.name = p.kind
	t.box = Rect2(base + p.at - p.size * 0.5, p.size)
	return t


func _who(f: Fighter) -> String:
	if f == stage.arena.rivet:
		return "Rivet"
	return "a foe" if f.alive() else "a dead one"


func _inside(f: Fighter, things: Array[Thing]) -> void:
	for t: Thing in things:
		if not t.box.grow(-DEEP_M).has_point(f.pos):
			continue
		if not _how.has(f.id):
			_how[f.id] = _way(f)
			_count(visits, "%s: %s" % [_who(f), _how[f.id]])
			spells.append(
				"tick %d %s #%d %s in %s" % [stage.arena.tick, _who(f), f.id, _how[f.id], t.name]
			)
		_count(inside, "%s: %s" % [_who(f), _how[f.id]])
		return
	@warning_ignore("return_value_discarded")
	_how.erase(f.id)


func _way(f: Fighter) -> String:
	if not _was.has(f.id):
		return "born there"
	if f == stage.arena.rivet and stage.pilot.motion.vault.airborne():
		return "vaults"
	var settle: BodySettle = stage.arena.settle
	if settle != null and settle._slides.has(f.id):
		return "thrown"
	return "in one leap" if _was[f.id].distance_to(f.pos) > SNAP_M else "walked"


## Feet north of the box and on its drawn art.
func _behind(f: Fighter, things: Array[Thing]) -> void:
	for t: Thing in things:
		if f.pos.y > t.box.position.y + DEEP_M or not t.art.has_point(f.pos):
			continue
		_count(behind, _who(f))
		_count(on_what, "%s on a %s" % [_who(f), t.name])
		if not _since.has(f.id):
			_since[f.id] = stage.arena.tick
			if not f.alive():
				spells.append("tick %d: a dead one #%d on a %s" % [stage.arena.tick, f.id, t.name])
		return
	if _since.has(f.id):
		var n: int = stage.arena.tick - _since[f.id]
		if n >= 30:
			spells.append("tick %d on: %s #%d on a roof, %d" % [_since[f.id], _who(f), f.id, n])
		@warning_ignore("return_value_discarded")
		_since.erase(f.id)


static func _count(into: Dictionary[String, int], key: String) -> void:
	into[key] = into.get(key, 0) + 1
