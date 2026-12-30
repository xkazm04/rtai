extends GutTest
## n45 --gunner-tell-n45: the robot gunner's body tells his salvo. Render only.

const TOLD: int = 54
const GAP: int = 8


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())
	FoeGunnerMuzzle.reset()


## One salvo as the plant runs it: the row drawn on each tick from the first of the wind-up. He is
## walked aside from the tick after the last shell.
func _salvo(brace: FoeGunnerBrace, ticks: int, lags: Array[Vector2]) -> Array[int]:
	var rows: Array[int] = []
	var shot: int = -1000
	var pos: Vector2 = Vector2.ZERO
	for t: int in ticks:
		var left: int = maxi(TOLD - t, 0)
		var fired: int = 0 if t < TOLD else mini((t - TOLD) / GAP + 1, 5)
		if t >= TOLD and (t - TOLD) % GAP == 0 and (t - TOLD) / GAP < 5:
			shot = t
		if t > TOLD + 4 * GAP:
			pos.x += 0.05
		brace.pos = pos
		brace.read(t, left, TOLD, 5 - fired, t - shot)
		rows.append(brace.row)
		lags.append(brace.lag + pos)
	return rows


func test_the_cannon_is_down_long_before_the_first_shell() -> void:
	var rows: Array[int] = _salvo(FoeGunnerBrace.new(), TOLD, [] as Array[Vector2])
	assert_eq(rows[0], FoeGunnerBrace.DOWN, "his body answers on the first tick of the wind-up")
	assert_eq(rows.count(FoeGunnerBrace.DOWN), FoeGunnerBrace.DROP_TICKS)
	assert_eq(rows.count(FoeGunnerBrace.BRACED), TOLD - FoeGunnerBrace.DROP_TICKS)


func test_every_shell_kicks_and_then_he_gets_up() -> void:
	var rows: Array[int] = _salvo(FoeGunnerBrace.new(), 120, [] as Array[Vector2])
	for shell: int in 5:
		var at: int = TOLD + shell * GAP
		assert_eq(rows[at], FoeGunnerBrace.SHELL, "shell %d on its own tick" % shell)
		assert_eq(rows[at + FoeGunnerBrace.FLAME_TICKS], FoeGunnerBrace.KICK)
		assert_eq(
			rows[at - 1], FoeGunnerBrace.BRACED, "back behind the barrel for shell %d" % shell
		)
	var last: int = TOLD + 4 * GAP + FoeGunnerBrace.KICK_TICKS
	assert_eq(rows[last + 1], FoeGunnerBrace.DOWN)
	assert_eq(rows[last + FoeGunnerBrace.RISE_TICKS + 1], -1, "his other drawings again")


func test_the_boots_stay_through_the_last_kick_and_never_jump() -> void:
	var drawn: Array[Vector2] = []
	@warning_ignore("return_value_discarded")
	_salvo(FoeGunnerBrace.new(), 120, drawn)
	var last: int = TOLD + 4 * GAP + FoeGunnerBrace.KICK_TICKS
	assert_almost_eq(drawn[last], Vector2.ZERO, Vector2.ONE * 0.001)
	for t: int in range(last, 119):
		assert_lt(drawn[t].distance_to(drawn[t + 1]), 0.16, "tick %d" % t)
	assert_almost_eq(drawn[119], Vector2(0.05 * (119 - TOLD - 4 * GAP), 0), Vector2.ONE * 0.001)


func test_a_wind_up_broken_off_gets_up_and_a_plain_shot_draws_nothing() -> void:
	var brace: FoeGunnerBrace = FoeGunnerBrace.new()
	for t: int in 30:
		brace.read(t, TOLD - t, TOLD, 5, 900)
	brace.read(30, 0, TOLD, 0, 900)
	assert_eq(brace.row, FoeGunnerBrace.DOWN)
	brace.read(31 + FoeGunnerBrace.RISE_TICKS, 0, TOLD, 0, 900)
	assert_eq(brace.row, -1)
	brace.read(60, 0, TOLD, 3, 0)
	assert_eq(brace.row, -1, "a round without a wind-up (no plant signature) has no brace")


