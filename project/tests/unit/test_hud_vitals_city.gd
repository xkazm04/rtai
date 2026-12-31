extends GutTest
## n45 roam-health: the city's vitals card. Hidden on a whole Rivet, in on a hurt one, out after
## he has been whole for a while, "repairing" only while his health rises; quest 1's bar (not
## `city`) is unchanged.

const DT: float = 1.0 / 60.0


func _city(hp: float) -> HudVitals:
	var rivet: Fighter = Fighter.new()
	rivet.max_hp = 100.0
	rivet.hp = hp
	var v: HudVitals = HudVitals.new()
	v.rivet_of = func() -> Fighter: return rivet
	v.store = SettingsStore.open("", "")  # hud_vitals off: the city card ignores it
	v.enter_city(func() -> int: return 0, v.under_of, false)
	return autofree(v)


func _run(v: HudVitals, seconds: float) -> void:
	for i: int in roundi(seconds / DT):
		v.advance_city(DT)


func test_a_whole_rivet_shows_nothing() -> void:
	var v: HudVitals = _city(100.0)
	_run(v, 3.0)
	assert_eq(v.presence, 0.0)
	assert_false(v.shown())


func test_a_hit_brings_it_in_at_once_and_it_stays_while_he_is_hurt() -> void:
	var v: HudVitals = _city(100.0)
	_run(v, 1.0)
	v._rivet().hp = 76.0
	v.advance_city(DT)
	assert_eq(v.hit_age_s, 0.0)
	_run(v, HudVitals.IN_S)
	assert_almost_eq(v.presence, 1.0, 0.001)
	_run(v, 20.0)
	assert_eq(v.presence, 1.0, "hurt and not repairing: it stays")
	assert_false(v.repairing)


func test_it_says_repairing_while_health_rises_and_leaves_once_whole() -> void:
	var v: HudVitals = _city(100.0)
	v._rivet().hp = 90.0
	_run(v, 1.0)
	v._rivet().hp = 95.0
	v.advance_city(DT)
	assert_true(v.repairing)
	v.advance_city(0.0)
	assert_true(v.repairing, "a drawn frame between two ticks keeps the word")
	v._rivet().hp = 100.0
	v.advance_city(DT)
	assert_false(v.repairing)
	_run(v, HudVitals.WHOLE_HOLD_S * 0.8)
	assert_eq(v.presence, 1.0, "held on a whole bar")
	_run(v, HudVitals.WHOLE_HOLD_S * 0.2 + HudVitals.OUT_S + 0.1)
	assert_eq(v.presence, 0.0)
	assert_false(v.shown())


func test_the_stage_paused_holds_the_card() -> void:
	var v: HudVitals = _city(100.0)
	v._rivet().hp = 50.0
	_run(v, 1.0)
	v._rivet().hp = 100.0
	for i: int in 600:
		v.advance_city(0.0)
	assert_eq(v.presence, 1.0)


func test_the_word_and_the_way_in() -> void:
	assert_eq(VitalsCard.title(0.8, false), Loc.t(VitalsCard.NAME_KEY))
	assert_eq(VitalsCard.title(0.2, false), Loc.t(VitalsCard.LOW_KEY))
	assert_eq(VitalsCard.title(0.2, true), Loc.t(VitalsCard.REPAIR_KEY))
	assert_eq(VitalsCard.offset(1.0, 1.0, false), Vector2.ZERO, "at rest")
	assert_lt(VitalsCard.offset(0.0, 1.0, false).x, 0.0, "comes from the left")
	assert_ne(VitalsCard.offset(1.0, 0.03, false).x, 0.0, "shakes on a hit")
	assert_eq(VitalsCard.offset(1.0, 0.03, true).x, 0.0, "not under reduced motion")


func test_the_card_clears_the_ghost_strip_at_the_game_s_heights() -> void:
	var strip: GhostFormLayout = GhostFormLayout.new()
	for h: float in [720.0, 800.0]:
		var card: Rect2 = VitalsCard.rect(h)
		assert_lt(card.end.y, h - strip.margin - strip.card_h - 6.0)
		assert_gt(card.position.y, h * 0.5, "bottom half: clear of Rivet at the centre")


func test_without_the_city_the_setting_still_rules() -> void:
	var v: HudVitals = _city(50.0)
	v.city = false
	assert_false(v.shown())


## Quest 1, the prologue, the gauntlet and the range mount the same overlays and never call
## enter_city (free roam does, and n45 told-down for a boss's own fight in the arena):
## with the switch on the command line or not, their bar is the setting's.
func test_the_overlays_alone_never_make_the_city_card() -> void:
	var overlays: CombatOverlays = autofree(CombatOverlays.new())
	assert_false(overlays.vitals.city)
	var callers: PackedStringArray = []
	for path: String in ["res://boot", "res://features", "res://dev"]:
		_find_calls(path, callers)
	var card: PackedStringArray = ["res://boot/roam_world.gd", "res://features/arena/told_down.gd"]
	assert_eq(callers, card)


func _find_calls(dir: String, out: PackedStringArray) -> void:
	for sub: String in DirAccess.get_directories_at(dir):
		_find_calls(dir.path_join(sub), out)
	for file: String in DirAccess.get_files_at(dir):
		var path: String = dir.path_join(file)
		if file.ends_with(".gd") and FileAccess.get_file_as_string(path).contains(".enter_city("):
			@warning_ignore("return_value_discarded")
			out.append(path)
