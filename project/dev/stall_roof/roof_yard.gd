extends "res://dev/survival/survival.gd"
## n45 survival-roof: the yard's fight with its picture, asked every frame as roof_look asks the
## street's: who is painted over a piece he stands behind, who under one he stands before, and which
## dead man lies on a side wall.
##   node tools/dev/run.mjs project/dev/stall_roof/roof_yard.tscn --windowed --fixed-fps=60
##     --seed=3 --bot=average --pick-view --pick-hold=0 [--roof-end=3000] [--roof-blind=on]

const OWN: PackedStringArray = ["--roof-end", "--roof-blind"]

var _judge: RoofJudge = RoofJudge.new()
var _end: int = 0


func _own_flags() -> PackedStringArray:
	return KNOWN_FLAGS + OWN


func _arrange() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_end = args.text("--roof-end", "3000").to_int()
	process_priority = 200
	RenderingServer.render_loop_enabled = args.text("--roof-blind") != "on"


func _process(_delta: float) -> void:
	if session == null or view == null or view.print_stage == null:
		return
	_look(view.print_stage.actor_layer())
	if _end > 0 and (session.tick() >= _end or waves.done):
		_end = 0
		get_tree().quit(0)


func _exit_tree() -> void:
	if session != null:
		var state: String = session.world.loop().state_hash().left(10)
		var told: Array = [run.seed, session.tick(), state, JSON.stringify(_judge.seen)]
		Log.info("roof", "yard seed %d, %d ticks, state %s: %s" % told)
	super._exit_tree()


func _look(layer: CanvasLayer) -> void:
	var sorter: RigDepthSort = _judge.begin(layer, view.stage_view, session.tick())
	if sorter == null:
		return
	_judge.out_of(layer, session.interior, sorter.frame_rigs)
	for p: ArenaStation.Prop in session.stations.stations[0].props:
		var r: Rect2 = Rect2(Ink.px(p.at - p.size * 0.5), p.size * Ink.PX_PER_M)
		if p.kind == "wall_high" and p.size.y > p.size.x:
			continue  # nobody stands behind it
		var card: Rect2 = ArenaPropCards.stand_rect(p.kind, r)
		if not card.has_area():
			var up: float = ViewMode.shared().lift_px(ArenaFloorView.PROP_H_M[p.kind]).y
			card = Rect2(r.position + Vector2(0.0, up), r.size - Vector2(0.0, up))
		_judge.piece(p, card, p.at.y - p.size.y * 0.5, sorter.frame_rigs)