func test_the_same_tick_twice_is_one_drawing_and_the_ground_stays() -> void:
	var brace: FoeGunnerBrace = FoeGunnerBrace.new()
	brace.read(5, TOLD - FoeGunnerBrace.DROP_TICKS, TOLD, 5, 900)
	var tall: float = brace.tall
	assert_almost_eq(tall, 1.0 - FoeGunnerBrace.LAND_K, 0.001, "he lands low")
	brace.read(5, 1, TOLD, 5, 900)
	assert_eq(brace.tall, tall)
	var card: Transform2D = Transform2D(0.0, Vector2(0.4, 0.4), 0.0, Vector2(100, 200))
	var sunk: Transform2D = FoeGunnerBrace.sunk(card, Vector2(100, 200), 0.8)
	assert_almost_eq(sunk * Vector2(70, 0), card * Vector2(70, 0), Vector2.ONE * 0.001)
	assert_gt((sunk * Vector2(0, -100)).y, (card * Vector2(0, -100)).y)


func test_both_sheets_are_there_and_the_shipped_ones_untouched() -> void:
	for pitch: String in ["p55", "p70"]:
		var shipped: CastCards.Sheets = CastCards.shipped().lookup(FoeGunnerCardView.ID, pitch)
		var own: CastCards.Sheets = FoeGunnerBrace.sheets_of(shipped)
		var tex: Texture2D = load(own.attack)
		assert_eq(tex.get_size(), Vector2(1600, 1280), pitch)
		assert_true(shipped.attack.ends_with("robot_gunner_attack.png"))
		assert_eq(
			[own.walk, own.run, own.hit, own.fall],
			[shipped.walk, shipped.run, shipped.hit, shipped.fall]
		)
		assert_eq(own.scale_of(7), shipped.scale_of(7))


func test_the_switch_is_off_by_default_and_then_nothing_is_drawn_or_published() -> void:
	LaunchArgs.parse(PackedStringArray())
	assert_false(FoeGunnerBrace.on())
	var card: FoeGunnerCardView = autofree(FoeGunnerCardView.new())
	assert_null(card._brace)
	var s: Shot = Shot.new()
	s.weapon = ConductorShells.WEAPON
	assert_eq(FoeGunnerMuzzle.pull(s, Vector2.ZERO), Vector2.ZERO)
	LaunchArgs.parse(PackedStringArray(["--gunner-tell-n45=on"]))
	assert_true(FoeGunnerBrace.on())


func test_a_shell_is_drawn_from_the_muzzle_and_joins_its_line() -> void:
	var host: Node2D = add_child_autofree(Node2D.new())
	var card: Sprite2D = Sprite2D.new()
	host.add_child(card)
	card.texture = load("res://features/characters/art/view/p70/robot_gunner_brace.png")
	card.hframes = 5
	card.vframes = 4
	card.frame_coords = Vector2i(2, FoeGunnerBrace.SHELL)
	var h: Fighter = Fighter.new()
	h.id = 4
	h.facing = Vector2.RIGHT
	FoeGunnerMuzzle.publish(card, h)
	var s: Shot = Shot.new()
	s.weapon = ConductorShells.WEAPON
	s.shooter_id = 4
	s.from_rivet = false
	s.vel = Vector2.RIGHT * 10.0
	s.origin = Vector2(h.radius_m + ConductorShells.MUZZLE_M, 0)
	s.pos = s.origin
	var muzzle: Vector2 = FoeGunnerMuzzle.TIP_70[2] / SimConst.PX_PER_M
	var drawn: Vector2 = s.pos + FoeGunnerMuzzle.pull(s, Vector2.ZERO)
	assert_almost_eq(drawn, muzzle, Vector2.ONE * 0.001)
	s.pos.x += FoeGunnerMuzzle.CONVERGE_M
	assert_eq(FoeGunnerMuzzle.pull(s, Vector2.ZERO), Vector2.ZERO)
	s.pos = s.origin
	s.from_rivet = true
	assert_eq(FoeGunnerMuzzle.pull(s, Vector2.ZERO), Vector2.ZERO, "sent back: Rivet's own")
