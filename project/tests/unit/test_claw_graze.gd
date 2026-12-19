extends GutTest

var arena: CombatArena
var hands: PlayerMelee
var grazes: ClawGraze
var victims: Array[Fighter] = []
var directions: Array[Vector2] = []
var _launch: PackedStringArray


func before_each() -> void:
	_launch = ReplayFlags._cli(true)
	LaunchArgs.parse(["--claw-graze"])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(51).stream(&"combat"))
	arena.rivet.pos = Vector2.ZERO
	hands = PlayerMelee.new()
	grazes = ClawGraze.of(arena)
	@warning_ignore("return_value_discarded")
	grazes.grazed.connect(_observed)


func after_each() -> void:
	LaunchArgs.parse(_launch)
	victims.clear()
	directions.clear()


func _observed(f: Fighter, dir: Vector2) -> void:
	victims.append(f)
	directions.append(dir)


func _body(at: Vector2) -> Fighter:
	var f: Fighter = arena.spawn_guard(at)
	f.pos = at
	f.radius_m = 0.5
	f.set_meta(MeleeLethal.NAMED, true)
	f.max_hp = 1000.0
	f.hp = f.max_hp
	return f


func _tick(press: bool = false) -> void:
	arena.tick += 1
	@warning_ignore("return_value_discarded")
	hands.step(arena, press, Vector2.RIGHT)


func _swing() -> void:
	_tick(true)
	for i: int in hands.combo.table.hits[0].length():
		_tick()


func test_each_body_can_graze_once_per_swing_without_hp_loss_or_shove() -> void:
	var a: Fighter = _body(Vector2(2.1, 0.0))
	var b: Fighter = _body(Vector2(2.75, 0.0))  # Drawn reach includes the rim.
	_swing()
	assert_eq(victims, [a, b])
	assert_eq(directions, [Vector2.RIGHT, Vector2.RIGHT])
	hands = PlayerMelee.new()  # A newly equipped claw starts its own counter at one.
	_swing()
	assert_eq(victims, [a, b, a, b])
	_swing()
	assert_eq(victims, [a, b, a, b, a, b])
	assert_eq(a.hp, a.max_hp)
	assert_eq(b.hp, b.max_hp)
	assert_eq(a.pos, Vector2(2.1, 0.0))
	assert_eq(b.pos, Vector2(2.75, 0.0))
	assert_eq(hands.landed, 0)
	assert_eq(hands.whiffs, 2)


func test_a_hit_body_never_grazes_and_ineligible_bodies_stay_quiet() -> void:
	var hit: Fighter = _body(Vector2(1.89, 0.0))
	var far: Fighter = _body(Vector2(2.76, 0.0))
	var behind: Fighter = _body(Vector2(-2.2, 0.0))
	var dead: Fighter = _body(Vector2(2.1, 0.0))
	dead.hp = 0.0
	_swing()
	assert_lt(hit.hp, hit.max_hp)
	assert_eq(far.hp, far.max_hp)
	assert_eq(behind.hp, behind.max_hp)
	assert_eq(victims.size(), 0)


func test_a_living_unexposed_body_can_brush_only_outside_hit_reach() -> void:
	hands.combo.table.hits[0].reach_m = 1.5  # Exact binary boundary with our 0.5 m body.
	var near: Fighter = _body(Vector2(2.0, 0.0))
	near.exposed = false
	var rim: Fighter = _body(Vector2(2.1, 0.0))
	rim.exposed = false
	_swing()
	assert_eq(victims, [rim])
	assert_eq(near.hp, near.max_hp)
	assert_eq(rim.hp, rim.max_hp)


func test_a_fighter_hit_earlier_is_excluded_from_the_brush_band() -> void:
	var f: Fighter = _body(Vector2(0.1, 0.0))
	_tick(true)
	while hands.landed == 0 and hands.busy():
		_tick()
	assert_eq(hands.landed, 1)
	var h: MeleeHit = hands.combo.current()
	assert_not_null(h)
	if h == null:
		return
	var win: Vector2i = MeleeSweep.window(h)
	while hands.combo.tick_in < win.y:
		var angle: float = MeleeSweep.span(hands.combo, h).y
		f.pos = Vector2.from_angle(angle) * 2.1
		_tick()
	assert_eq(victims.size(), 0)


