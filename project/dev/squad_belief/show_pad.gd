extends InputSource
## The fixed script of show.tscn: rows of (until tick, where to, what he does on the way). He
## walks straight to each mark; the marks are laid so that no box is in the way.

const THERE_M: float = 0.02
## He slows into a mark over this much: the way behind the cargo is a decimetre wider than he is.
const EASE_M: float = 0.35
const MIDDLE_X: float = 12.0
const CASES: Dictionary[String, Array] = {
	"hide":
	[
		[150, Vector2(9.0, -0.5), &"fire"],
		[190, Vector2(4.7, -1.6), &"sprint"],
		[250, Vector2(4.7, -5.5), &""],
		[405, Vector2(9.4, -5.4), &""],
		[430, Vector2(11.6, -5.2), &""],
		[455, Vector2(11.8, -1.6), &"sprint"],
		[900, Vector2.INF, &"melee"],
	],
	"camp": [[900, Vector2(7.0, -2.2), &"fire"]],
	"turtle": [[900, Vector2(9.0, -0.5), &"guard"]],
	"kite": [[900, Vector2(9.0, -0.5), &"kite"]],
	"away":  # into a gap where they see him go, along behind the cargo, and he waits far off
	[
		[130, Vector2(12.5, -0.3), &"fire"],
		[165, Vector2(11.6, -2.0), &"sprint"],
		[205, Vector2(11.6, -5.4), &""],
		[900, Vector2(24.7, -4.4), &""],
		[1200, Vector2.INF, &"melee"],
	],
}

var stage: ArenaStage
## The squad comes from the west end instead (the cast mirrored about MIDDLE_X).
var west: bool = false
var _rows: Array = []
var _was_fire: bool = false


func choose(case: String) -> bool:
	_rows = CASES.get(case, [])
	west = case == "away"
	return not _rows.is_empty()


## Where he stands at first: his first mark.
func start() -> Vector2:
	return _rows[0][1]


func sample(tick: int) -> TickInput:
	var row: Array = _rows[-1]
	for r: Array in _rows:
		var until: int = r[0]
		if tick < until:
			row = r
			break
	var goal: Vector2 = row[1]
	var act: StringName = row[2]
	var arena: CombatArena = stage.arena
	var actions: PlayerActions = stage.pilot.actions
	var foe: Vector2 = _nearest(arena)
	if act == &"kite":
		goal = Vector2(foe.x - 9.0, 1.5 * sin(tick * 0.02))
		act = &"fire"
	if not goal.is_finite():  # at the nearest man
		goal = foe + foe.direction_to(arena.rivet.pos) * 1.3
	if act == &"melee" and tick % 24 != 0:
		act = &"sprint" if goal.distance_to(arena.rivet.pos) > 2.0 else &""
	var move: Vector2 = goal - arena.rivet.pos
	var pace: float = clampf(move.length() / EASE_M, 0.15, 1.0) * TickInput.AXIS_MAX
	move = Vector2.ZERO if move.length() < THERE_M else move.normalized() * pace
	var bits: int = PlayerCommand.pack_aim(arena.rivet.pos.direction_to(foe), actions, 8.0)
	if act != &"" and actions.bit(act) >= 0:
		bits |= 1 << actions.bit(act)
	return TickInput.new(bits, roundi(move.x), roundi(move.y))


static func _nearest(arena: CombatArena) -> Vector2:
	var best: Vector2 = arena.rivet.pos + Vector2.RIGHT
	var best_d: float = INF
	for h: Fighter in arena.hostiles:
		if h.alive() and h.pos.distance_to(arena.rivet.pos) < best_d:
			best = h.pos
			best_d = h.pos.distance_to(arena.rivet.pos)
	return best
