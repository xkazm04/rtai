extends "res://dev/gauntlet/gauntlet.gd"
## A repeatable wheel-input street take. Hold the two targets on their marks so both
## wrecks stay in shot through decay. The street retires the first body at a block clear.

var trigger: MatrixInput = MatrixInput.new()
var target: Fighter
var first_kill: int = -1
var kills: int = 0


func _open_view(film: bool) -> void:
	camera_ppm = 64.0 if OS.get_environment("GTAI_TAKE_PPM") == "64" else 32.0
	super._open_view(film)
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
	kills += 1
	Log.info("wrecks-take", "%s by %s at %d" % [v.archetype, w, session.stage.arena.tick])


func _fail(reason: String) -> void:
	Log.error("wrecks-take", reason)
	get_tree().quit(1)
