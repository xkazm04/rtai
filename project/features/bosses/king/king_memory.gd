class_name KingMemory
extends RefCounted
## n37: the King remembers what worked (--boss-brain; king.json `memory`). Every blow he
## finishes is scored by how Rivet met it: it landed clean, the guard took it, a parry turned it,
## or it met nothing. A row's score moves by that outcome's number and every score fades by
## `keep` each time he finishes a blow; the row's pick weight is its table weight times
## 1 + k x score, held between `min` and `max`. So the blow Rivet keeps parrying comes less and
## the one that keeps landing comes back: he adapts over the fight. Sim state: hashed.

const LANDED: StringName = &"landed"
const BLOCKED: StringName = &"blocked"
const PARRIED: StringName = &"parried"
const MISSED: StringName = &"missed"

var deltas: Dictionary[StringName, float] = {}
var keep: float = 1.0
var k: float = 0.0
var least: float = 1.0
var most: float = 1.0
## {from, to, below}: KingWits swaps a reaction's move while `from` is remembered under `below`.
var swap: Dictionary = {}
var score: Dictionary[StringName, float] = {}
var tally: Dictionary[StringName, int] = {LANDED: 0, BLOCKED: 0, PARRIED: 0, MISSED: 0}
## n43: the model every boss shares keeps the scores instead (BossMind); null = his own.
var mind: BossMind = null
var _base: Dictionary[StringName, float] = {}


func _init(cfg: Dictionary = {}) -> void:
	for id: StringName in [LANDED, BLOCKED, PARRIED, MISSED]:
		deltas[id] = BossAttack.opt(cfg, String(id), 0.0)
	keep = BossAttack.opt(cfg, "keep", 1.0)
	k = BossAttack.opt(cfg, "k", 0.0)
	least = BossAttack.opt(cfg, "min", 1.0)
	most = BossAttack.opt(cfg, "max", 1.0)
	swap = BossAttack.opt_object(cfg, "swap")


func on() -> bool:
	return k > 0.0


## How a finished blow went, from what the fight knows.
static func outcome(landed: bool, parried: bool, blocked: bool) -> StringName:
	if parried:
		return PARRIED
	if blocked:
		return BLOCKED
	return LANDED if landed else MISSED


## He finished `a` with `how`: every score fades, this row's moves, the weights follow.
func note(spec: BossSpec, a: BossAttack, how: StringName) -> void:
	if not on() or a.damage <= 0.0:
		return
	tally[how] = tally.get(how, 0) + 1
	if mind != null:
		return  # n43: the shared record scores the blow, the picker asks it
	for id: StringName in score:
		score[id] *= keep
	var was: float = score.get(a.id, 0.0)
	var by: float = deltas.get(how, 0.0)
	score[a.id] = clampf(was + by, -1.0, 1.0)
	for id: StringName in score:
		var row: BossAttack = spec.attacks.get(id)
		if row != null:
			if not _base.has(id):
				_base[id] = row.weight
			row.weight = _base[id] * factor(id)


## The pick-weight factor of row `id` now.
func factor(id: StringName) -> float:
	if mind != null:
		return mind.sees.id_k(id)
	var s: float = score.get(id, 0.0)
	return clampf(1.0 + k * s, least, most)


func write_state(out: StreamPeerBuffer) -> void:
	var ids: Array[StringName] = score.keys()
	ids.sort()
	for id: StringName in ids:
		out.put_float(score[id])
