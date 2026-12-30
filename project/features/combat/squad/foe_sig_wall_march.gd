class_name FoeSigWallMarch
extends RefCounted
## n45 (--riot-mill-n45, sim): the riot rank comes on. Before, the whole rank stood as far off as
## its farthest man, and he had his place abreast of the others: with nine abreast the outer places
## are as far from Rivet as he already is, so the rank stood 10 to 20 m off for good, and each man
## of the next wave who joined at the end of the street called it back to him. Now ROW men make the
## front and the others follow behind it; a row goes by its middle man, waits for no straggler, and
## no place lies farther from Rivet than its man. Near him only the front keeps its line: the others
## come round it. Null = off.

const FLAG: String = "--riot-mill-n45"
const ROW: int = 5
const ROW_GAP_M: float = 1.6
## The front is this near: the men behind it go their own way round.
const LOOSE_M: float = 6.0
## A man behind must be this much nearer than one of the front to take his place.
const KEEP_M: float = 1.0
const EDGE_M: float = 0.1

var _front: Dictionary[int, bool] = {}


static func shipped() -> FoeSigWallMarch:
	return FoeSigWallMarch.new() if LaunchArgs.on(FLAG) else null


## The places of `members` this tick by id; who has none follows his own mind.
func places(
	members: Array[EnemyAgent], pit: EnemyPit, arch: EnemyRoster.Archetype
) -> Dictionary[int, Vector2]:
	var out: Dictionary[int, Vector2] = {}
	var knows: SquadMemory = SquadMemory.of(pit)
	if members.size() < 2 or (knows != null and knows.lost()):  # lost: each has a place to search
		return out
	var men: Array[EnemyAgent] = _this_side(members, pit.rivet_pos)
	if men.size() < 2:
		return out
	var front: Array[EnemyAgent] = men.slice(0, ROW)
	_front.clear()
	var mid: Vector2 = Vector2.ZERO
	for e: EnemyAgent in front:
		_front[e.id] = true
		mid += e.pos / front.size()
	var forward: Vector2 = mid.direction_to(pit.rivet_pos)
	if forward == Vector2.ZERO:
		return out
	var step: float = arch.speed_mps * arch.reaction_ticks * SimClock.TICK_DT
	var off: float = SquadKinds.reach_of(pit, maxf(0.0, _middle(front, pit, forward) - step))
	_row(front, off, forward, pit, arch, out)
	if off < LOOSE_M:
		return out
	for i: int in range(ROW, men.size(), ROW):
		var row: Array[EnemyAgent] = men.slice(i, i + ROW)
		off = maxf(off + ROW_GAP_M, _middle(row, pit, forward) - step)
		_row(row, off, forward, pit, arch, out)
	return out


## The men on the nearest one's side of Rivet, the nearest first; who stood in front keeps it.
func _this_side(members: Array[EnemyAgent], rivet: Vector2) -> Array[EnemyAgent]:
	var off: Dictionary[int, float] = {}
	for e: EnemyAgent in members:
		off[e.id] = e.pos.distance_to(rivet) - (KEEP_M if _front.has(e.id) else 0.0)
	var men: Array[EnemyAgent] = members.duplicate()
	men.sort_custom(
		func(a: EnemyAgent, b: EnemyAgent) -> bool:
			return off[a.id] < off[b.id] or (off[a.id] == off[b.id] and a.id < b.id)
	)
	var side: Vector2 = men[0].pos - rivet
	return men.filter(func(e: EnemyAgent) -> bool: return (e.pos - rivet).dot(side) > 0.0)


## How far before Rivet the middle man of `row` is, along the way the rank faces.
static func _middle(row: Array[EnemyAgent], pit: EnemyPit, forward: Vector2) -> float:
	var depths: Array[float] = []
	for e: EnemyAgent in row:
		depths.append((pit.rivet_pos - e.pos).dot(forward))
	depths.sort()
	@warning_ignore("integer_division")
	return depths[depths.size() / 2]


## `row` abreast `off` metres before Rivet, moved over until it fits the street; whoever is
## nearer than that goes to the side of his place, not back.
static func _row(
	row: Array[EnemyAgent],
	off: float,
	forward: Vector2,
	pit: EnemyPit,
	arch: EnemyRoster.Archetype,
	out: Dictionary[int, Vector2]
) -> void:
	var across: Vector2 = forward.orthogonal()
	row.sort_custom(
		func(a: EnemyAgent, b: EnemyAgent) -> bool:
			var x: float = a.pos.dot(across)
			var y: float = b.pos.dot(across)
			return a.id < b.id if x == y else x < y
	)
	var street: Rect2 = pit.bounds.grow(-EDGE_M)
	var over: Vector2 = Vector2.ZERO
	var half: float = (row.size() - 1) * 0.5
	for i: int in row.size():
		var depth: float = minf(off, maxf(0.0, (pit.rivet_pos - row[i].pos).dot(forward)))
		var at: Vector2 = (
			pit.rivet_pos - forward * depth + across * ((i - half) * arch.sig.wall_gap_m)
		)
		out[row[i].id] = at
		var by: Vector2 = at.clamp(street.position, street.end) - at
		over = by if by.length() > over.length() else over
	for e: EnemyAgent in row:
		out[e.id] = (out[e.id] + over).clamp(street.position, street.end)
