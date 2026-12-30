class_name BossFloor
extends RefCounted
## The stage's floor made the boss's: other stations' bodies leave it, its own waves never start,
## and the arena record's vehicles park on it. Called by BossHook once each.

## Half a parked van with a little room, and how far (in 0.5 m steps) a car moves for one.
const CAR_HALF: Vector2 = Vector2(3.0, 1.4)
const SHIFT_STEPS: int = 16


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


## Once, before anybody reads the record: each parked car's own place on this floor. The drawn car,
## Torque's solid boxes (TorqueLot) and the room's lamps (BossRoom) all take it from the record.
static func settle(stage: ArenaStage, a: BossSpec.Arena, origin: Vector2) -> void:
	for pk: BossSpec.Parked in a.parked:
		pk.at = clear_of(stage.walls, origin + pk.at, pk.head) - origin


## n45 (--free-spot-n45): `at`, or the nearest place along `head` where a parked car stands in none
## of the floor's boxes (another fight's planters share the boulevard with Kronk's yard).
static func clear_of(walls: ArenaWalls, at: Vector2, head: Vector2) -> Vector2:
	if walls == null or not LaunchArgs.on("--free-spot-n45"):
		return at
	var half: Vector2 = (head * CAR_HALF.x).abs() + (head.orthogonal() * CAR_HALF.y).abs()
	for k: int in 2 * SHIFT_STEPS + 1:
		@warning_ignore("integer_division")
		var to: Vector2 = at + head * (0.5 * ((k + 1) / 2) * (1 - 2 * (k % 2)))
		var body: Rect2 = Rect2(to - half, half * 2.0)
		if not walls.boxes.any(func(b: Rect2) -> bool: return b.intersects(body)):
			return to
	return at
