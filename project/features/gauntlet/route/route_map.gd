class_name RouteMap
extends RefCounted
## The run's road, act by act. An act is the waves up to and including a boss wave: every column
## before the boss has one block per lane, one of each stake, in a shuffled order. From a lane
## Rivet reaches that lane and its neighbours, so he sees two or three ways on. Wave 1 and every
## boss are single blocks. An act is drawn whole from the run's seed and the act's number: looking
## ahead, or the choices made so far, never change it.

var table: RouteTable
var _seed: int
var _every: int
var _places: Array[StringName] = []
var _acts: Dictionary[int, Array] = {}


func _init(
	registry: RngRegistry, places: Array[StringName], every: int, p_table: RouteTable
) -> void:
	_seed = registry.stream(&"gauntlet_route").seed
	_places = places
	_every = maxi(2, every)
	table = p_table


@warning_ignore("integer_division")
func act_of(wave: int) -> int:
	return (wave - 1) / _every


func first_wave(act: int) -> int:
	return act * _every + 1


## Columns of an act (its waves).
func length() -> int:
	return _every


func column(wave: int) -> Array[RouteBlock]:
	var act: int = act_of(wave)
	if not _acts.has(act):
		_acts[act] = _draw_act(act)
	var out: Array[RouteBlock] = []
	var blocks: Array = _acts[act][wave - first_wave(act)]
	out.assign(blocks)
	return out


## The blocks of `wave` a player standing in `lane` can walk to (lane -1: he comes from a single
## block, every lane is open).
func reach(wave: int, lane: int) -> Array[RouteBlock]:
	var out: Array[RouteBlock] = []
	for block: RouteBlock in column(wave):
		if block.boss or lane < 0 or absi(block.lane - lane) <= 1:
			out.append(block)
	return out


## The loudest block in reach, as a plain fight that pays nothing: the wave before ran out of
## time and its neighbours chose for him.
func forced(wave: int, lane: int) -> RouteBlock:
	var worst: RouteBlock = null
	for block: RouteBlock in reach(wave, lane):
		if worst == null or block.risk() > worst.risk():
			worst = block
	var out: RouteBlock = RouteBlock.new()
	out.wave = wave
	out.lane = worst.lane
	out.stake = worst.stake
	out.crowd = worst.crowd
	out.goal = table.goal(RouteGoal.CLEAR)
	out.boss = worst.boss
	return out


func _draw_act(act: int) -> Array:
	var act_seed: int = RngRegistry.fnv1a32("%d:act:%d" % [_seed, act])
	var rng: RandomNumberGenerator = RngRegistry.new(act_seed).stream(&"gauntlet_route")
	var out: Array = []
	var places: Array[StringName] = []
	var goals: Array[StringName] = []
	for k: int in _every:
		var wave: int = first_wave(act) + k
		var blocks: Array[RouteBlock] = []
		places = _deal(places, rng)
		if k == _every - 1 or wave == 1:
			blocks.append(_single(wave, places[0]))
			places = [places[0]]
		else:
			blocks = RouteColumn.new(table, wave, rng).drawn(places, goals)
			goals = []
			for block: RouteBlock in blocks:
				goals.append(block.goal.id)
		out.append(blocks)
	return out


## Three places the column before did not use.
func _deal(before: Array[StringName], rng: RandomNumberGenerator) -> Array[StringName]:
	var pool: Array[StringName] = []
	for id: StringName in _places:
		if not before.has(id):
			pool.append(id)
	var out: Array[StringName] = []
	while out.size() < table.lanes and not pool.is_empty():
		out.append(pool.pop_at(rng.randi_range(0, pool.size() - 1)))
	return out


func _single(wave: int, place: StringName) -> RouteBlock:
	var block: RouteBlock = RouteBlock.new()
	block.wave = wave
	block.boss = wave % _every == 0
	block.place = place if block.boss else &""
	block.crowd = table.crowd(&"beat")
	block.goal = table.goal(&"clear")
	block.reward = table.rewards.get(&"second_card" if block.boss else &"scrap_small")
	return block
