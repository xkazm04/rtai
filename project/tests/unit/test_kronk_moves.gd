extends GutTest
## Kronk's own moves (KronkMoves, KronkHalo, KronkHook): the boom drops the magnet anywhere in
## its reach and the body stays put, the halo's chunks stand between a far Rivet and Kronk,
## regrow (faster with cultists) and are spent by the hurl, and the pull drags Rivet in until
## he is in reach, a roll breaks it and solid cover stops it.

var _t: KronkTuning = KronkTuning.shipped()
var _fight: BossFight
var _moves: KronkMoves


func before_each() -> void:
	var spec: BossSpec = BossSpec.shipped(&"kronk")
	var reg: RngRegistry = RngRegistry.new(4)
	_fight = BossFight.new(spec, reg.stream(spec.rng), Vector2.ZERO)
	_fight.moves.bind(_fight, reg)
	_fight.start()
	_moves = _fight.moves as KronkMoves


func _tell(id: StringName, target: Vector2) -> void:
	_fight.begin(_fight.spec.attacks[id], target)
	@warning_ignore("return_value_discarded")
	_fight.step(1, target, 0.6)


func test_the_table_loads_clean() -> void:
	assert_eq(_t.errors, [] as Array[String])
	assert_gt(_t.reach_max_m, _t.reach_min_m)
	assert_true(_fight.spec.attacks.has(_t.pull_attack))
	assert_true(_fight.spec.attacks.has(_t.hurl_attack))
	for id: StringName in _t.reach_attacks:
		assert_eq(_fight.spec.attacks[id].shape, BossAttack.Shape.CIRCLE, "%s is a ring" % id)


func test_the_boom_drops_the_ring_on_rivet_inside_its_reach() -> void:
	var mid: float = (_t.reach_min_m + _t.reach_max_m) * 0.5
	_tell(&"magnet_slam", Vector2(mid, 0.0))
	assert_almost_eq(_fight.origin, Vector2(mid, 0.0), Vector2(0.01, 0.01))
	assert_true(_fight.locked, "the ring is fixed from the tell's first tick")
	var a: BossAttack = _fight.attack
	var dealt: float = 0.0
	for i: int in a.windup + a.active:
		dealt += _fight.step(2 + i, Vector2(mid, 0.0), 0.6)
	assert_eq(dealt, a.damage, "a Rivet who stays in the ring is hit once")
	assert_eq(_fight.body.pos, Vector2.ZERO, "the body never hops")


func test_the_ring_stops_at_the_end_of_the_boom_and_a_step_out_dodges() -> void:
	_tell(&"magnet_slam", Vector2(_t.reach_max_m + 8.0, 0.0))
	assert_almost_eq(_fight.origin.x, _t.reach_max_m, 0.01)
	_fight.state = BossFight.State.IDLE
	_tell(&"magnet_slam", Vector2(0.5, 0.0))
	assert_almost_eq(_fight.origin.x, _t.reach_min_m, 0.01, "never under his own feet")
	var a: BossAttack = _fight.attack
	var out: Vector2 = _fight.origin + Vector2(0.0, a.radius_m + 0.6 + 0.5)
	var dealt: float = 0.0
	for i: int in a.windup + a.active:
		dealt += _fight.step(2 + i, out, 0.6)
	assert_eq(dealt, 0.0)


func test_the_halo_rides_round_him_between_a_far_rivet_and_kronk() -> void:
	var h: KronkHalo = _moves.halo
	assert_eq(h.count(), _t.halo_count)
	for c: Fighter in h.list():
		assert_almost_eq(c.pos.distance_to(_fight.body.pos), _t.orbit_m, 0.001)
		assert_true(c.brain_owned and c.machine)
	var before: Vector2 = h.list()[0].pos
	h.step(_fight.body.pos)
	assert_ne(h.list()[0].pos, before, "it turns")
	assert_gt(_t.orbit_m, _fight.spec.radius_m + 2.4, "a dueller stands inside the ring")


func test_a_shot_chunk_regrows_and_cultists_feed_the_halo() -> void:
	var h: KronkHalo = _moves.halo
	h.list()[0].hp = 0.0
	h.step(Vector2.ZERO)
	assert_eq(h.count(), _t.halo_count - 1)
	assert_eq(h.shot, 1)
	for i: int in _t.regrow_ticks:
		h.step(Vector2.ZERO)
	assert_eq(h.count(), _t.halo_count, "one chunk back after regrow_s")
	var alone: int = h.regrow_ticks()
	h.cultists = 2
	assert_lt(h.regrow_ticks(), alone, "cultists make it regrow faster")
	assert_eq(h.want(), mini(_t.halo_count + 2 * _t.halo_per_cultist, _t.halo_max))


