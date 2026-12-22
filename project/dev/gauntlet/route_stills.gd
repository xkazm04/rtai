extends Node
## n43 run stills (windowed, dev): the choice of the road over the live street, three columns of
## one seed's map: after wave 1 (three ways), mid act (a lane at the edge, two ways) and past the
## boss. Writes <out>/route_<n>_<w>x<h>.png and quits; the size is the engine's --resolution.
## node tools/dev/run.mjs route_stills --windowed -- --out=<abs dir> --seed=3

const KNOWN_FLAGS: PackedStringArray = ["--out", "--seed"]
const NEEDS_WINDOW: bool = true
## wave cleared, lane walked, way under the hand.
const SHOTS: Array[Vector3i] = [Vector3i(1, 0, 1), Vector3i(3, 0, 0), Vector3i(7, 1, 2)]

var _out: String = ""


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse(OS.get_cmdline_user_args())
	_out = args.text("--out")
	if _out.is_empty() or DirAccess.make_dir_recursive_absolute(_out) != OK:
		get_tree().quit(2)
		return
	RouteTable.mode = &"on"
	var run: GauntletRun = GauntletRun.new()
	run.seed = args.text("--seed", "3").to_int()
	var session: GauntletSession = GauntletSession.open_street(
		Events, Data, run, GauntletPilot.new()
	)
	var waves: RouteWaves = GauntletWaves.attach(session, run, GauntletPilot.new(), 0) as RouteWaves
	waves.manual_picks = true
	var street: GauntletView = GauntletView.new(session.street)
	street.px_per_m = 32.0
	street.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(street)
	street.hud_view.visible = false
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = RenderLayers.canvas(&"hud")
	add_child(layer)
	var view: RouteChoiceView = RouteChoiceView.new()
	view.waves = waves
	layer.add_child(view)
	for shot: Vector3i in SHOTS:
		_walk(waves, run, shot)
		view.present(waves.ways)
		(view._cards.get_child(shot.z) as Button).grab_focus()
		await _save("route_%d" % shot.x)
	session.close()
	get_tree().quit(0)


## Walks the map to `shot`: lane shot.y in every column up to wave shot.x.
func _walk(waves: RouteWaves, run: GauntletRun, shot: Vector3i) -> void:
	run.route.clear()
	for wave: int in range(1, shot.x + 1):
		var column: Array[RouteBlock] = waves.map.column(wave)
		waves.here = column[mini(shot.y, column.size() - 1)]
		if wave > 1:
			run.route.append(waves.here.to_dict())
	run.wave = shot.x
	var lane: int = -1 if waves.map.column(shot.x).size() == 1 else waves.here.lane
	waves.ways = waves.map.reach(shot.x + 1, lane)


func _save(stem: String) -> void:
	await get_tree().create_timer(0.6).timeout  # the cards rise in 0.26 s
	await RenderingServer.frame_post_draw
	var img: Image = get_viewport().get_texture().get_image()
	var path: String = _out.path_join("%s_%dx%d.png" % [stem, img.get_width(), img.get_height()])
	if img.save_png(path) == OK:
		Log.info("stills", path)
	else:
		Log.error("stills", "cannot save %s" % path)
