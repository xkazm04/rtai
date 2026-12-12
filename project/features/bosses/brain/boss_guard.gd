class_name BossGuard
extends RefCounted
## --boss-brain: a boss's blow meets Rivet's raised guard (today it ignores it: `boss_<attack>`
## is no enemies.json melee row). A `blockable` blow into the guard, facing the boss, costs chip
## damage and drains the meter; a heavy blow that is not blockable breaks the guard and lands in
## full. BossHook asks this after BossStance.meet, so a timed parry keeps priority.


## The hp `hit` still costs Rivet. Late hits (parcels, coins) are not blows and come through.
static func meet(arena: CombatArena, fight: BossFight, attack: BossAttack, hit: float) -> float:
	var brain: BossBrain = fight.brain
	if brain == null or hit <= 0.0:
		return hit
	if brain.finish.active():  # a finisher: Rivet cannot be hurt
		return 0.0
	if attack == null or hit <= fight.late_hit or not arena.rivet.exposed:
		return hit
	var g: PlayerGuard = arena.guard
	if g == null or not g.faces(arena.rivet, fight.body.pos):
		return hit
	var blow: float = hit - fight.late_hit
	if attack.blockable:
		g.strain(drain(attack, brain.table), true)
		brain.blocked += 1
		if brain.defence != null and not g.broken():
			brain.defence.lower(fight)
		return fight.late_hit + blow * brain.table.chip_k
	if attack.tier == &"heavy":
		g.strain(g.tuning.meter_max * g.meter_k, false)
		brain.guard_breaks += 1
	return hit


## The guard meter a blocked `attack` drains: its guard_drain, else from its damage.
static func drain(attack: BossAttack, table: BossBrainTable) -> float:
	if attack.guard_drain >= 0.0:
		return attack.guard_drain
	return attack.damage * table.drain_per_hp