func test_the_hurl_spends_the_halo_and_waits_for_a_new_one() -> void:
	var h: KronkHalo = _moves.halo
	var hurl: BossAttack = _fight.spec.attacks[_t.hurl_attack]
	_tell(_t.hurl_attack, Vector2(15.0, 0.0))
	for i: int in hurl.windup + 1:
		@warning_ignore("return_value_discarded")
		_fight.step(2 + i, Vector2(15.0, 0.0), 0.6)
	assert_eq(h.count(), 0, "the whole ring is thrown")
	assert_eq(h.hurls, 1)
	var now: int = _fight.now()
	for i: int in _t.after_hurl_ticks - 10:
		@warning_ignore("return_value_discarded")
		_fight.step(now + 1 + i, Vector2(15.0, 0.0), 0.6)
		assert_gt(_fight.ready_at[_t.hurl_attack], _fight.now(), "no hurl without a halo")
	assert_eq(h.count(), 0, "nothing shields him for after_hurl_s")


func test_the_pull_drags_rivet_into_the_booms_reach() -> void:
	var rivet: Fighter = Fighter.make(Fighter.Kind.RIVET, 0, Vector2(18.0, 0.0), 100.0)
	_moves.grab()
	var ticks: int = 0
	while _moves.pull_left > 0 and ticks < 200:
		KronkHook.drag(_moves, _fight.body, rivet, null)
		ticks += 1
	var want: float = maxf(18.0 - _t.pull_mps * _t.pull_ticks * SimClock.TICK_DT, _t.pull_stop_m)
	assert_almost_eq(rivet.pos.x, want, 0.01)
	assert_lte(rivet.pos.x, _t.reach_max_m, "he lands inside the boom's reach")
	assert_lte(ticks, _t.pull_ticks + 1)
	assert_eq(_moves.pulls, 1)


func test_a_roll_breaks_the_grip_and_cover_stops_the_drag() -> void:
	var rivet: Fighter = Fighter.make(Fighter.Kind.RIVET, 0, Vector2(18.0, 0.0), 100.0)
	_moves.grab()
	KronkHook.drag(_moves, _fight.body, rivet, null)
	rivet.exposed = false
	var at: Vector2 = rivet.pos
	KronkHook.drag(_moves, _fight.body, rivet, null)
	assert_eq(_moves.pull_left, 0)
	assert_eq(_moves.pull_end, &"rolled")
	assert_eq(rivet.pos, at)
	rivet.exposed = true
	rivet.pos = Vector2(18.0, 0.0)
	var walls: ArenaWalls = ArenaWalls.new()
	walls.boxes.append(Rect2(Vector2(15.0, -2.0), Vector2(2.0, 4.0)))
	_moves.grab()
	for i: int in _t.pull_ticks:
		KronkHook.drag(_moves, _fight.body, rivet, walls)
	assert_eq(_moves.pull_end, &"cut")
	assert_gt(rivet.pos.x, 17.0, "the heap holds him")


func test_the_pull_and_the_hurl_wait_out_a_roll() -> void:
	for id: StringName in _t.lasting:
		before_each()
		var a: BossAttack = _fight.spec.attacks[id]
		var at: Vector2 = Vector2(minf(a.min_m + 6.0, a.max_m), 0.0)
		_tell(id, at)
		for i: int in a.windup - 1:
			@warning_ignore("return_value_discarded")
			_fight.step(2 + i, at, 0.6)
		assert_eq(_fight.state, BossFight.State.ACTIVE)
		_moves.rivet_open = false  # the roll's i-frames
		assert_eq(_fight.step(500, at, 0.6), 0.0, "%s does not spend itself on a roll" % id)
		assert_false(_fight.landed)
		_moves.rivet_open = true
		assert_eq(_fight.step(501, at, 0.6), a.damage, "%s lands as the roll ends" % id)
	var slam: BossAttack = _fight.spec.attacks[&"magnet_slam"]
	assert_false(slam.id in _t.lasting, "a roll goes through the slam")


func test_his_hook_runs_before_the_boss_hook() -> void:
	var order: Array[String] = []
	var t: DataTable = DataTable.open(
		"res://data/tables/arena_stations/bosses.json", "gtai.arena-station/1"
	)
	for row: Variant in t.array(t.raw, "stations"):
		var s: Dictionary = row
		order.append(str(s["id"]))
	assert_lt(order.find("kronk_fight"), order.find("boss_fight"))
	assert_gte(order.find("kronk_fight"), 0)


func test_the_heaps_are_solid_cover_round_the_arena_centre() -> void:
	assert_eq(_moves.solids().size(), _t.heaps.size())
	assert_gt(_moves.solids().size(), 0)
	var origin: Vector2 = -_fight.spec.arena.boss_at
	assert_eq(_moves.solids()[0].position, _t.heaps[0].position + origin)
	assert_eq(KronkBodyView.column(Vector2.DOWN), 0, "toward the camera: the sheet's front")
	assert_eq(KronkBodyView.column(Vector2.UP), KronkBodyView.COLS - 1)


func test_the_fight_is_deterministic() -> void:
	var hashes: Array[PackedByteArray] = []
	for run: int in 2:
		before_each()
		var out: StreamPeerBuffer = StreamPeerBuffer.new()
		for i: int in 600:
			@warning_ignore("return_value_discarded")
			_fight.step(i, Vector2(9.0 + sin(i * 0.05) * 6.0, 2.0), 0.6)
		_fight.write_state(out)
		hashes.append(out.data_array)
	assert_eq(hashes[0], hashes[1])
