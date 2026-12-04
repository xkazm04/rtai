class_name BossFloor
extends RefCounted
## The stage's floor made the boss's: other stations' bodies leave it, its own waves never start,
## and the arena record's vehicles park on it. Called by BossHook once each.


## The stations' dummies leave and the pit's own waves never start.
static func clear(stage: ArenaStage) -> void:
	for t: ArenaTargets.Target in stage.targets.targets:
		stage.arena.hostiles.erase(t.fighter)
	stage.pit.zone = Rect2()
	for a: ArenaPlan.Area in stage.plan.areas:  # the dev stencils sat under the boss bar's band
		a.stenciled = false


## rivet-arsenal's claw cops (real guards that walk at Rivet and respawn) leave the boss floor:
## out of the hostiles, nothing steps, draws or hits them (their hook still ticks, harmlessly).
static func clear_claw_cops(stage: ArenaStage) -> void:
	for h: ArenaHook in stage.hooks:
		if h is ArenaClawCops:
			for f: Fighter in (h as ArenaClawCops).cops:
				stage.arena.hostiles.erase(f)


## The arena record's parked vehicles into the stage's car service (Dent seizes them).
static func park(stage: ArenaStage, a: BossSpec.Arena, origin: Vector2) -> void:
	if stage.vehicles == null:
		return
	for pk: BossSpec.Parked in a.parked:
		@warning_ignore("return_value_discarded")
		stage.vehicles.spawn_parked(pk.kind, origin + pk.at, pk.head, pk.art)
