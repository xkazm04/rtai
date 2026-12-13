class_name SquadMarksView
extends RefCounted
## n39 squad, round 2: two squad decisions drawn over a head so a player can read them (never
## on the floor, never an attack's tell: those stay in the body).
##   - The fallback: for SHOW_TICKS after the order every ordered member wears two chevrons
##     that point the way back. Four heads marked in the same tick read as an order given.
##   - The push (round 3): the same chevrons, pointing at Rivet, when that line comes again.
##   - The search: a member or a station guard that has lost Rivet and is looking for him wears
##     a question hook until it sees him again.
## Police blue with an ink edge (the palette's small-marks blue). FoeOrdnanceView paints it;
## with the flag off there is no order and no search, so nothing is drawn.

const SHOW_TICKS: int = 72
const HEAD_M: float = 1.95
const HOOK: PackedVector2Array = [
	Vector2(-4, -11),
	Vector2(0, -14),
	Vector2(4, -11),
	Vector2(4, -7),
	Vector2(0, -4),
	Vector2(0, 0)
]


static func paint(view: Node2D, arena: CombatArena) -> void:
	var squad: ArenaSquad = arena.squad_ai
	var tactics: SquadTactics = squad.pit.tactics if squad != null else null
	for h: Fighter in arena.hostiles:
		if not h.alive():
			continue
		var at: Vector2 = FoeStunView.px(h.pos + Vector2.UP * HEAD_M)
		if tactics != null and ordered(tactics.rally, h.id, arena.tick):
			_chevrons(view, at, h.pos.direction_to(tactics.rally.spot))
		elif tactics != null and pushing(tactics.rally.push, h.id, arena.tick):
			_chevrons(view, at, h.pos.direction_to(arena.rivet.pos))
		elif searching(arena, h):
			_hook(view, at + Vector2.UP * (1.5 * sin(arena.tick * 0.12 + h.id)))


## True while `id` wears the fallback's mark.
static func ordered(rally: SquadRally, id: int, tick: int) -> bool:
	return rally.ordered(id) and tick - rally.ordered_tick < SHOW_TICKS


## True while `id` wears the mark of the line that comes again (the chevrons point at Rivet).
static func pushing(push: SquadPush, id: int, tick: int) -> bool:
	return push.has(id) and tick - push.started_tick < SHOW_TICKS


## True for a station guard on a search of its own, and for a wave member with no line while
## the squad searches.
static func searching(arena: CombatArena, h: Fighter) -> bool:
	if GuardSearch.searching(h):
		return true
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or squad.pit.tactics == null or not squad.minds.has(h.id):
		return false
	return squad.pit.tactics.sight.searching() and not squad.minds[h.id].agent.sees


static func _chevrons(view: Node2D, at: Vector2, back: Vector2) -> void:
	var side: Vector2 = back.orthogonal()
	for k: int in 2:
		var tip: Vector2 = at + back * (5.0 + 10.0 * k)
		_stroke(
			view, PackedVector2Array([tip + side * 8 - back * 8, tip, tip - side * 8 - back * 8])
		)


static func _hook(view: Node2D, at: Vector2) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for p: Vector2 in HOOK:
		@warning_ignore("return_value_discarded")
		points.append(at + p)
	_stroke(view, points)
	var pal: PaletteTokens = PaletteTokens.shared()
	view.draw_circle(at + Vector2(0, 5), 3.2, pal.color(&"ink"))
	view.draw_circle(at + Vector2(0, 5), 1.9, pal.color(&"cop_blue_hi"))


static func _stroke(view: Node2D, points: PackedVector2Array) -> void:
	var pal: PaletteTokens = PaletteTokens.shared()
	view.draw_polyline(points, pal.color(&"ink"), 6.5, true)
	view.draw_polyline(points, pal.color(&"cop_blue_hi"), 3.2, true)
