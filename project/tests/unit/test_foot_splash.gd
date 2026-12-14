extends GutTest
## n40 gfx: feet splash on the wet street (FootSplash): only when wet, only when moving, behind.


func after_each() -> void:
	LookN40.forced = -1


func _fighter(at: Vector2) -> Fighter:
	var f: Fighter = Fighter.new()
	f.pos = at
	f.hp = 10.0
	return f


func test_not_made_without_the_n40_look_or_a_fight() -> void:
	LookN40.forced = 0
	assert_null(FootSplash.attach(self, null))
	LookN40.forced = 1
	assert_null(FootSplash.attach(self, null), "no arena, no feet")


func test_a_running_fighter_splashes_behind_itself_on_a_wet_street() -> void:
	var s: FootSplash = FootSplash.new()
	var f: Fighter = _fighter(Vector2(10, 0))
	var feet: Array[Fighter] = [f]
	s.step(feet, 0.55)
	assert_eq(s.at.size(), 0, "the first sighting only marks the spot")
	f.pos = Vector2(10.5, 0)
	s.step(feet, 0.55)
	assert_eq(s.at.size(), 0, "half a metre is not a stride")
	f.pos = Vector2(11.0, 0)
	s.step(feet, 0.55)
	assert_eq(s.at.size(), 1)
	assert_lt(s.at[0].x, 11.0, "the splash lies behind the body, where the foot struck")


func test_a_dry_street_or_a_fighter_standing_still_lays_nothing() -> void:
	var s: FootSplash = FootSplash.new()
	var f: Fighter = _fighter(Vector2.ZERO)
	var feet: Array[Fighter] = [f]
	for i: int in 5:
		f.pos = Vector2(i * 2.0, 0)
		s.step(feet, 0.0)
	assert_eq(s.at.size(), 0, "dry")
	for i: int in 5:
		s.step(feet, 0.55)
	assert_eq(s.at.size(), 0, "standing still")


func test_a_splash_ages_out() -> void:
	var s: FootSplash = FootSplash.new()
	s.lay(Vector2.ONE)
	var none: Array[Fighter] = []
	for i: int in FootSplash.LIFE + 1:
		s.step(none, 0.55)
	assert_eq(s.at.size(), 0)


func test_the_dead_raise_no_water() -> void:
	var s: FootSplash = FootSplash.new()
	var f: Fighter = _fighter(Vector2.ZERO)
	f.hp = 0.0
	var feet: Array[Fighter] = [f]
	for i: int in 4:
		f.pos = Vector2(i * 2.0, 0)
		s.step(feet, 0.55)
	assert_eq(s.at.size(), 0)