func test_a_graze_leaves_a_later_cut_free_to_hit() -> void:
	var f: Fighter = _body(Vector2(2.1, 0.0))
	_tick(true)
	for i: int in MeleeSweep.window(hands.combo.current()).y - 1:
		_tick()
		if not victims.is_empty():
			f.pos = Vector2(0.1, 0.0)
	assert_eq(victims, [f])
	assert_lt(f.hp, f.max_hp)
	assert_eq(hands.landed, 1)


func test_on_first_cut_the_body_radius_widens_the_sector() -> void:
	_tick(true)
	var h: MeleeHit = hands.combo.current()
	var first: int = MeleeSweep.window(h).x
	while hands.combo.tick_in < first - 1:
		_tick()
	var edge: float = MeleeSweep.side(hands.combo) * h.sweep_arc.y
	var side: float = signf(edge)
	var near: Fighter = _body(Vector2.from_angle(edge + side * 0.15) * 2.2)
	var outside: Fighter = _body(Vector2.from_angle(edge + side * 0.35) * 2.2)
	_tick()
	assert_eq(victims, [near])
	assert_eq(outside.hp, outside.max_hp)


func test_on_by_default_and_off_with_the_flag() -> void:
	var f: Fighter = _body(Vector2(2.1, 0.0))
	LaunchArgs.parse([])
	assert_true(ClawGraze.enabled())
	_swing()
	assert_eq(victims, [f])
	victims.clear()
	LaunchArgs.parse(["--claw-graze=off"])
	assert_false(ClawGraze.enabled())
	_swing()
	assert_eq(victims.size(), 0)
	var off: Array = ReplayLog.new(51).to_dict().get("flags", [])
	assert_eq(off, TestStateGuard.comparison_flags())


func test_graze_only_during_a_claw_cut() -> void:
	var f: Fighter = _body(Vector2(2.1, 0.0))
	LaunchArgs.parse(["--claw-graze"])
	var flags: Array = ReplayLog.new(51).to_dict().get("flags", [])
	assert_eq(flags, TestStateGuard.comparison_flags(["--claw-graze"]))
	f.pos = Vector2(20.0, 0.0)
	_tick(true)
	for i: int in MeleeSweep.window(hands.combo.current()).y:
		_tick()
	f.pos = Vector2(2.1, 0.0)
	for i: int in hands.combo.table.hits[0].recovery:
		_tick()
	assert_eq(victims.size(), 0)
	hands = PlayerMelee.new(MeleeTable.weapon(&"electro_baton"))
	hands.combo.table.hits[0].reach_m = 1.4
	_swing()
	assert_eq(victims.size(), 0)


func test_human_brush_flinches_and_metal_only_sparks() -> void:
	var blood: CombatBlood = autofree(CombatBlood.new())
	var link: ReactLink = ReactLink.make(arena)
	var rigs: CharacterRigs = autofree(CharacterRigs.new())
	link.card_shield.rigs = rigs
	ShieldSparks.wire(link, arena, func() -> CombatBlood: return blood)
	var man: Fighter = _body(Vector2(2.1, 0.0))
	var robot: Fighter = _body(Vector2(2.2, 0.0))
	robot.machine = true
	var rig: CutRig = autofree(CutRig.new())
	rigs._by_actor[man.id] = rig
	_swing()
	assert_eq(victims, [man, robot])
	var r: HumanReact = HumanReact.on(rig)
	assert_eq(r.kind, &"flinch")
	assert_lt(r.length, link.pipe.table.length(&"flinch"))
	assert_lte(r.travel, 0.1 * HumanReact.PX_M)
	assert_gt(blood.oil.drops, 0)
	assert_eq(blood.blood.drops, 0)
