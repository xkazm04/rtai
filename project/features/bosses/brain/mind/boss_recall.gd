class_name BossRecall
extends RefCounted
## What a boss says to a Rivet who comes back after a death or a retry (n43), and keeps: only a
## habit he has clearly seen, and then his first blow that can answer it does (BossMind). Not sure:
## he says nothing and nothing is forced. A Rivet who has changed by then releases him.

## The line of each answer (Loc keys).
const LINES: Dictionary[StringName, StringName] = {
	BossBet.CUT: &"BOSS_MIND__SAME_WAY", BossBet.HOLD: &"BOSS_MIND__SAME_BEAT"
}
## How sure a read must be (BossInsight.sure, evidence only: a probe is no memory).
const SURE: float = 0.4

## The answer he owes, or BossBet.NONE.
var owed: StringName = BossBet.NONE
## The line said last, and how many were said, kept and released (the view, the telemetry).
var line: StringName = &""
var said: int = 0
var kept: int = 0
var released: int = 0


## Rivet is back.
func greet(sees: BossInsight) -> void:
	owed = _known(sees)
	if owed != BossBet.NONE:
		line = LINES[owed]
		said += 1


## A tell begins: he owes nothing to a habit that is gone.
func review(sees: BossInsight) -> void:
	if owed != BossBet.NONE and _known(sees) != owed:
		owed = BossBet.NONE
		released += 1


func keep() -> void:
	kept += int(owed != BossBet.NONE)
	owed = BossBet.NONE


func code() -> int:
	return int(owed == BossBet.CUT) | int(owed == BossBet.HOLD) << 1


func _known(sees: BossInsight) -> StringName:
	var by: StringName = sees.side()
	var does: StringName = sees.answer()
	if does == BossMemory.ROLL or does == BossMemory.STEP:
		if by != &"":
			return BossBet.CUT if sees.sure(sees.memory.sides, by) > SURE else BossBet.NONE
	var presses: bool = does == BossMemory.PARRY or does == BossMemory.ROLL and not sees.retreats()
	if presses and sees.sure(sees.memory.beats, BossMemory.COUNT) > SURE:
		return BossBet.HOLD
	return BossBet.NONE
