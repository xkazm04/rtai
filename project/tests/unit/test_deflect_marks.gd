extends GutTest
## n7-melee: the plasma sword's deflect reads: CombatArena.deflected (view only) leaves a mark
## (DeflectMarks, melee_marks.json) and a parry beat on FeelCam (MeleeFeel, row plasma_deflect);
## flash_ticks 0 (and --feel=off) leaves none.


func _arena() -> CombatArena:
	var bus: EventBus = autofree(EventBus.new())
	var reg: RngRegistry = RngRegistry.new(3)
	return CombatArena.new(CombatTuning.shipped(), bus, reg.stream(&"combat"))


func test_the_shipped_table_loads() -> void:
	var m: DeflectMarks = DeflectMarks.attach(_arena())
	assert_gt(m.flash_ticks, 0)
	assert_gt(m.burst_m, 0.0)
	assert_gt(m.streak_m, 0.0)


func test_a_bat_leaves_a_mark_along_the_return() -> void:
	var arena: CombatArena = _arena()
	var m: DeflectMarks = DeflectMarks.attach(arena)
	arena.tick = 40
	arena.deflected.emit(Vector2(1.0, 0.0), Vector2.LEFT)
	assert_eq(m.marks.size(), 1)
	assert_eq(int(m.marks[0].w), 40)
	assert_almost_eq(Vector2.from_angle(m.marks[0].z).x, -1.0, 0.001)


func test_planted_flash_zero_leaves_no_mark() -> void:
	var arena: CombatArena = _arena()
	var m: DeflectMarks = DeflectMarks.attach(arena)
	m.flash_ticks = 0
	arena.deflected.emit(Vector2(1.0, 0.0), Vector2.LEFT)
	assert_eq(m.marks.size(), 0)


func test_the_bat_kicks_the_camera_toward_the_shooter() -> void:
	var arena: CombatArena = _arena()
	var feel: MeleeFeel = MeleeFeel.attach(FeelCam.attach(arena, null), arena)
	arena.deflected.emit(Vector2(1.0, 0.0), Vector2.LEFT)
	assert_eq(feel.hits, 1)
	assert_eq(feel.cam.kicks, 1)
	assert_lt(feel.cam.offset_px(arena.tick, 1.0).x, 0.0, "along the return")


func test_a_real_deflect_emits() -> void:
	var arena: CombatArena = _arena()
	var m: DeflectMarks = DeflectMarks.attach(arena)
	DeflectRule.of(arena).pass_ratio_k = 0.0
	var s: Shot = Shot.new()
	s.pos = arena.rivet.pos + Vector2(1.0, 0.0)
	s.vel = Vector2(-20.0, 0.0)
	s.from_rivet = false
	s.shooter_id = 99
	arena.shots.append(s)
	assert_eq(PlayerDeflect.bat(arena, Vector2.RIGHT, 1.6), 1)
	assert_eq(m.marks.size(), 1, "PlayerDeflect.bat -> deflected -> a mark")


func test_with_the_impact_pass_the_star_moves_off_his_card_and_keeps_its_size() -> void:
	var arena: CombatArena = _arena()
	var m: DeflectMarks = DeflectMarks.attach(arena)
	var r: Fighter = arena.rivet
	var boots: Vector2 = r.pos + Vector2(0.6, 0.0)  # a round met at his body's edge, east
	LaunchArgs.parse(["--impact=on"])
	var size: float = m.burst_m
	arena.deflected.emit(boots, Vector2.RIGHT)
	var at: Vector2 = Vector2(m.marks[0].x, m.marks[0].y)
	assert_gt(at.x - r.pos.x, RivetCard.EDGE_M.x + m.burst_m * 0.5 - 0.001, "clear of his card")
	assert_almost_eq(at.y, boots.y, 0.001, "out along the round's line")
	assert_eq(m.burst_m, size, "the same star")
	var south: Vector2 = r.pos + Vector2(0.0, 1.2)  # in front of his boots: already clear
	assert_eq(m.anchor(south), south)
	LaunchArgs.parse(["--impact=off"])
	assert_eq(m.anchor(boots), boots, "the before")
	LaunchArgs.parse()


func test_clear_of_walks_out_of_the_card_from_the_north() -> void:
	var r: Fighter = _arena().rivet
	var chest: Vector2 = r.pos + Vector2(0.0, -0.6)
	var out: Vector2 = RivetCard.clear_of(r, chest, 0.35)
	assert_false(RivetCard.on_rivet(r, out))
	assert_lt(out.y - r.pos.y, -(RivetCard.MID_M + RivetCard.EDGE_M.y + 0.35) + 0.051)
	assert_almost_eq(out.x, r.pos.x, 0.001)
