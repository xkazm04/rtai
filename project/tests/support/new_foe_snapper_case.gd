extends GutTest
## n39 foes: the arena, the clock and the helpers the snapper's two test files share.

const ID: StringName = NewFoes.SNAPPER

var arena: CombatArena
var guard: PlayerGuard
var foe: Fighter
var row: NewFoeTable.Row = NewFoeTable.shipped().row(ID)
var now: int
## True: it is held on its spot with Rivet just past its strike's range and inside its watch
## (the watch reaches a little farther than the strike), so it only watches.
var watching: bool = false


func before_each() -> void:
	watching = false
	_open(false)


func _open(stance: bool) -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(22).stream(&"combat"))
	arena.duel = Duel.make(true, false) if stance else null
	var boxes: Array[Rect2] = []
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), boxes, null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	guard = PlayerGuard.new()
	arena.guard = guard
	DuelParry.arm(arena, guard)
	foe = arena.squad_ai.spawn_member(arena, Vector2.ZERO, ID)
	foe.pos = Vector2.ZERO
	foe.facing = Vector2.RIGHT
	arena.rivet.pos = Vector2(4.5, 0)
	arena.rivet.facing = Vector2.LEFT
	now = 0


func _tick(guard_up: bool = false) -> void:
	now += 1
	guard.step(guard_up, true)
	if watching:
		foe.pos = Vector2.ZERO
	arena.step(now)


## Rivet stands where it can only watch him: past lunge_max_m, inside watch_m.
func _watch_only() -> void:
	watching = true
	arena.rivet.pos = Vector2((row.num("lunge_max_m") + row.num("watch_m")) * 0.5, 0)


func _brain() -> SnapperBrain:
	return NewFoes.brain_for(arena, foe) as SnapperBrain


func _until(phase: int, limit: int = 600, guard_up: bool = false) -> void:
	for i: int in limit:
		_tick(guard_up)
		if _brain().phase == phase:
			return
	fail_test("never reached phase %d" % phase)


## A roll as the sim shows it to a foe: `ticks` he cannot be hurt, moving `step` a tick.
func _roll(ticks: int, step: Vector2) -> void:
	arena.rivet.exposed = false
	for i: int in ticks:
		arena.rivet.pos += step
		_tick()
	arena.rivet.exposed = true
