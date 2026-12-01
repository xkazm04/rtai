extends GutTest
## n35 coverage V3: the sentry's scan and the war machine's siege signatures.

const PHASE := FoeTurret.Phase

var arena: CombatArena
var squad: ArenaSquad
var now: int = 0


func _arena(sig: String) -> void:
	LaunchArgs.parse(["--foe-sig=" + sig])
	var rng: RandomNumberGenerator = RngRegistry.new(22).stream(&"combat")
	arena = CombatArena.new(CombatTuning.shipped(), Events, rng)
	arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	squad = ArenaSquad.new(arena.guard_map)
	arena.squad_ai = squad
	now = 0


func after_each() -> void:
	LaunchArgs.parse()


func _step() -> void:
	now += 1
	arena.step(now)


func _row(kind: StringName) -> FoeSigRow:
	var roster: EnemyRoster = EnemyRoster.shipped()
	return roster.archetype(kind).sig


func test_the_shipped_rows_parse_in_ticks_and_radians() -> void:
	var scan: FoeSigRow = _row(&"sentry_turret")
	assert_eq(scan.kind, &"scan")
	assert_almost_eq(scan.scan_rad, deg_to_rad(60.0), 1e-6)
	assert_almost_eq(scan.beam_rad, deg_to_rad(12.0), 1e-6)
	assert_almost_eq(scan.post_rad_per_tick, deg_to_rad(12.0) / 60.0, 1e-6)
	var siege: FoeSigRow = _row(&"war_machine")
	assert_eq(siege.kind, &"siege")
	assert_eq(siege.march_ticks, 150)
	assert_eq(siege.plant_ticks, 150)
	assert_almost_eq(siege.stop_m, 6.0, 1e-6)


func test_siege_marches_then_plants_then_marches_after_its_shell() -> void:
	var row: FoeSigRow = FoeSigRow.new()
	row.march_ticks = 3
	row.plant_ticks = 2
	row.stop_m = 6.0
	var s: FoeSigSiege = FoeSigSiege.new()
	var at: Vector2 = Vector2.ZERO
	var rivet: Vector2 = Vector2(20, 0)
	assert_eq(s.walk(row, at, rivet, 1.8), Vector2(1.8, 0), "march 1")
	assert_eq(s.walk(row, at, rivet, 1.8), Vector2(1.8, 0), "march 2")
	assert_false(s.may_fire(), "the cannon is cold on the march")
	assert_eq(s.walk(row, at, rivet, 1.8), Vector2.ZERO, "the third tick plants")
	assert_true(s.may_fire())
	s.fired()
	assert_false(s.may_fire(), "one shell a plant")
	assert_eq(s.walk(row, at, rivet, 1.8), Vector2(1.8, 0), "after the shell: march")
	assert_eq(s.phase, FoeSigSiege.Phase.MARCH)


func test_siege_plants_at_its_stop_distance_and_gives_up_an_unfired_plant() -> void:
	var row: FoeSigRow = FoeSigRow.new()
	row.march_ticks = 100
	row.plant_ticks = 2
	row.stop_m = 6.0
	var s: FoeSigSiege = FoeSigSiege.new()
	assert_eq(s.walk(row, Vector2.ZERO, Vector2(5.9, 0), 1.8), Vector2.ZERO, "inside 6 m")
	assert_eq(s.phase, FoeSigSiege.Phase.PLANT)
	assert_eq(s.walk(row, Vector2.ZERO, Vector2(5.9, 0), 1.8), Vector2.ZERO)
	assert_eq(s.walk(row, Vector2.ZERO, Vector2(9, 0), 1.8), Vector2(1.8, 0), "no token: march on")


