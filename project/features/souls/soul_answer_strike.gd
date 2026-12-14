class_name SoulAnswerStrike
extends RefCounted
## n39 ghosts: the four short strikes a soul answers a perfect defence with (SoulAnswer), each
## on the soul's own weapon id and kill kind so its own death plays. No boss is answered: a
## boss duel pays defence its own way (the bosses' lane).

## View: where the last strike struck from (Rivet, or the attacker for Tonnage's far stamp).
var last_at: Vector2 = Vector2.ZERO


## The body to answer: the one whose round or blow was slipped when known, else the nearest
## living exposed hostile (no boss) within reach with a clear line.
func attacker(ghosts: GhostPilot, from_id: int, reach_m: float) -> Fighter:
	var dump: TonnageDump = ghosts.deploy.dump
	var arena: CombatArena = dump.stage_now.arena
	var best: Fighter = null
	var best_d: float = INF
	for foe: Fighter in arena.hostiles:
		if not foe.alive() or not foe.exposed or ghosts.deploy.strike.is_boss(dump.stage_now, foe):
			continue
		var d: float = foe.pos.distance_to(arena.rivet.pos)
		if d > reach_m or not GhostDeploySpot.clear(dump.stage_now, arena.rivet.pos, foe.pos):
			continue
		if foe.id == from_id:
			return foe
		if d < best_d:
			best = foe
			best_d = d
	return best


## Strikes `foe` as `form`; returns where each struck body stood (m), the first one first.
func strike(
	ghosts: GhostPilot, form: StringName, foe: Fighter, tuning: SoulsN39
) -> PackedVector2Array:
	var dump: TonnageDump = ghosts.deploy.dump
	var arena: CombatArena = dump.stage_now.arena
	var attacks: GhostAttacks = ghosts.deploy.strike.attacks
	var at: Vector2 = arena.rivet.pos
	var dir: Vector2 = at.direction_to(foe.pos) if foe.pos != at else arena.rivet.facing
	var struck: PackedVector2Array = PackedVector2Array([foe.pos])
	var kills: int = arena.kills
	var stuns: int = 0
	dump.dread.watch(arena)
	match form:
		KerfStage.GHOST:
			var key: StringName = &"robot_damage" if foe.machine else &"human_damage"
			_hit(arena, foe, dir, attacks.num(form, key), &"deploy_kerf")
		OhmStage.GHOST:
			stuns = _ohm(arena, foe, attacks, struck)
		DentStage.GHOST:
			var row: GhostAttacks.DeployRow = attacks.deploy[form]
			_hit(arena, foe, dir, attacks.num(form, &"jab_damage"), &"deploy_dent")
			foe.pos = DentStage.push_out(dump.stage_now, foe.pos + dir * row.shove_m, foe.radius_m)
			DentLane.stagger(arena, foe, row.stagger_ticks)
		HaulerStage.GHOST:
			at = TonnageAnswerReach.centre(arena, foe, tuning.answer_ring_m)
			struck = _tonnage(dump, tuning, at)
	last_at = at
	ghosts.forms.bond.record(form, arena.kills - kills, stuns)
	var none: Array[Fighter] = []
	dump.dread.react(ghosts.deploy, at, none)
	return struck


## The bolt takes the attacker; its forks only hold the bodies round him (a machine shorts
## out, a human is held hold_ticks): an answer is one strike, not a discharge.
func _ohm(
	arena: CombatArena, foe: Fighter, attacks: GhostAttacks, struck: PackedVector2Array
) -> int:
	var hold: int = SoulsN39.shipped().answer_ohm_hold_ticks
	var reach: float = attacks.num(OhmStage.GHOST, &"fork_radius_m")
	var forks: int = int(attacks.num(OhmStage.GHOST, &"forks"))
	var stuns: int = int(SoulFoes.short(arena, foe, arena.tick))
	var dir: Vector2 = TonnageDump.push_dir(arena.rivet.pos, foe.pos, arena.rivet.facing)
	_hit(arena, foe, dir, attacks.num(OhmStage.GHOST, &"bolt_damage"), &"deploy_ohm")
	for other: Fighter in arena.hostiles:
		if struck.size() > forks:
			break
		if other == foe or not other.alive() or not other.exposed or other == arena.boss:
			continue
		if other.pos.distance_to(foe.pos) <= reach:
			@warning_ignore("return_value_discarded")
			struck.append(other.pos)
			if SoulFoes.short(arena, other, arena.tick):
				stuns += 1
			else:
				DentLane.stagger(arena, other, hold)
	return stuns


## Tonnage stamps at `at` (where Rivet stands; n40: on the attacker when Rivet's ring holds
## nobody): every body in the small ring is hit, shoved and held.
func _tonnage(dump: TonnageDump, tuning: SoulsN39, at: Vector2) -> PackedVector2Array:
	var arena: CombatArena = dump.stage_now.arena
	var struck: PackedVector2Array = PackedVector2Array()
	var rivet: Fighter = arena.rivet
	var away: Vector2 = rivet.facing if at == rivet.pos else rivet.pos.direction_to(at)
	for body: Fighter in TonnageDump.victims(arena.hostiles, at, tuning.answer_ring_m):
		if not body.exposed or body == arena.boss:
			continue
		@warning_ignore("return_value_discarded")
		struck.append(body.pos)
		var dir: Vector2 = TonnageDump.push_dir(at, body.pos, away)
		_hit(arena, body, dir, tuning.answer_ring_damage, &"stomp_wave")
		if body.alive():
			var to: Vector2 = body.pos + dir * tuning.answer_ring_push_m
			body.pos = DentStage.push_out(dump.stage_now, to, body.radius_m)
			DentLane.stagger(arena, body, tuning.answer_ring_stagger_ticks)
	return struck


func _hit(
	arena: CombatArena, foe: Fighter, dir: Vector2, damage: float, weapon: StringName
) -> void:
	arena.hit_dir = dir
	arena.hit_at = foe.pos - dir * foe.radius_m
	var kind: StringName = &"shot"
	if weapon == &"deploy_kerf":
		kind = KerfStage.KILL_KIND
	elif weapon == &"deploy_ohm":
		kind = OhmStage.KILL_KIND
	arena.damage(foe, damage, arena.rivet.id, weapon, kind)
