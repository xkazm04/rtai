extends "res://dev/gauntlet/gauntlet.gd"
## n45 stall-roof: the street fight with its picture, from a later wave on. Every drawn frame it
## asks of every body whose box meets a piece of cover: is the right one on top (RoofJudge)? The
## table at the end (and the ticks of the first spells) come out with the switch off and on alike.
##   node tools/dev/run.mjs project/dev/stall_roof/roof_look.tscn --windowed --fixed-fps=60
##     --seed=300 --bot=average --pick-view --pick-hold=0 [--roof-wave=5] [--roof-end=3000]
##     [--roof-blind=on: count only, nothing is drawn]

const OWN: PackedStringArray = ["--roof-wave", "--roof-end", "--roof-blind"]

var _judge: RoofJudge = RoofJudge.new()
var _wrecks: RoofWrecks = RoofWrecks.new()
var _end: int = 0


func _invalid_arg(args: ArenaArgs) -> String:
	return invalid_flag(args, KNOWN_FLAGS + OWN)


func _arrange(args: ArenaArgs) -> void:
	var from: WaveCase = WaveCase.new()
	from.start_wave = args.text("--roof-wave", "5").to_int()
	from.skip_waves(session.stage, run)
	_end = args.text("--roof-end", "3000").to_int()
	process_priority = 200
	RenderingServer.render_loop_enabled = args.text("--roof-blind") != "on"


func _process(_delta: float) -> void:
	super._process(0.0)
	if session == null or view == null or view.print_stage == null:
		return
	_look(view.print_stage.actor_layer())
	if _end > 0 and session.tick() >= _end:
		_end = 0
		get_tree().quit(0)


func _exit_tree() -> void:
	var state: String = session.world.loop().state_hash().left(10)
	var told: Array = [run.seed, session.tick(), state, JSON.stringify(_judge.seen)]
	Log.info("roof", "look seed %d, %d ticks, state %s: %s" % told)
	Log.info("roof", "wrecks %s %s" % [JSON.stringify(_wrecks.seen), _wrecks.spells])
	super._exit_tree()


func _look(layer: CanvasLayer) -> void:
	_wrecks.begin(layer, session)
	var sorter: RigDepthSort = _judge.begin(layer, view.stage_view, session.tick())
	if sorter == null:
		return
	for block: GauntletSegment in session.street.window:
		for p: ArenaStation.Prop in block.station.props:
			var card: Rect2 = GauntletFrontage.px(GauntletLandmarks.card_rect(block, p))
			if card.has_area():
				_judge.piece(p, card, p.at.y - p.size.y * 0.5, sorter.frame_rigs)
				_wrecks.piece(p, card)
