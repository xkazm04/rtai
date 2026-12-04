extends GutTest
## --boss-pools (BossPools): told before it bites, a cap on the floor, always a way out, and the
## boss's own charge through a pool is the player's use for it. Numbers come from the live table.

const FLOOR: Rect2 = Rect2(-18, -13, 36, 26)
const AWAY: Vector2 = Vector2(14, 9)


class Spiller:
	extends BossMoves
	var now: Array[Vector2] = []

	func spills() -> Array[Vector2]:
		var out: Array[Vector2] = now
		now = []
		return out


var _arena: CombatArena
var _fight: BossFight
var _moves: Spiller
var _pools: BossPools
var _solids: Array[Rect2] = []


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	_arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	var spec: BossSpec = BossSpec.shipped(&"servo")
	_fight = BossFight.new(spec, RngRegistry.new(3).stream(spec.rng), AWAY)
	_fight.start()
	_moves = Spiller.new()
	_fight.moves = _moves
	_pools = BossPools.make(&"servo", FLOOR)
	_solids = []
	_arena.rivet.pos = Vector2.ZERO


func _run(ticks: int) -> void:
	for i: int in ticks:
		_pools.step(_arena, _fight, _solids, null)


func _spill(at: Vector2) -> void:
	_moves.now = [at]
	_run(1)


func test_off_by_default() -> void:
	assert_null(BossPools.from_flags(&"servo", FLOOR))
	assert_null(BossPools.make(&"king", FLOOR), "no row, no pools")


func test_told_before_it_bites_then_dries_up() -> void:
	var full: float = _arena.rivet.hp
	var t: BossPoolTuning = _pools.tuning
	_spill(Vector2.ZERO)
	_run(t.warn - 1)
	assert_eq(_arena.rivet.hp, full, "harmless while it is told")
	_run(t.grace + 2)
	assert_almost_eq(_arena.rivet.hp, full - t.bite, 0.001, "one bite after the grace")
	_arena.rivet.pos = Vector2(t.full_m + 0.1, 0.0)
	var hp: float = _arena.rivet.hp
	_run(t.live)
	assert_eq(_arena.rivet.hp, hp, "a foot past the drawn edge is safe at full size")
	_run(t.dry + 1)
	assert_eq(_pools.pools.size(), 0)


func test_a_roll_clears_it() -> void:
	_spill(Vector2.ZERO)
	_arena.rivet.exposed = false
	var hp: float = _arena.rivet.hp
	_run(_pools.tuning.warn + _pools.tuning.grace + 60)
	assert_eq(_arena.rivet.hp, hp)


func test_the_floor_is_never_covered_past_its_share() -> void:
	var rng: RandomNumberGenerator = RngRegistry.new(5).stream(&"t")
	for phase: int in 3:
		_fight.phase = phase
		for i: int in 300:
			var at: Vector2 = Vector2(rng.randf_range(-17, 17), rng.randf_range(-12, 12))
			_spill(at)
			assert_lte(_pools.covered(), _pools.tuning.cover(phase) + 0.0001)
	assert_gt(_pools.pools.size(), 1, "pools were made at all")


func test_a_cornered_player_always_has_a_way_out() -> void:
	_fight.phase = 2
	_arena.rivet.pos = Vector2(-17.4, -12.4)
	_spill(Vector2(-16.5, -11.5))
	var rng: RandomNumberGenerator = RngRegistry.new(9).stream(&"t")
	for i: int in 200:
		_spill(_arena.rivet.pos + Vector2(rng.randf_range(0, 8), rng.randf_range(0, 8)))
	var way: BossPoolWay = BossPoolWay.new(FLOOR, _solids, BossPools.BODY_M)
	for p: BossPool in _pools.pools:
		way.wet(p.pos, _pools.tuning.full_m + BossPools.BODY_M)
	assert_true(way.open(_arena.rivet.pos, _pools.tuning.exit_m, _pools.tuning.open_min))
	assert_gt(_pools.refused, 0, "the pools that would have closed it")


func test_a_pool_that_closes_the_only_gap_is_refused() -> void:
	_arena.rivet.pos = Vector2(-16, 0)
	_solids = [Rect2(-12, -13, 1, 11), Rect2(-12, 2, 1, 11)]  # a wall with one 4 m door
	_spill(Vector2(-11.5, 0))
	assert_eq(_pools.pools.size(), 0)
	_solids = []
	_spill(Vector2(-11.5, 0))
	assert_eq(_pools.pools.size(), 1, "the same spot on open floor is fine")


func test_his_charge_through_a_pool_shorts_him_and_spends_it() -> void:
	_spill(_fight.body.pos)
	_run(_pools.tuning.warn)
	var hp: float = _fight.body.hp
	_fight.attack = _fight.spec.attacks[&"scan_drop"]
	_fight.state = BossFight.State.ACTIVE
	_run(1)
	assert_eq(_pools.pools.size(), 1, "only a charge does it")
	_fight.attack = _fight.spec.attacks[&"rotor_dash"]
	_run(1)
	assert_eq(_pools.pools.size(), 0)
	assert_almost_eq(_fight.body.hp, hp - _pools.tuning.short_hp, 0.001)


func test_the_bot_walks_round_one() -> void:
	_spill(Vector2(3.0, 0.0))
	var move: Vector2 = _pools.steer(Vector2(1.0, 0.1), Vector2.RIGHT, 0.45)
	assert_lt(absf(move.x), 0.6, "turned along the edge")
	assert_gt(_pools.steer(Vector2(3.5, 0), Vector2.ZERO, 0.45).x, 0.9, "out of it")
