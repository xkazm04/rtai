class_name ApartWatch
extends ArenaHook
## n45 cult-apart: do two helpers of a boss stand in one another, and does one stand before the
## boss's own drawing? Judged by how they are DRAWN (SeenWatch's boxes, feet on the ground point)
## and from outside whatever places them. Reads only, after BossHook's step.

## Two bodies are in one place when they share more than this part of one.
const SHARE: float = 1.0 / 3.0
## A helper stands before the boss when more than this part of him has the boss behind it.
const BEFORE: float = 0.5
## A boss's near boots are drawn this far (m of screen) below his own ground point.
const BOOTS_M: Dictionary[StringName, float] = {&"king": 0.2, &"kronk": 1.0}

var boss: BossHook = null
var out: Dictionary[String, int] = {
	"pair": 0,  # ticks with two or more helpers standing
	"in_one": 0,  # of those, two of them share more than SHARE
	"in_one_strike": 0,  # of those, one of the two winds up or strikes
	"stand": 0,  # helper-ticks
	"before": 0,  # of those, he stands before the boss's drawing
	"before_strike": 0,  # of those, he winds up or strikes
}
## Every stretch of ticks in which one pair stood in one another: [first tick, ticks, of those with
## one of them striking, both states at its start, whether either aim was fixed, how they stood from
## each other (m)].
var runs: Array[Array] = []
var _live: Dictionary[Vector2i, Array] = {}


func step(_stage: ArenaStage, tick: int) -> void:
	var f: BossFight = boss.fight
	if f == null or not SeenWatch.HELPER_M.has(f.spec.id):
		return
	var up: Array[BossFight] = []
	for a: BossFight in boss.adds.fights:
		if a.state != BossFight.State.DEFEATED:
			up.append(a)
			var front: bool = f.state != BossFight.State.DEFEATED and before(a.body.pos)
			out["stand"] += 1
			out["before"] += int(front)
			out["before_strike"] += int(front and _strikes(a))
	_pairs(up, tick)


func _pairs(up: Array[BossFight], tick: int) -> void:
	var now: Dictionary[Vector2i, bool] = {}
	var strike: bool = false
	for i: int in up.size():
		for j: int in range(i + 1, up.size()):
			if shared(up[i].body.pos, up[j].body.pos) <= SHARE:
				continue
			var key: Vector2i = Vector2i(up[i].body.id, up[j].body.id)
			var arm: bool = _strikes(up[i]) or _strikes(up[j])
			now[key] = arm
			strike = strike or arm
			if not _live.has(key):
				_live[key] = [tick, 0, 0] + _how(up[i], up[j])
				runs.append(_live[key])
			_live[key][1] += 1
			_live[key][2] += int(arm)
	for key: Vector2i in _live.keys():
		if not now.has(key):
			@warning_ignore("return_value_discarded")
			_live.erase(key)
	out["pair"] += int(up.size() >= 2)
	out["in_one"] += int(not now.is_empty())
	out["in_one_strike"] += int(strike)


static func _how(a: BossFight, b: BossFight) -> Array:
	var d: Vector2 = b.body.pos - a.body.pos
	return [a.state, b.state, int(a.locked), int(b.locked), snappedf(d.x, 0.1), snappedf(d.y, 0.1)]


static func _strikes(f: BossFight) -> bool:
	return f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE


## The part of one helper's box another one's covers.
func shared(a: Vector2, b: Vector2) -> float:
	var box: Vector2 = SeenWatch.HELPER_M[boss.fight.spec.id]
	var d: Vector2 = (a - b).abs()
	d.y *= RoomWatch.GROUND_K
	return maxf(0.0, 1.0 - d.x / box.x) * maxf(0.0, 1.0 - d.y / box.y)


## More than half of a helper at `at` is drawn over the boss.
func before(at: Vector2) -> bool:
	var d: Vector2 = at - boss.fight.body.pos
	if d.y < 0.0:
		return false
	var b: Vector3 = SeenWatch.BOSS_M[boss.fight.spec.id]
	var h: Vector2 = SeenWatch.HELPER_M[boss.fight.spec.id]
	var feet: float = -d.y * RoomWatch.GROUND_K
	var wide: float = clampf((b.x + h.x) * 0.5 - absf(d.x), 0.0, h.x)
	var high: float = maxf(minf(b.y, feet + h.y) - maxf(-BOOTS_M[boss.fight.spec.id], feet), 0.0)
	return wide * high > BEFORE * h.x * h.y


func write_state(_out: StreamPeerBuffer) -> void:
	pass
