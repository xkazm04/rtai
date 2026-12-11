extends GutTest
## A punch does not push the giant across the yard (kronk.json weight.shoved_k, set by KronkHook
## under --boss-brain through FightShove.mass_k): a hit's shove moves him that share of what it
## moves any other boss; a fighter with no entry is shoved as the table says.

var arena: CombatArena
var boss: Fighter
var axis: Vector2 = Vector2(1.0, 0.0)


func before_each() -> void:
	LaunchArgs.parse([])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(1).stream(&"combat"))
	arena.areas = FightAreas.new()
	boss = Fighter.make(Fighter.Kind.BOSS, 9000, Vector2.ZERO, 400)
	arena.hostiles.append(boss)


func after_each() -> void:
	LaunchArgs.parse()


## Metres one pistol round moves the boss: after the first tick, and once it has settled.
func _pistol() -> Vector2:
	var shot: Shot = Shot.new()
	shot.spec = WeaponTable.shipped().weapon(&"pistol")
	shot.vel = axis * shot.spec.speed_mps
	shot.damage = 0.5
	arena.areas.land(arena, shot, boss, boss.pos)
	arena.areas.step(arena)
	arena.tick += 1
	var first: float = boss.pos.x
	for i: int in 60:
		arena.areas.step(arena)
		arena.tick += 1
	return Vector2(first, boss.pos.x)


func test_a_round_moves_him_shoved_k_of_a_boss() -> void:
	var free: Vector2 = _pistol()
	assert_gt(free.y, 0.0, "the table shoves a boss")
	boss.pos = Vector2.ZERO
	var k: float = KronkTuning.shipped().shoved_k
	arena.areas.shove.mass_k[boss.id] = k
	var giant: Vector2 = _pistol()
	assert_almost_eq(giant.x, free.x * k, 0.00001, "the first tick: k of the push")
	assert_gt(giant.y, 0.0, "a rock, not nothing")
	assert_lt(giant.y, free.y * k + 0.00001, "and no more than k of the whole travel")


func test_the_giant_is_shoved_a_tenth_or_so() -> void:
	assert_between(KronkTuning.shipped().shoved_k, 0.05, 0.2)
