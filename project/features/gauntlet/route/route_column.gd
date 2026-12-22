class_name RouteColumn
extends RefCounted
## One column of the map being drawn: a block per lane, one of each stake in a shuffled order. No
## goal stands in it twice, and no lane asks what it asked one column earlier, as long as the
## table has something else to offer at that wave.

## Draws tried before a column that repeats a goal is taken.
const TRIES: int = 24

var _table: RouteTable
var _wave: int
var _rng: RandomNumberGenerator


func _init(table: RouteTable, wave: int, rng: RandomNumberGenerator) -> void:
	_table = table
	_wave = wave
	_rng = rng


func drawn(places: Array[StringName], before: Array[StringName]) -> Array[RouteBlock]:
	var best: Array[RouteBlock] = []
	var least: int = 1 << 20
	for go: int in TRIES:
		var out: Array[RouteBlock] = _once(places)
		var repeats: int = _repeats(out, before)
		if repeats < least:
			least = repeats
			best = out
		if repeats == 0:
			break
	return best


func _once(places: Array[StringName]) -> Array[RouteBlock]:
	var stakes: Array[RouteTable.Stake] = _table.stakes.duplicate()
	var out: Array[RouteBlock] = []
	for lane: int in _table.lanes:
		var stake: RouteTable.Stake = stakes.pop_at(_rng.randi_range(0, stakes.size() - 1))
		var block: RouteBlock = _pick(stake)
		block.lane = lane
		block.place = places[lane]
		var pay: int = _rng.randi_range(0, stake.rewards.size() - 1)
		block.reward = _table.rewards[stake.rewards[pay]]
		out.append(block)
	return out


## A goal twice in the column counts more than a lane that repeats itself.
static func _repeats(blocks: Array[RouteBlock], before: Array[StringName]) -> int:
	var seen: Array[StringName] = []
	var out: int = 0
	for block: RouteBlock in blocks:
		if seen.has(block.goal.id):
			out += 4
		if block.lane < before.size() and before[block.lane] == block.goal.id:
			out += 1
		seen.append(block.goal.id)
	return out


## The goal first, each as likely as the next, then a crowd that brings it into the stake.
func _pick(stake: RouteTable.Stake) -> RouteBlock:
	var goals: Array[RouteTable.Goal] = []
	for goal: RouteTable.Goal in _table.goals:
		if not _crowds(goal, stake).is_empty():
			goals.append(goal)
	var block: RouteBlock = RouteBlock.new()
	block.wave = _wave
	block.stake = stake.id
	block.goal = goals[_rng.randi_range(0, goals.size() - 1)]
	var crowds: Array[RouteTable.Crowd] = _crowds(block.goal, stake)
	block.crowd = crowds[_rng.randi_range(0, crowds.size() - 1)]
	return block


func _crowds(goal: RouteTable.Goal, stake: RouteTable.Stake) -> Array[RouteTable.Crowd]:
	var out: Array[RouteTable.Crowd] = []
	for crowd: RouteTable.Crowd in _table.crowds:
		var risk: int = goal.risk + crowd.risk
		var known: bool = _wave >= maxi(goal.from_wave, crowd.from_wave)
		if known and risk >= stake.risk_min and risk <= stake.risk_max:
			out.append(crowd)
	return out
