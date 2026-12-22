class_name RouteRoster
extends RefCounted
## Who stands on a route block: the composer's own budget, costs and unlocks, scaled and weighted
## by the block's crowd. A goal puts its people first (the caller, the guns), so the first group
## always holds them. A boss wave is the composer's own.

const GUN: StringName = &"sentry_turret"
## Who makes the call: always a patrol officer, so he looks the same in every wave.
const CALLER: StringName = &"patrol_cop"
## New kinds one crowd may field (NewFoeWaves meets them two at a time, too).
const PACK: int = 2
const PACK_LATE: int = 4
const PACK_LATE_FROM: int = 8


static func compose(composer: GauntletComposer, block: RouteBlock) -> Array[StringName]:
	var wave: int = block.wave
	if block.boss:
		return composer.compose(wave)
	var budget: int = roundi(composer.budget(wave) * block.crowd.budget_k)
	var first: Array[StringName] = []
	for i: int in block.goal.guns:
		first.append(GUN)
	if block.goal.id == RouteGoal.CALLER:
		first.append(CALLER)
	for id: StringName in first:
		budget -= composer.price(id)
	var skip: Array[StringName] = []
	if block.goal.group > 0:
		skip.append(GUN)  # an emplaced gun cannot walk in with a late group
	var salt: String = "%s:%s:%d" % [block.crowd.id, block.goal.id, block.lane]
	var crowd: Array[StringName] = composer.fill(wave, budget, _weights(block), skip, salt)
	if block.crowd.weights.is_empty():
		crowd = NewFoeWaves.mix(crowd, wave)
	else:
		crowd = _capped(crowd, wave)
	first.append_array(crowd)
	return first


## Those who stand there when Rivet walks in: what a card counts. The rest come later.
static func at_first(block: RouteBlock, roster: Array[StringName]) -> Array[StringName]:
	if block.boss or block.goal.group == 0:
		return roster
	var from: int = 1 if block.goal.id == RouteGoal.CALLER else 0  # he is not there yet
	return roster.slice(from, from + RouteGoal.new(block).first_group(roster.size()))


static func _weights(block: RouteBlock) -> Dictionary[StringName, int]:
	var out: Dictionary[StringName, int] = {}
	for id: StringName in block.crowd.weights:
		if NewFoes.on() or not NewFoes.is_kind(id):
			out[id] = block.crowd.weights[id]
	return out


static func _capped(crowd: Array[StringName], wave: int) -> Array[StringName]:
	var left: int = PACK_LATE if wave >= PACK_LATE_FROM else PACK
	for i: int in crowd.size():
		if NewFoes.is_kind(crowd[i]):
			left -= 1
			if left < 0:
				crowd[i] = NewFoeWaves.GUN_KIND
	return crowd
