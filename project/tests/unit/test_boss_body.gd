extends GutTest
## n38 core: one push-share mechanism (BossBody, data/tables/boss_body.json -> Fighter.shove_k,
## read by FightShove, HitLink and Rivet's melee shove) and the boss camera's drawn height.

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


func test_the_table_loads_clean() -> void:
	var t: DataTable = DataTable.open(BossBody.PATH, BossBody.SCHEMA)
	assert_true(t.ok(), ", ".join(t.errors()))
	var b: BossBody = BossBody.from_table(t)
	assert_true(b.rows.has(&"king") and b.rows.has(&"kronk"))


func test_todays_values_are_kept() -> void:
	var b: BossBody = BossBody.shipped()
	assert_almost_eq(b.shove_k(&"king", &"on_foot"), 0.35, 0.0001, "King on foot (n37)")
	assert_almost_eq(b.shove_k(&"king", &"court"), 0.35, 0.0001, "on foot from the court")
	assert_eq(b.shove_k(&"king", &"procession"), 0.0, "a blade does not move the throne-car")
	assert_almost_eq(b.shove_k(&"kronk", &"yard"), 0.12, 0.0001, "Kronk (n37)")
	assert_eq(b.shove_k(&"torque", &"cold"), 1.0, "Rivet's size: all of it")
	assert_eq(b.shove_k(&"nobody", &""), 1.0, "no line: all of it")


func test_every_boss_bigger_than_rivet_takes_less() -> void:
	var rivet_r: float = CombatTuning.shipped().rivet["radius_m"]
	var b: BossBody = BossBody.shipped()
	for id: StringName in [&"king", &"kronk", &"krump", &"servo"]:
		var spec: BossSpec = BossSpec.shipped(id)
		assert_gt(spec.radius_m, rivet_r)
		assert_lt(b.shove_k(id, spec.phases[spec.phases.size() - 2].id), 0.5, String(id))


func test_the_general_out_of_his_suit_is_shoved_as_rivet() -> void:
	var b: BossBody = BossBody.shipped()
	assert_lt(b.shove_k(&"krump", &"parade"), 1.0)
	assert_eq(b.shove_k(&"krump", &"last_stand"), 1.0)
	assert_lt(b.drawn_h_m(&"krump", &"last_stand", 4.0), b.drawn_h_m(&"krump", &"parade", 4.0))


func test_apply_sets_the_phase_share_on_the_body() -> void:
	var spec: BossSpec = BossSpec.shipped(&"king")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2(10, 4))
	assert_eq(f.body.shove_k, 1.0, "every body takes the whole shove unless it says otherwise")
	f.phase = 0
	BossBody.apply(f)
	assert_eq(f.body.shove_k, 0.0)
	f.phase = 2
	BossBody.apply(f)
	assert_almost_eq(f.body.shove_k, 0.35, 0.0001)


func test_a_round_moves_him_his_share() -> void:
	var free: Vector2 = _pistol()
	assert_gt(free.y, 0.0, "the table shoves a boss")
	boss.pos = Vector2.ZERO
	var k: float = BossBody.shipped().shove_k(&"kronk", &"yard")
	boss.shove_k = k
	var giant: Vector2 = _pistol()
	assert_almost_eq(giant.x, free.x * k, 0.00001, "the first tick: k of the push")
	assert_gt(giant.y, 0.0, "a rock, not nothing")
	assert_lt(giant.y, free.y * k + 0.00001, "and no more than k of the whole travel")


func test_drawn_height_defaults_and_kronk() -> void:
	var b: BossBody = BossBody.shipped()
	assert_eq(b.drawn_h_m(&"nobody", &"", BossCam.BOSS_TOP_M), BossCam.BOSS_TOP_M)
	assert_eq(b.drawn_h_m(&"king", &"procession", 1.0), BossCam.BOSS_TOP_M, "King's frame as n37")
	assert_almost_eq(b.drawn_h_m(&"kronk", &"yard", 1.0), 8.0, 0.0001)


func test_a_tall_boss_keeps_his_top_over_the_ground_margin() -> void:
	var saved: ViewMode = ViewMode._shared
	ViewMode._shared = ViewMode.of("tilt")
	var half: Vector2 = Vector2(10.0, 5.6)  # 720 px at 64 px/m
	var bands: Vector2 = Vector2(0.8, 2.8)
	var lift_m: float = -ViewMode._shared.lift_px(8.0).y / SimConst.PX_PER_M
	var lo: float = BossCam.BOSS_MARGIN_M - half.y + bands.y
	var hi: float = -lift_m - BossCam.TOP_MARGIN_M + half.y - bands.x
	assert_gt(lo, hi, "8 m does not fit 11.2 m of screen with both margins")
	var y: float = BossCam.hold_top(Vector2(0.0, 0.5), half, Vector2.ZERO, bands, 8.0)
	var floor_y: float = BossCam.FEET_MIN_M - half.y
	assert_almost_eq(y, maxf(hi, floor_y), 0.0001, "the top wins down to FEET_MIN_M of screen")
	var old: float = BossCam.hold_top(Vector2(0.0, 0.5), half, Vector2.ZERO, bands)
	assert_gte(old, lo - 0.0001, "the default height keeps the 3 m ground margin")
	ViewMode._shared = saved


func test_under_the_brain_a_short_stun_does_not_daze() -> void:
	var spec: BossSpec = BossSpec.shipped(&"torque")
	var f: BossFight = BossFight.new(spec, RngRegistry.new(5).stream(spec.rng), Vector2.ZERO)
	var short: int = BossAttack.ticks(0.4) - 1
	assert_false(BossBody.shrugs(f, short), "flag off: every stun dazes, as before")
	f.brain = BossBrain.new(f, RngRegistry.new(5).stream(&"t"))
	assert_true(BossBody.shrugs(f, short), "a round's flinch does not stop his tell")
	assert_false(BossBody.shrugs(f, BossAttack.ticks(0.4)), "Ohm's bolt still does")