func test_scan_bounces_at_the_arc_and_sees_only_inside_the_beam() -> void:
	_arena("sentry_turret")
	var gun: Fighter = squad.spawn_member(arena, Vector2(14, 0), &"sentry_turret")
	gun.facing = Vector2.LEFT
	var e: EnemyAgent = squad.mind_for(gun).agent
	e.facing = Vector2.LEFT
	var row: FoeSigRow = e.arch.sig
	var scan: FoeSigScan = FoeSigScan.new()
	var far: float = 0.0
	var seen: int = 0
	for i: int in 600:
		if scan.watch(e, gun, Vector2(14, 14), row):
			seen += 1
			assert_lte(absf(e.facing.angle_to(Vector2.DOWN)), row.beam_rad + 1e-4)
		far = maxf(far, absf(Vector2.LEFT.angle_to(e.facing)))
	assert_gt(seen, 0, "the post leans to Rivet below and the beam finds him")
	assert_lt(far, PI * 0.95, "the head never spins round")


func test_a_scanning_sentry_holds_its_tell_while_rivet_is_behind_it() -> void:
	for sig: String in ["none", "sentry_turret"]:
		_arena(sig)
		var gun: Fighter = squad.spawn_member(arena, Vector2(14, 0), &"sentry_turret")
		gun.pos = Vector2(14, 0)
		gun.facing = Vector2.LEFT
		gun.cooldown = 0
		arena.rivet.pos = Vector2(26, 0)
		var first_tell: int = -1
		for i: int in 300:
			_step()
			if squad.minds[gun.id].turret.phase == PHASE.TELL and first_tell < 0:
				first_tell = now
		if sig == "none":
			assert_between(first_tell, 1, 120, "plain: it turns and tells inside 2 s")
		else:
			assert_eq(first_tell, -1, "scan: Rivet stays behind its watch for 5 s")


func test_a_sieging_war_machine_walks_in_before_its_first_shell() -> void:
	var paths: Dictionary[String, float] = {}
	for sig: String in ["none", "war_machine"]:
		_arena(sig)
		var h: Fighter = squad.spawn_member(arena, Vector2(12, 0), &"war_machine")
		h.pos = Vector2(12, 0)
		h.facing = Vector2.LEFT
		h.cooldown = 0
		arena.rivet.pos = Vector2.ZERO
		var start: Vector2 = h.pos
		for i: int in 600:
			_step()
			if squad.minds[h.id].agent.state == EnemyAgent.State.WINDUP:
				break
		paths[sig] = start.distance_to(h.pos)
	assert_lt(paths["none"], 0.5, "plain: 12 m is in its band, it fires where it stands")
	assert_gt(paths["war_machine"], 2.0, "siege: it marches first")


func test_the_head_turns_at_once_and_reverses_only_at_the_arc_ends() -> void:
	_arena("sentry_turret")
	var gun: Fighter = squad.spawn_member(arena, Vector2(14, 0), &"sentry_turret")
	gun.facing = Vector2.LEFT
	var e: EnemyAgent = squad.mind_for(gun).agent
	e.facing = Vector2.LEFT
	var row: FoeSigRow = e.arch.sig
	var step: float = e.arch.turn_rad_per_tick
	var scan: FoeSigScan = FoeSigScan.new()
	var rivet: Vector2 = Vector2(-200, 0)  # far along the post: the post never leans
	@warning_ignore("return_value_discarded")
	scan.watch(e, gun, rivet, row)
	assert_almost_eq(absf(Vector2.LEFT.angle_to(e.facing)), step, 1e-4, "it moves on tick 1")
	var widest: float = 0.0
	var turns: int = 0
	var last: float = Vector2.LEFT.angle_to(e.facing)
	var sense: float = signf(last)
	for i: int in 600:
		@warning_ignore("return_value_discarded")
		scan.watch(e, gun, rivet, row)
		var now_off: float = Vector2.LEFT.angle_to(e.facing)
		widest = maxf(widest, absf(now_off))
		var moved: float = signf(now_off - last)
		if moved != 0.0 and moved != sense:
			turns += 1
			sense = moved
		last = now_off
	assert_between(widest, row.scan_rad - step, row.scan_rad + step, "the arc's ends")
	# 600 ticks at 50 deg/s is 500 deg of sweep: four or five reversals across a 120 deg arc.
	assert_between(turns, 3, 5, "it reverses at the ends only")
