class_name StanceTally
extends RefCounted
## What the stance experiment did so far: the cues of the views (signals) and a batch's numbers.
## A chain is finishers that follow each other within the table's chain_ticks. Not hashed.

signal parried(foe: Fighter)
signal broke(foe: Fighter)
signal finished(foe: Fighter, at: Vector2)
## n44: a thrown body met `foe`, flying along `line`.
signal knocked(foe: Fighter, line: Vector2)

var parries: int = 0
var breaks: int = 0
var finishers: int = 0
var chain: int = 0
var best_chain: int = 0
## The last finisher: when, where, and whom (views: the ring, the chain count).
var finish_tick: int = -1000000
var _parried_id: int = -1
var _parried_tick: int = -1


## True when `foe_id`'s blow was parried on `tick`.
func parried_now(foe_id: int, tick: int) -> bool:
	return _parried_id == foe_id and _parried_tick == tick


func note_parry(foe: Fighter, tick: int) -> void:
	parries += 1
	_parried_id = foe.id
	_parried_tick = tick
	parried.emit(foe)


func note_break(foe: Fighter) -> void:
	breaks += 1
	broke.emit(foe)


func note_finish(foe: Fighter, tick: int, window: int) -> void:
	finishers += 1
	chain = chain + 1 if tick - finish_tick <= window else 1
	best_chain = maxi(best_chain, chain)
	finish_tick = tick
	finished.emit(foe, foe.pos)


func row() -> Dictionary:
	return {
		"parries": parries,
		"breaks": breaks,
		"finishers": finishers,
		"best_chain": best_chain,
	}
