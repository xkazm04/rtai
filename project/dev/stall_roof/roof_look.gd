extends "res://dev/gauntlet/gauntlet.gd"
## n45 stall-roof: the street fight with its picture, from a later wave on. Every drawn frame it
## asks of every body whose box meets a piece of cover: is the right one on top? The table at the
## end (and the ticks of the first spells) come out with the switch off and on alike.
##   node tools/dev/run.mjs project/dev/stall_roof/roof_look.tscn --windowed --fixed-fps=60
##     --seed=300 --bot=average --pick-view --pick-hold=0 [--roof-wave=5] [--roof-end=3000]
##     [--roof-blind=on: count only, nothing is drawn]

const OWN: PackedStringArray = ["--roof-wave", "--roof-end", "--roof-blind"]
## The least part of a body's box that has to lie on the card to count.
const PART: float = 0.2

var _seen: Dictionary[String, int] = {}
var _told: Dictionary[String, int] = {}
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
	_judge(view.print_stage.actor_layer())
	if _end > 0 and session.tick() >= _end:
		_end = 0
		get_tree().quit(0)


func _exit_tree() -> void:
	Log.info("roof", "look seed %d: %s" % [run.seed, JSON.stringify(_seen)])
	super._exit_tree()


func _judge(layer: CanvasLayer) -> void:
	var sorter: RigDepthSort = RigDepthSort.on(layer)
	if sorter == null:
		return
	var front: PropOcclusion = layer.get_node_or_null(^"gauntlet_prop_front") as PropOcclusion
	var again: Array[ArenaStation.Prop] = []
	if front != null:
		for h: PropOcclusion.Hit in front._hits:
			again.append(h.prop)
	var floor_view: Node2D = view.stage_view
	for block: GauntletSegment in session.street.window:
		for p: ArenaStation.Prop in block.station.props:
			var card: Rect2 = GauntletFrontage.px(GauntletLandmarks.card_rect(block, p))
			if not card.has_area():
				continue
			var far_px: float = (p.at.y - p.size.y * 0.5) * Ink.PX_PER_M
			for rig: CutRig in sorter.frame_rigs:
				_one(rig, floor_view, card, far_px, front if again.has(p) else null)


## `on_top`: the node that has drawn this card again this frame (null: it lies on the floor).
func _one(rig: CutRig, at: Node2D, card: Rect2, far_px: float, on_top: PropOcclusion) -> void:
	var feet: Vector2 = at.to_local(rig.global_position)
	var up: Vector2 = ViewMode.shared().lift_px(1.0) * RigCastShadows.BODY_IN_HIPS
	var head: Vector2 = at.to_local(
		rig.global_position + up * RigCastShadows.hip_px(rig) / SimConst.PX_PER_M
	)
	var meets: Rect2 = PropLying.patch(at, rig, feet, head, card)
	if meets.get_area() < PART * PropLying.patch(at, rig, feet, head, card.grow(1e5)).get_area():
		return
	var who: String = "Rivet" if rig.plan.art_dir == "rivet" else "foe"
	who = "dead" if rig.dead else who
	var behind: bool = feet.y < far_px
	var over: bool = on_top == null or RigDepthSort.eff_z(rig) > on_top.z_index
	var key: String = (
		"%s %s %s" % [who, "behind" if behind else "before", "over" if over else "under"]
	)
	_seen[key] = _seen.get(key, 0) + 1
	var spell: String = "%s #%d" % [key, rig.get_instance_id() % 10007]
	_told[spell] = _told.get(spell, 0) + 1
	if _told[spell] == 20 and behind:
		Log.info("roof", "tick %d: %s for 20 frames" % [session.tick(), spell])
