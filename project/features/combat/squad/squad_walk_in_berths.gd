class_name SquadWalkInBerths
extends RefCounted
## n45 spread-in (part of --walk-in-n45): the places a wave starts from outside the picture. A
## block has three to five points for fifteen men, so they stood on each other's feet and ran in
## as one clump. Here nobody starts within GAP_M of a mate, the first row stands at the picture's
## edge (a slow kind has the shortest way), and a wave of the street comes up both ends of it
## where there is ground at both. Rivet runs at those he sees, so whoever comes from behind needs
## 7 to 12 s to catch up: only quick gunmen are sent there, and the first gun is always ahead.

const GAP_M: float = 2.6
const ROW_M: float = 2.6
const ROWS: int = 5
const KERB_IN_M: float = 0.8
## A metre along the edge costs this much of a metre back from it.
const LINE_K: float = 0.25
## The share of those who can go round, and what the second of them has over the first.
const BEHIND: float = 0.4
const SECOND: float = 0.2

## How far back from the edge the next man looks for a place: a row, while the wave has slow men.
var back_m: float = 0.0
var _slow: bool = false
## Those of this wave who could go round, and who did.
var _able: int = 0
var _behind: int = 0


## A new wave of `kinds`: its slow ones get the front row, or they would come last of all.
func begin(kinds: Array[StringName], roster: EnemyRoster) -> void:
	_able = 0
	_behind = 0
	_slow = false
	for kind: StringName in kinds:
		_slow = _slow or slow(roster.archetype(kind))


## A boss of the wave has no row in the roster (null): he does not walk in, he is mounted.
static func slow(a: EnemyRoster.Archetype) -> bool:
	return a != null and a.speed_mps > 0.0 and a.speed_mps <= SquadEntry.SLOW_MPS


## Which way out of the picture the next man of a street wave starts: `asked`, or the other end.
func way(asked: Vector2, foe: Fighter, squad: ArenaSquad, open_behind: bool) -> Vector2:
	var mind: SquadMind = squad.mind_for(foe)
	back_m = ROW_M if _slow and not slow(mind.agent.arch) else 0.0
	if not SquadEntry.goes_round(mind):
		return asked
	_able += 1
	if open_behind and _behind < floori(_able * BEHIND + SECOND):
		_behind += 1
		back_m = 0.0
		return -asked
	return asked


## The free places on the edge that lies `out` of Rivet, the best for a man asked at `asked`
## first. `edge` is how far the picture reaches.
static func places(
	out: Vector2, edge: Vector2, asked: Vector2, rivet: Vector2, ground: Rect2
) -> PackedVector2Array:
	var along: Vector2 = out.abs().orthogonal().abs()
	var low: float = ground.position.dot(along) + KERB_IN_M
	var high: float = ground.end.dot(along) - KERB_IN_M
	var gaps: int = maxi(1, floori((high - low) / GAP_M))
	var found: Array[Vector3] = []
	for row: int in ROWS:
		for lane: int in gaps + 1:
			# Every second man of a row half a row back: they come in loose order, not as a rank.
			var back: float = (row + 0.5 * (lane % 2)) * ROW_M
			var line: float = lerpf(low, high, float(lane) / gaps)
			var at: Vector2 = along * line + out.abs() * rivet + out * (edge.dot(out.abs()) + back)
			if at == at.clamp(ground.position, ground.end):
				var cost: float = back + LINE_K * absf(line - asked.dot(along))
				found.append(Vector3(cost, at.x, at.y))
	found.sort()
	var spots: PackedVector2Array = []
	for f: Vector3 in found:
		@warning_ignore("return_value_discarded")
		spots.append(Vector2(f.y, f.z))
	return spots


## True when no living mate of `foe` stands within GAP_M of `at`.
static func alone(at: Vector2, foe: Fighter, arena: CombatArena) -> bool:
	for mate: Fighter in arena.hostiles:
		if mate != foe and mate.alive() and mate.pos.distance_to(at) < GAP_M - 0.01:
			return false
	return true
