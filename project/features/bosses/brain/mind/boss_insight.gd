class_name BossInsight
extends RefCounted
## What BossMemory's counts say about the player (n43): his habitual answer, the side he leaves by,
## the beat he presses on, and which rows get through. A mixed player has no habit here.

var table: BossMindTable
var memory: BossMemory = BossMemory.new()


func _init(t: BossMindTable) -> void:
	table = t


## His habitual answer to a blow a parry takes, or &"".
func answer() -> StringName:
	return _habit(memory.answers, table.answer_floor)


## His habitual answer to a blow like `row`, or &"".
func answer_to(row: BossAttack) -> StringName:
	return _habit(memory.met(row), table.answer_floor)


## The side he leaves by, or &"" (never AWAY: nothing to cut off there).
func side() -> StringName:
	var id: StringName = _habit(memory.sides, table.side_floor)
	return id if id != BossMemory.AWAY else &""


## The chance he presses on the count of the tell, not on its release.
func on_count() -> float:
	return BossMemory.share(memory.beats, BossMemory.COUNT, 2.0)


## He rolls straight back: a blow held for him falls where he no longer is.
func retreats() -> bool:
	return _habit(memory.sides, table.side_floor) == BossMemory.AWAY


## How sure he may be of `id` in `group`, 0..1: a coin's toss (a half) is no read at all.
func sure(group: Dictionary[StringName, int], id: StringName) -> float:
	return clampf(BossMemory.share(group, id, 2.0) * 2.0 - 1.0, 0.0, 1.0)


## The same for the count. Whether Rivet presses on it only shows on a held beat, so he tries one
## now and then: `probe.x` while he has never seen it, `probe.y` once he has seen him wait.
func count_sure() -> float:
	var seen: bool = BossMemory.total(memory.beats) >= BossMemory.ONE / 2
	return maxf(sure(memory.beats, BossMemory.COUNT), table.probe.y if seen else table.probe.x)


## The picker's factor on `a`'s weight: what gets through comes back, what he beats comes less.
func row_k(a: BossAttack) -> float:
	return id_k(a.id)


func id_k(id: StringName) -> float:
	var r: float = memory.record(id)
	if r < 0.5:
		return lerpf(table.row_k.x, 1.0, r * 2.0)
	return lerpf(1.0, table.row_k.y, r * 2.0 - 1.0)


func _habit(group: Dictionary[StringName, int], least: float) -> StringName:
	if float(BossMemory.total(group)) < table.least * float(BossMemory.ONE) * 0.8:
		return &""  # four exchanges have faded to 3.4 by the time the fourth is in
	for id: StringName in group:
		if BossMemory.share(group, id, table.prior) >= least:
			return id
	return &""


## A finished exchange.
func learn(done: BossExchange) -> void:
	BossMemory.add(memory.met(done.row), done.answer(), table.keep)
	if done.answer() in [BossMemory.ROLL, BossMemory.STEP]:
		BossMemory.add(memory.sides, done.side(), table.keep)
	if done.beat() != &"":
		BossMemory.add(memory.beats, done.beat(), table.keep)
	memory.note_row(done.row.id, done.landed, table.keep)
