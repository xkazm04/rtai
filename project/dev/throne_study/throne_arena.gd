extends ArenaGame
## The existing King arena with a single different paint call. Enter with --boss=king.

const NEEDS_WINDOW: bool = true


func _ready() -> void:
	super._ready()
	if ViewMode.shared().is_flat():
		Log.info("throne", "straight down keeps the original car")
		return
	var actors: Node = view.print_stage.actor_layer() if view.print_stage != null else view
	for actor: Node in actors.get_children():
		var king: KingBodyView = actor as KingBodyView
		if king != null:
			var stage: ThroneStage = ThroneStage.new()
			king.add_child(stage)
			king.car_shell = stage.paint
			Log.info("throne", "orthographic car on King")
			return
	Log.warn("throne", "no King here, launch with --boss=king")
