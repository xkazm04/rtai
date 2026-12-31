class_name DeadWatch
extends RefCounted
## n45 dead-linger, the count: every dead body of a running fight, once a tick, and whether anything
## still draws it. A row for each body that goes (nothing draws it any more, or it starts to turn
## black or to shrink), with where it lay: `seen` = inside the picture. It reads, never writes.

## A body between two drawings for this long is a change of hands, not a body that went.
const BLINK_TICKS: int = 4
const DARK: float = 0.95


class Body:
	var kind: String = ""
	var at: Vector2 = Vector2.ZERO
	var died: int = 0
	var drawn: bool = false
	var by: String = ""
	var missing: int = 0
	var gone: bool = false
	var row: Dictionary = {}


var rows: Array[Dictionary] = []
var dead: int = 0
## The most bodies drawn at once: in the picture, and anywhere.
var most_seen: int = 0
var most_seen_tick: int = 0
var most: int = 0
var cast: ArenaRigs = null
var kills: KillView = null
var _bodies: Dictionary[int, Body] = {}


func see(arena: CombatArena, tick: int) -> void:
	for h: Fighter in arena.hostiles:
		if h.alive() or h.brain_owned:
			continue
		var b: Body = _bodies.get(h.id)
		if b == null:
			b = Body.new()
			b.kind = String(h.archetype)
			b.died = tick
			_bodies[h.id] = b
			dead += 1
		b.at = h.pos
	var picture: Rect2 = VehicleCull.screen_m(cast.rigs, 0.0)
	var holders: Dictionary[int, Node2D] = _copies()
	var drawn: int = 0
	var seen: int = 0
	for id: int in _bodies:
		var b: Body = _bodies[id]
		if b.gone:
			continue
		var inside: bool = picture.has_point(b.at)
		var copy: Node2D = holders.get(id)
		_look(id, b, copy, inside, tick)
		if b.drawn and not b.gone:
			drawn += 1
			seen += 1 if inside else 0
	most = maxi(most, drawn)
	if seen > most_seen:
		most_seen = seen
		most_seen_tick = tick


## How many bodies went inside the picture.
func seen_going() -> int:
	return rows.filter(func(r: Dictionary) -> bool: return r["seen"]).size()


func _look(id: int, b: Body, copy: Node2D, inside: bool, tick: int) -> void:
	var item: CanvasItem = copy
	var by: String = "kill"
	if item == null:
		item = _of_robot(id)
		by = "robot"
	if item == null:
		item = _of_person(id)
		by = "person"
	if item == null:
		if not b.drawn:
			return
		if b.missing == 0:
			b.row = _row(id, b, "gone", inside, tick)
		b.missing += 1
		if b.missing >= BLINK_TICKS:
			_book(b)
		return
	b.missing = 0
	b.drawn = true
	b.by = by
	if item.modulate.r < DARK or item.modulate.a < DARK:
		var how: String = "black" if item.modulate.r < DARK else "fades"
		b.row = _row(id, b, how, inside, tick)
		_book(b)


func _row(id: int, b: Body, how: String, inside: bool, tick: int) -> Dictionary:
	var row: Dictionary = {"id": id, "kind": b.kind, "how": how, "by": b.by, "tick": tick}
	row["age"] = tick - b.died
	row["seen"] = inside
	row["at"] = [snappedf(b.at.x, 0.1), snappedf(b.at.y, 0.1)]
	row["rivet_m"] = snappedf(cast.stage.arena.rivet.pos.distance_to(b.at), 0.1)
	return row


func _book(b: Body) -> void:
	b.gone = true
	rows.append(b.row)


## The kills' own copies by victim.
func _copies() -> Dictionary[int, Node2D]:
	var out: Dictionary[int, Node2D] = {}
	if kills == null:
		return out
	for serial: int in kills._holders:
		var holder: Node2D = kills._holders[serial]
		if _up(holder) and kills._victim.has(serial):
			out[kills._victim[serial]] = holder
	return out


func _of_robot(id: int) -> CanvasItem:
	if cast.robots == null:
		return null
	var fx: Node2D = cast.robots.deaths.fx_of(id)
	if _up(fx):
		return fx
	var rig: CutRig = cast.robots.rig_for(id)
	if not _up(rig):
		return RobotDeaths.card_of(rig) if is_instance_valid(rig) else null
	var card: Sprite2D = RobotDeaths.card_of(rig)
	return card if card != null else rig


func _of_person(id: int) -> CanvasItem:
	var linger: CorpseLinger = cast.robots.linger if cast.robots != null else null
	if linger != null and _up(linger.kept(id)):
		return linger.kept(id)
	var kept: Sprite2D = cast.rigs.rest.top_sprite(id)
	if _up(kept):
		return kept
	var rig: CutRig = cast.rigs.rig_for(id)
	return rig if _up(rig) else null


static func _up(item: CanvasItem) -> bool:
	return (
		is_instance_valid(item) and not item.is_queued_for_deletion() and item.is_visible_in_tree()
	)
