extends "res://dev/gauntlet/gauntlet.gd"
## A repeatable wheel-input street take. Hold the two targets on their marks so both
## wrecks stay in shot through decay. The street retires the first body at a block clear.

var trigger: MatrixInput = MatrixInput.new()
var target: Fighter
var first_kill: int = -1
var kills: int = 0
var last_sample: int = -1
var death_tick: int = -1


func _open_view(film: bool) -> void:
	camera_ppm = 64.0 if OS.get_environment("GTAI_TAKE_PPM") == "64" else 32.0
	super._open_view(film)
	ViewMode.select("combo")
	@warning_ignore("return_value_discarded")
	RenderingServer.frame_post_draw.connect(_sample)
	trigger.actions = session.actions
	trigger.hold_squad(session.stage.arena, run.mods)
	session.world.loop().set_input(trigger)
	@warning_ignore("return_value_discarded")
	session.stage.arena.kill_landed.connect(_landed)


func _physics_process(_delta: float) -> void:
	var tick: int = session.tick()
	var arena: CombatArena = session.stage.arena
	if tick == 2:
		if not session.bonuses.apply({"kind": "weapon", "ref": "pistol"}):
			_fail("pistol grant failed")
		_target(&"robot_gunner", Vector2(5.5, 0.0))
	if first_kill >= 0 and tick == first_kill + 400:
		session.street.hold_block(arena)
	if first_kill >= 0 and tick == first_kill + 440:
		if not session.bonuses.apply({"kind": "weapon", "ref": RivetCarry.RIFLE}):
			_fail("rifle pickup failed")
		_target(&"robot_thug", Vector2(5.5, 0.0))
	if target != null:
		trigger.aim = (target.pos - arena.rivet.pos).normalized()
		trigger.pressing = target.alive() and tick % 26 < 12 and tick > 35
	super._physics_process(SimClock.TICK_DT)
	if tick == 1100 and kills != 2:
		_fail("expected pistol and rifle kills, saw %d" % kills)


func _target(kind: StringName, offset_m: Vector2) -> void:
	var arena: CombatArena = session.stage.arena
	target = arena.squad_ai.spawn_member(arena, arena.rivet.pos + offset_m, kind)
	target.facing = -offset_m.normalized()


func _landed(v: Fighter, w: StringName, _d: Vector2, _at: Vector2, _kind: StringName) -> void:
	if v != target or w != (&"pistol" if kills == 0 else RivetCarry.RIFLE):
		_fail("unexpected kill %s by %s" % [v.archetype, w])
	if kills == 0:
		first_kill = session.stage.arena.tick
	death_tick = session.stage.arena.tick
	kills += 1
	Log.info("wrecks-take", "%s by %s at %d" % [v.archetype, w, session.stage.arena.tick])


## Frame numbers identify the same impact, landing, block clear and decay in the two films.
func _sample() -> void:
	if session == null or target == null or target.alive() or death_tick < 0:
		return
	var tick: int = session.stage.arena.tick
	var age: int = tick - death_tick
	if last_sample == tick or age not in [0, 13, 17, 18, 30, 42, 360, 378, 396, 400, 401, 431, 432]:
		return
	last_sample = tick
	var fx: RobotDeathFall = cast.robots.deaths.fx_of(target.id) as RobotDeathFall
	var pose: String = "gone"
	if fx != null:
		var spr: Sprite2D = fx.cell if fx.cell != null else fx.body.get_child(0) as Sprite2D
		pose = (
			"%s row=%d scale=%.6f"
			% [spr.texture.resource_path.get_file(), spr.frame_coords.y, fx.scale.x]
		)
	Log.info(
		"wrecks-take", "frame=%d tick=%d age=%d %s" % [Engine.get_process_frames(), tick, age, pose]
	)


func _fail(reason: String) -> void:
	Log.error("wrecks-take", reason)
	get_tree().quit(1)
