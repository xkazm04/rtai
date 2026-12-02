extends "res://dev/gauntlet/gauntlet.gd"
## n36 routes R2: a repeatable wheel-input street take of a blade kill on the war machine. Rivet
## takes the blade (GTAI_TAKE_WEAPON: katana | plasma_sword | chainsaw), a war machine stands on
## its mark GTAI_TAKE_DX metres in front (the squad held), and Rivet swings until it dies. Run with
## `--pick-view --seed=1` and `--war-fatality=off|on` for the before | after; GTAI_TAKE_PPM=64 for
## the still; GTAI_TAKE_HP sets its hp (the electro baton barely scratches it). Logs the kill
## tick and the death's frames (movie frame, tick, age).

var trigger: MatrixInput = MatrixInput.new()
var target: Fighter
var death_tick: int = -1
var weapon: StringName = &"katana"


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
		var w: String = OS.get_environment("GTAI_TAKE_WEAPON")
		weapon = StringName(w) if w != "" else &"katana"
		if not session.bonuses.apply({"kind": "weapon", "ref": String(weapon)}):
			_fail("%s grant failed" % weapon)
		var dx: float = (
			float(OS.get_environment("GTAI_TAKE_DX")) if OS.has_environment("GTAI_TAKE_DX") else 1.6
		)
		var at: Vector2 = arena.rivet.pos + Vector2(dx, float(OS.get_environment("GTAI_TAKE_DY")))
		target = arena.squad_ai.spawn_member(arena, at, &"war_machine")
		target.pos = at  # the pit snaps a spawn to its own spot: stand it on the mark
		target.facing = Vector2.LEFT
		if OS.has_environment("GTAI_TAKE_HP"):  # n36 routes2 W2: a baton kill in a few strikes
			target.hp = float(OS.get_environment("GTAI_TAKE_HP"))
	if target != null:
		trigger.aim = (target.pos - arena.rivet.pos).normalized()
		trigger.pressing = target.alive() and tick % 20 < 8 and tick > 30
	super._physics_process(SimClock.TICK_DT)


func _landed(v: Fighter, w: StringName, _d: Vector2, _at: Vector2, _kind: StringName) -> void:
	if v != target:
		return
	death_tick = session.stage.arena.tick
	var rivet: Vector2 = session.stage.arena.rivet.pos
	Log.info(
		"war-take", "war_machine by %s at %d (rivet %s, it %s)" % [w, death_tick, rivet, v.pos]
	)


func _sample() -> void:
	if session == null or target == null or death_tick < 0:
		return
	var tick: int = session.stage.arena.tick
	var age: int = tick - death_tick
	if age in [0, 6, 15, 26, 30, 40, 50, 57, 60, 70, 90, 120]:
		Log.info("war-take", "frame=%d tick=%d age=%d" % [Engine.get_process_frames(), tick, age])


func _fail(reason: String) -> void:
	Log.error("war-take", reason)
	get_tree().quit(1)
