class_name FootHuntMarks
extends RefCounted
## n45 foot-hunt (dev): the rounds the officers fire, and the pairs who stand in one another.

const HEAP_M: float = 0.5
const MUZZLE_S: float = 0.22

var rounds: int = 0
var fired_at: int = -10000
var heap_s: float = 0.0
var heap_by: Dictionary[String, float] = {}
var heaps: Dictionary[String, bool] = {}
var _shots: Dictionary[int, bool] = {}
var _muzzle: Dictionary[int, float] = {}


## Rounds fired this tick: a sim officer's muzzle clock starts again, a new round in the arena.
func guns(stage: RoamStage, snap: PackedFloat64Array, tick: int) -> void:
	var now: Dictionary[int, bool] = {}
	for s: Shot in stage.arena.shots:
		if s.from_rivet or s.shooter_id == RoamRounds.SHOOTER_ID:
			continue
		var id: int = s.get_instance_id()
		now[id] = true
		if not _shots.has(id):
			rounds += 1
			fired_at = tick
	_shots = now
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[r + 1]) != SimConst.K_COP:
			continue
		var slot: int = int(snap[r])
		if snap[r + 10] > MUZZLE_S and _muzzle.get(slot, 0.0) <= MUZZLE_S:
			rounds += 1
			fired_at = tick
		_muzzle[slot] = snap[r + 10]


func pairs(who: Array[Array]) -> void:
	for a: int in who.size():
		for b: int in a:
			var pa: Vector2 = who[a][1]
			var pb: Vector2 = who[b][1]
			if pa.distance_to(pb) >= HEAP_M:
				continue
			var ids: Array[String] = [who[b][0], who[a][0]]
			var kind: String = ids[0][0] + ids[1][0]
			heap_s += FootHuntTally.DT
			heap_by[kind] = heap_by.get(kind, 0.0) + FootHuntTally.DT
			heaps["%s %s" % ids] = true
