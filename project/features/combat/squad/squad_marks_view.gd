class_name SquadMarksView
extends RefCounted
## n39 squad, round 2: two squad decisions drawn over a head so a player can read them (never
## on the floor, never an attack's tell: those stay in the body).
##   - The fallback: for SHOW_TICKS after the order every ordered member wears two chevrons
##     that point the way back. Four heads marked in the same tick read as an order given.
##   - The push (round 3): the same chevrons, pointing at Rivet, when that line comes again.
##   - The call (round 4, SquadCall): the cop who gives the order wears two pairs of sound arcs
##     either side of his head, rippling out, for SHOUT_TICKS: "(( ))" beside the one man who
##     stands turned away while his mates still face Rivet.
##   - The search: a member or a station guard that has lost Rivet and is looking for him wears
##     a question hook until it sees him again.
## Police blue with an ink edge (the palette's small-marks blue). FoeOrdnanceView paints it;
## with the flag off there is no order and no search, so nothing is drawn.

const SHOW_TICKS: int = 72
const SHOUT_TICKS: int = 42
## The arcs' radii (px) and half span (radians) either side of the head.
const SHOUT_R: Array[float] = [13.0, 21.0]
## n40: three arcs, the outer one out to about 70 px across, so the call reads at full frame.
const SHOUT_R_N40: Array[float] = [13.0, 23.0, 33.0]
const SHOUT_SPAN: float = 0.6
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
	SquadShoutView.paint(view, arena)  # n43: the line called out, over the caller
	for h: Fighter in arena.hostiles:
		if not h.alive():
			continue
		var at: Vector2 = FoeStunView.px(h.pos + Vector2.UP * HEAD_M)
		var shout: float = shouting(tactics, h.id, arena.tick)
		if shout >= 0.0:  # the caller wears the call alone: arcs and chevrons read as one blot
			_shout(view, at, shout, SHOUT_R_N40 if tactics.n40 != null else SHOUT_R)
			continue
		if tactics != null and ordered(tactics.rally, h.id, arena.tick):
			_chevrons(view, at, h.pos.direction_to(tactics.rally.spot))
		elif tactics != null and pushing(tactics.rally.push, h.id, arena.tick):
			_chevrons(view, at, h.pos.direction_to(arena.rivet.pos))
		elif searching(arena, h):
			_hook(view, at + Vector2.UP * (1.5 * sin(arena.tick * 0.12 + h.id)))


## True while `id` wears the fallback's mark.
static func ordered(rally: SquadRally, id: int, tick: int) -> bool:
	return rally.ordered(id) and tick - rally.ordered_tick < SHOW_TICKS


## How far into its call `id` is (0..1) while it wears the shout arcs; -1: it does not.
static func shouting(tactics: SquadTactics, id: int, tick: int) -> float:
	if tactics == null:
		return -1.0
	for call: SquadCall in SquadCall.all(tactics):
		var age: int = tick - call.since
		if call.caller == id and call.since >= 0 and age >= 0 and age < SHOUT_TICKS:
			return float(age) / SHOUT_TICKS
	return -1.0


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


## Two arcs each side of the head that ripple out over the call (k 0..1).
static func _shout(view: Node2D, at: Vector2, k: float, radii: Array[float]) -> void:
	var pal: PaletteTokens = PaletteTokens.shared()
	var grow: float = 1.0 + 0.35 * fmod(k * 3.0, 1.0)
	for side: float in [0.0, PI]:
		for r: float in radii:
			var a0: float = side - SHOUT_SPAN
			var a1: float = side + SHOUT_SPAN
			view.draw_arc(at, r * grow, a0, a1, 10, pal.color(&"ink"), 6.0, true)
			view.draw_arc(at, r * grow, a0, a1, 10, pal.color(&"cop_blue_hi"), 3.0, true)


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
