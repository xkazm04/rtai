extends "res://dev/cast/cast_lineup.gd"
## Staged at real arena scale. A translating metre grid allows a visual check on the camera
## subtraction. All twelve walkers receive the same input. A stationary sentry scans alongside.
## GTAI_CONTACT_LOG is an optional absolute path to a post-draw JSONL trace.
## Set GTAI_CONTACT_NEAR=0 to move the rig focus away and exercise the distant cards.

const CAST: Array[StringName] = [
	&"patrol_cop",
	&"contractor",
	&"robot_thug",
	&"robot_gunner",
	&"riot_cop",
	&"swat",
	&"rocket_trooper",
	&"shield_robot",
	&"pouncer",
	&"winch",
	&"lobber",
	&"snapper",
	&"sentry_turret"
]

var _subjects: Array[Fighter] = []
var _stations: Array[Vector2] = []
var _pit: EnemyPit
var _route: ContactRoute = ContactRoute.new()
var _floor: ContactFloor
var _frame: int = 0
var _near: bool = OS.get_environment("GTAI_CONTACT_NEAR") != "0"


func _ready() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	if not LaunchArgs.has("--view"):
		ViewMode.select("tilt")
	_ppm = 32
	var host: ArenaRigs = _open_wave()
	if host == null:
		_fail("cannot open the motion course")
		return
	add_child(_board)
	if host.ghost_view != null:
		host.ghost_view.hud.hide()
	_floor = ContactFloor.new()
	_view.print_stage.actor_layer().add_child(_floor)
	_pit = EnemyPit.new(_arena.squad_ai.pit.roster, null)
	_pit.bounds = Rect2(MARK - Vector2(32, 32), Vector2(64, 64))
	_arena.rivet.pos = MARK + Vector2(15.1, 6)
	(_arena as GauntletCombat).note_roster(&"gauntlet", CAST)
	(_arena as GauntletCombat).wave_live = true
	for i: int in CAST.size():
		if NewFoes.is_kind(CAST[i]) and not NewFoes.on():
			continue
		var mark: Vector2 = MARK + ContactRoute.station(i)
		_stations.append(mark)
		_subjects.append(_arena.squad_ai.spawn_member(_arena, mark, CAST[i]))
	process_priority = -1000
	if OS.has_environment("GTAI_CONTACT_LOG"):
		var lens: ContactLens = ContactLens.new()
		if not lens.watch(host, _subjects, _route):
			_fail("cannot open GTAI_CONTACT_LOG")
			return
		add_child(lens)


func _process(_delta: float) -> void:
	if _frame >= ContactRoute.END:
		set_process(false)
		_session.close()
		get_tree().quit()
		return
	_route.at(_frame)
	if _route.cut:
		_floor.setup(_route, _stations)
	_arena.tick = _frame
	for i: int in _subjects.size():
		var h: Fighter = _subjects[i]
		var mind: SquadMind = _arena.squad_ai.mind_for(h)
		_route.drive(mind, h, _stations[i], _pit)
	var shift: Vector2 = (
		_subjects[0].pos - _stations[0] if _frame < ContactRoute.WALL else Vector2.ZERO
	)
	if _near:
		_arena.rivet.pos = MARK + shift + Vector2(-5.7, 3.2)
	_view.print_stage.place(MARK + shift + Vector2(0, -0.7))
	_view.print_stage.camera.force_update_scroll()
	_clock.complete_tick()
	_frame += 1
