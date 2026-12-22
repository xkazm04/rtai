class_name BossMindLog
extends RefCounted
## BossMind's book-keeping for the telemetry: bets placed and lost by kind, and one line an exchange
## [tick, row, bet, answer, side, beat, through, lost]. No sim code reads it.

const LOG_MOST: int = 400

var placed: Dictionary[StringName, int] = {}
var lost: Dictionary[StringName, int] = {}
var lines: Array[Array] = []


func place(kind: StringName) -> void:
	placed[kind] = (placed[kind] if placed.has(kind) else 0) + 1


func judge(tick: int, x: BossExchange, bet: StringName, through: bool, was_lost: bool) -> void:
	if was_lost:
		lost[bet] = (lost[bet] if lost.has(bet) else 0) + 1
	if lines.size() < LOG_MOST:
		lines.append([tick, x.row.id, bet, x.answer(), x.side(), x.beat(), through, was_lost])


func bets() -> int:
	var n: int = 0
	for kind: StringName in placed:
		n += placed[kind]
	return n


func telemetry(sees: BossInsight) -> Dictionary:
	return {
		"placed": placed.duplicate(),
		"lost": lost.duplicate(),
		"answer": sees.answer(),
		"side": sees.side(),
		"on_count": snappedf(sees.on_count(), 0.01),
		"memory": sees.memory.pack(),
		"log": lines,
	}
