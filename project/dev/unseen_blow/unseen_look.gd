extends "res://dev/gauntlet/gauntlet.gd"
## n45 unseen-blow (windowed): the gauge's fight to look at, from --look-wave on. With
## --look-boxes=on the counter's own boxes lie over the picture, so its sizes can be judged: ink =
## to be seen, white = more than half hidden (UnseenSight), a thick one = his arm is up (TellState).
##   node tools/dev/run.mjs project/dev/unseen_blow/unseen_look.tscn --windowed --seed=313
##     --bot=average --pick-view [--look-wave=5] [--look-boxes=on]

const OWN: PackedStringArray = ["--look-wave", "--look-boxes"]

var _wave: int = 5
var _boxes: bool = false


func _invalid_arg(args: ArenaArgs) -> String:
	_wave = args.text("--look-wave", "5").to_int()
	_boxes = args.text("--look-boxes") == "on"
	var rest: ArenaArgs = ArenaArgs.new()
	for flag: String in args.values:
		if flag not in OWN:
			rest.values[flag] = args.values[flag]
	return super._invalid_arg(rest)


func _arrange(_args: ArenaArgs) -> void:
	var case: WaveCase = WaveCase.new()
	case.start_wave = _wave
	case.skip_waves(session.stage, run)


func _open_view(film: bool) -> void:
	super._open_view(film)
	if not _boxes:
		return
	var over: Node2D = Node2D.new()
	over.z_index = 4000
	view.print_stage.actor_layer().add_child(over)
	@warning_ignore("return_value_discarded")
	over.draw.connect(_draw_boxes.bind(over))
	@warning_ignore("return_value_discarded")
	get_tree().process_frame.connect(over.queue_redraw)


func _draw_boxes(over: Node2D) -> void:
	var arena: CombatArena = session.stage.arena
	for h: Fighter in arena.hostiles:
		if not h.alive() or h.brain_owned or not arena.squad_ai.minds.has(h.id):
			continue
		var seen: UnseenSight.Seen = UnseenSight.look(h, arena)
		var ink: Color = Color.WHITE if seen.open() <= 0.5 else Ink.INK
		var tells: bool = TellState.of_foe(h, arena).doing == TellState.Doing.TELL
		_box(over, UnseenSight.own_box(h, arena), ink, 8.0 if tells else 3.0)
		for car: Rect2 in UnseenSight.cars_over(h, arena):
			_box(over, car, Color.WHITE, 2.0)
	_box(over, UnseenSight.box(arena.rivet.pos, UnseenSight.RIVET), Ink.INK, 2.0)


## Screen metres back to the layer's own ground pixels.
func _box(over: Node2D, r: Rect2, ink: Color, width: float) -> void:
	var k: Vector2 = Vector2(1.0, 1.0 / UnseenSight.GROUND_K) * SimConst.PX_PER_M
	over.draw_rect(Rect2(r.position * k, r.size * k), ink, false, width)
