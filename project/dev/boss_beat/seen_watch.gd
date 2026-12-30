class_name SeenWatch
extends ArenaHook
## n45 seen-helper: how much of a helper who winds up is covered by his boss, judged by how both
## are DRAWN and from outside whatever places them. The boss is a box on the screen standing on his
## own ground point, laid over stills of the fight camera; the helper is one too. One row a wind-up.
## Reads only, after BossHook's step.

## The solid of each boss's drawing: width, top (m of screen) and the air under it (between legs).
const BOSS_M: Dictionary[StringName, Vector3] = {
	&"king": Vector3(2.0, 3.2, 0.0), &"kronk": Vector3(4.8, 6.2, 0.6)
}
const HELPER_M: Dictionary[StringName, Vector2] = {
	&"king": Vector2(1.2, 1.8), &"kronk": Vector2(1.0, 1.7)
}
const COVERED: float = 0.5
## The last ticks of a wind-up: the ones that tell the blow (KronkCultPose, GangPoses).
const CUE: int = 22

var boss: BossHook = null
## [helper, attack ticks seen, covered ticks, covered of the last CUE, 1 = the blow came, tick it
## began, ticks he stood ready and in reach before it, Rivet himself was covered at the end, places
## from the boss at its start and end]
var rows: Array[Array] = []
var _live: Dictionary[int, Array] = {}
var _ready: Dictionary[int, int] = {}


func step(stage: ArenaStage, tick: int) -> void:
	var f: BossFight = boss.fight
	if f == null or f.state == BossFight.State.DEFEATED:
		return
	for a: BossFight in boss.adds.fights:
		_note(a, tick, stage.arena.rivet.pos)


func _note(a: BossFight, tick: int, r: Vector2) -> void:
	var id: int = a.body.id
	if a.state == BossFight.State.WINDUP:
		if not _live.has(id):
			_live[id] = [tick, _ready.get(id, 0), [], _places(a, r)]
			_ready[id] = 0
		var seen: Array = _live[id][2]
		seen.append(int(covered(a.body.pos) > COVERED))
		return
	if _live.has(id):
		var one: Array = _live[id]
		var all: Array = one[2]
		var cue: Array = all.slice(-CUE)
		var came: int = int(a.state != BossFight.State.DEFEATED and a.state != BossFight.State.IDLE)
		var rivet_hid: int = int(covered(r) > COVERED)
		var row: Array = [
			id, all.size(), all.count(1), cue.count(1), came, one[0], one[1], rivet_hid
		]
		row.append([one[3], _places(a, r)])
		rows.append(row)
		@warning_ignore("return_value_discarded")
		_live.erase(id)
	_ready[id] = _ready.get(id, 0) + int(_could(a, r)) if a.state == BossFight.State.IDLE else 0


## Where he and Rivet stand from the boss (m), to one decimal.
func _places(a: BossFight, r: Vector2) -> Array[float]:
	var d: Vector2 = a.body.pos - boss.fight.body.pos
	var e: Vector2 = r - boss.fight.body.pos
	return [snappedf(d.x, 0.1), snappedf(d.y, 0.1), snappedf(e.x, 0.1), snappedf(e.y, 0.1)]


## He may swing now: free, rested and in reach.
static func _could(a: BossFight, r: Vector2) -> bool:
	var swipe: BossAttack = a.spec.attacks[&"swipe"]
	return a.now() >= a.ready_at.get(&"swipe", 0) and swipe.fits(a.body.pos.distance_to(r))


## The part of a helper's box at `at` that the boss's box hides.
func covered(at: Vector2) -> float:
	var d: Vector2 = at - boss.fight.body.pos
	if d.y >= 0.0 or not BOSS_M.has(boss.fight.spec.id):
		return 0.0
	var b: Vector3 = BOSS_M[boss.fight.spec.id]
	var h: Vector2 = HELPER_M[boss.fight.spec.id]
	var feet: float = -d.y * RoomWatch.GROUND_K
	var wide: float = clampf((b.x + h.x) * 0.5 - absf(d.x), 0.0, h.x)
	var high: float = maxf(minf(b.y, feet + h.y) - maxf(b.z, feet), 0.0)
	return wide * high / (h.x * h.y)


func write_state(_out: StreamPeerBuffer) -> void:
	pass
