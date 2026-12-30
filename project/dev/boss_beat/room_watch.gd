class_name RoomWatch
extends ArenaHook
## n45 guard-room: how a boss's helpers stand, judged by how they are DRAWN and from outside
## whatever places them. A drawn helper is a box on the screen, DRAWN_M wide and high with his feet
## at its foot; the ground is foreshortened, so metres north-south count GROUND_K. Reads only,
## after BossHook's step.

## A King's guard as drawn, arms down (measured on stills at 64 px/m, the boss fight's camera).
const DRAWN_M: Vector2 = Vector2(1.2, 1.8)
## The King as drawn.
const BOSS_DRAWN_M: Vector2 = Vector2(2.0, 3.2)
## Screen metres a metre north-south takes (sin 55, the camera in a boss fight; headless keeps 70).
const GROUND_K: float = 0.82
## Two bodies are a heap when they share more than this part of one body.
const HEAP: float = 0.25
## A helper this close to Rivet can swing at him.
const REACH_M: float = 3.4

var boss: BossHook = null
var out: Dictionary[String, int] = {
	"pair": 0,  # ticks with two or more helpers standing
	"heap": 0,  # of those, two drawn bodies share more than HEAP
	"near": 0,  # ticks with two or more helpers within 5 m of Rivet
	"near_heap": 0,
	"cocked": 0,  # ticks a helper has his arm up
	"cocked_hid": 0,  # of those, another helper's body covers his by more than HEAP
	"cocked_king": 0,  # of those, he is behind the boss's drawing
	"stand": 0,  # helper-ticks
	"far": 0,  # helper-ticks out of reach and free to walk
	"far_ready": 0,  # of those, he could swing if he were in reach
	"idle_reach": 0,  # helper-ticks in reach, free to swing, not swinging
	"on_king": 0,  # helper-ticks more than half hidden behind the boss's drawing
	"in_wall": 0,  # helper-ticks with the feet inside a solid box
	"jump": 0,  # helper-ticks that moved a body further than a lunge's step
	"lost": 0,  # Rivet's health, all sources
	"sides": 0,  # near ticks in which the helpers near Rivet span more than 90 degrees round him
}
## The pair's states in each heap tick, "WINDUP+IDLE" style as numbers, for the reason why.
var why: Dictionary[String, int] = {}
var _was: Dictionary[int, Vector2] = {}
var _hp: float = -1.0


func step(stage: ArenaStage, _tick: int) -> void:
	var f: BossFight = boss.fight
	if f == null or f.state == BossFight.State.DEFEATED:
		return
	var hp: float = stage.arena.rivet.hp
	out["lost"] += roundi(maxf(_hp - hp, 0.0))
	_hp = hp
	var up: Array[BossFight] = []
	for a: BossFight in boss.adds.fights:
		if a.state != BossFight.State.DEFEATED:
			up.append(a)
			_one(a, stage)
	if up.size() >= 2:
		_pairs(up, stage.arena.rivet.pos)


func _one(a: BossFight, stage: ArenaStage) -> void:
	var at: Vector2 = a.body.pos
	var r: Vector2 = stage.arena.rivet.pos
	out["stand"] += 1
	out["on_king"] += int(_behind_boss(at))
	for box: Rect2 in stage.walls.boxes:
		if box.has_point(at):
			out["in_wall"] += 1
			break
	out["jump"] += int(_was.has(a.body.id) and _was[a.body.id].distance_to(at) > 0.2)
	_was[a.body.id] = at
	if a.state != BossFight.State.IDLE:
		return
	var ready: bool = a.t >= a.spec.phases[a.phase].gap
	for tick: int in a.ready_at.values():
		ready = ready and tick <= a.now()
	var far: bool = at.distance_to(r) > REACH_M
	out["far"] += int(far)
	out["far_ready"] += int(far and ready)
	out["idle_reach"] += int(ready and not far)


func _pairs(up: Array[BossFight], r: Vector2) -> void:
	out["pair"] += 1
	var heap: bool = false
	var near: Array[BossFight] = []
	for i: int in up.size():
		if up[i].body.pos.distance_to(r) <= 5.0:
			near.append(up[i])
		var hid: bool = false
		for j: int in up.size():
			if i == j or shared(up[i].body.pos, up[j].body.pos) <= HEAP:
				continue
			hid = true
			heap = true
			if i < j:
				var s: Array[int] = [up[i].state, up[j].state]
				s.sort()
				var key: String = "%d+%d" % s
				why[key] = why.get(key, 0) + 1
		if up[i].state == BossFight.State.WINDUP:
			out["cocked"] += 1
			out["cocked_hid"] += int(hid)
			out["cocked_king"] += int(_behind_boss(up[i].body.pos))
	out["heap"] += int(heap)
	if near.size() >= 2:
		out["near"] += 1
		out["near_heap"] += int(heap)
		out["sides"] += int(_span(near, r) > PI * 0.5)


## The boss's drawing covers more than half of the helper's (both stand on their feet's ground).
func _behind_boss(at: Vector2) -> bool:
	var d: Vector2 = at - boss.fight.body.pos
	if d.y >= 0.0:
		return false
	var feet: float = -d.y * GROUND_K
	var wide: float = clampf((BOSS_DRAWN_M.x + DRAWN_M.x) * 0.5 - absf(d.x), 0.0, DRAWN_M.x)
	var high: float = clampf(BOSS_DRAWN_M.y - feet, 0.0, DRAWN_M.y)
	return wide * high > 0.5 * DRAWN_M.x * DRAWN_M.y


## The widest angle between two of `near` seen from Rivet.
static func _span(near: Array[BossFight], r: Vector2) -> float:
	var most: float = 0.0
	for a: BossFight in near:
		for b: BossFight in near:
			most = maxf(most, absf((a.body.pos - r).angle_to(b.body.pos - r)))
	return most


## The part of one drawn body that a second one standing at `b` covers (or is covered by).
static func shared(a: Vector2, b: Vector2) -> float:
	var d: Vector2 = (a - b).abs()
	d.y *= GROUND_K
	return maxf(0.0, 1.0 - d.x / DRAWN_M.x) * maxf(0.0, 1.0 - d.y / DRAWN_M.y)


func write_state(_out: StreamPeerBuffer) -> void:
	pass
