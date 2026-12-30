class_name GauntletLiveWave
extends RefCounted
## A roster stays in composition order. Its measurement interval starts at the first spawn
## and ends after the last member falls, even when another wave has joined the fight.

var start_tick: int = -1
var row: Dictionary
var members: Array[Fighter] = []
var stats: GauntletWaveStats = GauntletWaveStats.new()
var spawn_point: Callable
var spacing_ticks: int = 0
## --gauntlet-boss: mounts the real boss a roster names (null = every kind is a squad member).
var bosses: GauntletBoss = null
var rng: RngRegistry = null
## n45 --walk-in-n45: puts every arrival outside the picture (null = off).
var walk_in: SquadWalkIn = null
## The boss fight this wave mounted (its numbers go into the wave's row as `boss`).
var boss_hook: BossHook = null
var _roster: Array[StringName]
var _next_spawn_tick: int = 0
var _delayed: int
var _counts: Dictionary[StringName, int] = {&"hits": 0, &"hits_melee": 0, &"hits_gun": 0}


func _init(roster: Array[StringName], slots: int) -> void:
	_roster = roster
	_delayed = maxi(0, roster.size() - slots)


## wk 02 CL-09: the composed roster (every member's kind, in order).
func kinds() -> Array[StringName]:
	return _roster


func remaining() -> int:
	return _roster.size() - members.size()


func cleared() -> bool:
	if remaining() > 0:
		return false
	for foe: Fighter in members:
		if foe.alive():
			return false
	return true


func seconds(tick: int) -> float:
	return (tick - start_tick) * SimClock.TICK_DT


func spawn(
	stage: ArenaStage, block: GauntletSegment, slots: int, tick: int, run: GauntletRun
) -> int:
	var count: int = mini(remaining(), slots)
	if count == 0 or tick < _next_spawn_tick:
		return 0
	if spacing_ticks > 0:
		count = 1
		_next_spawn_tick = tick + spacing_ticks
	if start_tick < 0:
		start_tick = tick
		run.begin_wave({})
		row = run.waves[-1]
		row["spawn_delayed"] = _delayed
		stats.begin(stage)
	var enemies: Dictionary = row["enemies"]
	for i: int in range(members.size(), members.size() + count):
		var at: Vector2
		if spawn_point.is_valid():
			at = spawn_point.call(i)
		else:
			at = block.spawns[i % block.spawns.size()]
		var foe: Fighter = _foe(stage, block, i, at)
		members.append(foe)
		var id: String = String(foe.archetype)
		var previous: int = enemies.get(id, 0)
		enemies[id] = previous + 1
	return count


func _foe(stage: ArenaStage, block: GauntletSegment, i: int, at: Vector2) -> Fighter:
	if bosses != null and GauntletBoss.is_boss(_roster[i]):
		boss_hook = bosses.mount(stage, rng, _roster[i])
		return boss_hook.fight.body
	var foe: Fighter = stage.arena.squad_ai.spawn_member(stage.arena, at, _roster[i])
	# Reused anchors keep the arena spawner's seeded spread, constrained to this block.
	var offset: Vector2 = (
		(foe.pos - at).limit_length(1.2)
		if not spawn_point.is_valid() and i >= block.spawns.size()
		else Vector2.ZERO
	)
	foe.pos = stage.walls.push_out(at + offset, foe.radius_m)
	var settle: BodySettle = stage.arena.settle
	if settle != null:  # n43 hunt: never behind a prop on the kerb
		foe.pos = settle.entry(at + offset, foe.radius_m, stage.walls)
	if walk_in != null:
		var shared: bool = not spawn_point.is_valid() and block.spawns.has(at)
		walk_in.enter(foe, at, stage.arena, _free.bind(stage, foe.radius_m), shared)
	return foe


func _free(at: Vector2, stage: ArenaStage, radius: float) -> Vector2:
	var settle: BodySettle = stage.arena.settle
	if settle != null:
		return settle.entry(at, radius, stage.walls)
	return stage.walls.push_out(at, radius)


## The boss fight's numbers: its hp left, seconds to the kill (-1 = not downed), what it dealt.
func _boss_row() -> Dictionary:
	var down: int = boss_hook.defeated_tick
	var closest: float = boss_hook.rivet_hp_min if boss_hook.rivet_hp_min < INF else -1.0
	return {
		"id": String(boss_hook.fight.spec.id),
		"hp_frac": snappedf(boss_hook.fight.hp_frac(), 0.001),
		"downed_s": snappedf(seconds(down), 0.01) if down >= 0 else -1.0,
		"dealt": snappedf(boss_hook.dealt, 0.1),
		"rivet_hp_min": snappedf(closest, 0.1),
	}


func contact(victim: Fighter, counter: StringName) -> void:
	if members.has(victim):
		_counts[counter] += 1


func finish(stage: ArenaStage, pilot: GauntletPilot, tick: int, was_cleared: bool) -> void:
	stats.finish(stage, row)
	if boss_hook != null:  # the boss hook's hits land after the stage's own damage sample
		row["damage_taken"] += boss_hook.dealt
	stats.collect_pilot(pilot, row)
	if boss_hook != null:
		row["boss"] = _boss_row()
	row.merge(_counts)
	if was_cleared:
		row["seconds"] = seconds(tick)
