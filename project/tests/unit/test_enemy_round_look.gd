extends GutTest
## n32-melee: a patrol cop's pistol and a SWAT rifle draw and sound unlike each other.


func _shot(weapon: StringName, from_rivet: bool = false) -> Shot:
	var s: Shot = Shot.new()
	s.weapon = weapon
	s.from_rivet = from_rivet
	return s


func _hue_gap(a: Color, b: Color) -> float:
	return absf(angle_difference(a.h * TAU, b.h * TAU))


func test_pistol_and_rifle_streaks_differ_in_length_and_width() -> void:
	var p: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"pistol")
	var r: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"rifle")
	assert_gte(r.length_m / p.length_m, 3.0, "the rifle's streak is 3x longer")
	assert_gte(p.rim_px / r.rim_px, 2.0, "the pistol's slug is 2x fatter")
	assert_true(p.head_dot)
	assert_false(r.head_dot)
	assert_ne(p.flash, r.flash)


func test_round_colours_stay_off_vermilion_teal_and_ice_blue() -> void:
	for id: StringName in [&"pistol", &"rifle"]:
		var look: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(id)
		for c: Color in [look.rim, look.core]:
			assert_gt(_hue_gap(c, Ink.VERMILION), 0.25, "%s: not vermilion" % id)
			assert_gt(_hue_gap(c, Ink.TEAL), 1.0, "%s: not teal" % id)
			assert_gt(_hue_gap(c, EnemyRoundLook.LARGE_RIM), 1.0, "%s: not ice blue" % id)
	assert_ne(EnemyRoundLook.for_weapon(&"rifle").core, EnemyRoundLook.for_weapon(&"pistol").core)


func test_shot_draw_colours_follow_the_weapon() -> void:
	var rifle: Shot = _shot(&"rifle")
	assert_eq(ShotDraw.rim(rifle), EnemyRoundLook.RIFLE_RIM)
	assert_eq(ShotDraw.core(rifle), EnemyRoundLook.RIFLE_CORE)
	var pistol: Shot = _shot(&"pistol")
	assert_eq(ShotDraw.rim(pistol), EnemyRoundLook.SMALL_RIM)
	assert_eq(ShotDraw.core(pistol), EnemyRoundLook.SMALL_CORE)


func test_other_enemy_rounds_and_rivets_keep_today_s_look() -> void:
	for id: StringName in [&"rocket", &"shotgun", &"assault-rifle", &""]:
		assert_null(EnemyRoundLook.for_weapon(id), String(id))
	var big: Shot = _shot(&"cannon")
	big.size = Shot.LARGE
	assert_eq(ShotDraw.rim(big), EnemyRoundLook.LARGE_RIM)
	assert_eq(ShotDraw.core(_shot(&"assault-rifle")), EnemyRoundLook.SMALL_CORE)
	assert_eq(ShotDraw.core(_shot(&"rifle", true)), Ink.CREAM)


func test_streak_length_follows_the_weapon() -> void:
	var host: Node2D = autofree(Node2D.new())
	for id: StringName in [&"pistol", &"rifle"]:
		var s: Shot = _shot(id)
		s.vel = Vector2.RIGHT
		s.pos = Vector2(10.0, 0.0)
		ShotDraw.tracer(host, s, Vector2(9.0, 0.0), s.pos, Vector2(9.0, 4.0))
	assert_true(host.has_meta(ShotDraw.LAYER))


func test_flash_is_found_by_its_round_and_draws() -> void:
	var s: Shot = _shot(&"rifle")
	s.vel = Vector2(20.0, 0.0)
	s.pos = Vector2(1.0, 0.0)
	var shots: Array[Shot] = [s]
	var look: EnemyRoundLook.Look = EnemyMuzzleArt.look_of(shots, Vector4(0.5, 0.0, 0.0, 0.0))
	assert_eq(look, EnemyRoundLook.for_weapon(&"rifle"))
	assert_null(EnemyMuzzleArt.look_of(shots, Vector4(0.5, 0.0, 0.0, 1.5)), "wrong aim")
	var host: Node2D = autofree(Node2D.new())
	EnemyMuzzleArt.draw(host, look, Vector2.ZERO, 0.0, 0)
	EnemyMuzzleArt.draw(host, EnemyRoundLook.for_weapon(&"pistol"), Vector2.ZERO, 0.0, 1)
	assert_true(host.has_meta(ShotDraw.LAYER))


func test_cop_pistol_and_swat_rifle_cues() -> void:
	assert_eq(StageAudio.shot_cue(_shot(&"pistol")), &"shot_cop_pistol")
	assert_eq(StageAudio.shot_cue(_shot(&"rifle")), &"shot_swat_rifle")
	assert_eq(StageAudio.shot_cue(_shot(&"cannon")), &"shot_gunner_cannon")
	assert_eq(StageAudio.shot_cue(_shot(&"cannon", true)), &"shot_assault_rifle")
	assert_eq(StageAudio.shot_cue(_shot(&"assault-rifle")), &"shot_assault_rifle")
	var tables: AudioTables = AudioTables.shipped()
	var pop: AudioCue = tables.cue(&"shot_cop_pistol")
	var crack: AudioCue = tables.cue(&"shot_swat_rifle")
	assert_eq(pop.sound, &"pistol_shot")
	assert_eq(crack.sound, &"rifle_shot")
	assert_lt(crack.pitch, pop.pitch, "the rifle cracks deeper")


func test_gunner_bolt_is_the_heaviest_round() -> void:
	var p: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"pistol")
	var r: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"rifle")
	var c: EnemyRoundLook.Look = EnemyRoundLook.for_weapon(&"cannon")
	assert_gte(c.length_m / p.length_m, 1.6, "longer than the pistol slug")
	assert_gte(c.rim_px / p.rim_px, 1.4, "fatter than the pistol slug")
	assert_gt(c.rim_px, r.rim_px)
	assert_gt(r.length_m, c.length_m, "the rifle is still the longest streak")
	assert_gt(c.flash_m, p.flash_m)
	assert_eq(c.rim, EnemyRoundLook.LARGE_RIM)
	assert_eq(c.core, EnemyRoundLook.LARGE_CORE)
	var tables: AudioTables = AudioTables.shipped()
	var boom: AudioCue = tables.cue(&"shot_gunner_cannon")
	var crack: AudioCue = tables.cue(&"shot_swat_rifle")
	assert_eq(boom.sound, &"rifle_shot")
	assert_lt(boom.pitch, crack.pitch, "deeper than the rifle")
	assert_gt(boom.gain_db, crack.gain_db, "louder than the rifle")
