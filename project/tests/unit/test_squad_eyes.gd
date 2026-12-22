extends GutTest
## n43 --hunters-n43: what a member of the squad notices. The street of the turtle bot's seed 43104:
## a building's wall, a crate 1 m in front of it, and Rivet squeezed into the strip between them.

const WALL: Rect2 = Rect2(-14, -7, 28, 1)
const CRATE: Rect2 = Rect2(-2, -5, 4, 2)
const IN_THE_STRIP: Vector2 = Vector2(-0.5, -5.6)
const KINDS: Array[StringName] = [
	&"patrol_cop",
	&"riot_cop",
	&"swat",
	&"robot_thug",
	&"robot_gunner",
	&"contractor",
	&"rocket_trooper",
	&"sentry_turret",
	&"shield_robot",
	&"war_machine",
	&"pouncer",
	&"winch",
	&"lobber",
	&"snapper"
]
const ON: PackedStringArray = ["--n42=on", "--n41=on", "--n40=on", "--n39=on", "--hunters-n43=on"]


func before_each() -> void:
	LaunchArgs.parse(ON)


func after_each() -> void:
	LaunchArgs.parse()


func _arena(boxes: Array[Rect2]) -> CombatArena:
	var rng: RandomNumberGenerator = RngRegistry.new(12).stream(&"combat")
	var arena: CombatArena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -20, 60, 40), boxes, null, 0.45)
	arena.walls = ArenaWalls.new()
	arena.walls.boxes.assign(boxes)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	arena.squad_ai.pit.bounds = Rect2(-28, -5.55, 56, 11.1)
	arena.rivet.hp = 10000
	arena.rivet.max_hp = 10000
	return arena


## Ticks since anybody saw Rivet, after a second of `kind` standing at `foe_at`.
func _blind(boxes: Array[Rect2], rivet_at: Vector2, foe_at: Vector2, kind: StringName) -> int:
	var arena: CombatArena = _arena(boxes)
	var foe: Fighter = arena.squad_ai.spawn_member(arena, foe_at, kind)
	for tick: int in range(1, 61):
		arena.rivet.pos = rivet_at
		foe.pos = foe_at
		arena.step(tick)
	return SquadMemory.of(arena.squad_ai.pit).blind


func test_a_man_in_the_same_strip_sees_him() -> void:
	for kind: StringName in KINDS:
		var blind: int = _blind([WALL, CRATE], IN_THE_STRIP, Vector2(0.9, -5.6), kind)
		assert_eq(blind, 0, "%s, 1.4 m away with nothing between them" % kind)


func test_a_man_down_the_wall_sees_him() -> void:
	var blind: int = _blind([WALL, CRATE], IN_THE_STRIP, Vector2(9, -5.6), &"patrol_cop")
	assert_eq(blind, 0, "ten metres along the wall, clear air")


func test_the_crate_still_hides_him() -> void:
	for kind: StringName in KINDS:
		var blind: int = _blind([WALL, CRATE], IN_THE_STRIP, Vector2(-0.5, -2.4), kind)
		assert_gt(blind, 50, "%s, 3.2 m away on the other side of the crate" % kind)


func test_a_parked_car_still_hides_him() -> void:
	var car: Rect2 = Rect2(-GauntletCars.FOOT * 0.5, GauntletCars.FOOT)
	var near: Vector2 = Vector2(0, car.position.y - 0.7)
	for kind: StringName in KINDS:
		assert_gt(_blind([car], near, Vector2(0, car.end.y + 3.0), kind), 50, String(kind))
