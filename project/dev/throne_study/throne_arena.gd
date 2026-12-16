extends ArenaGame
## Check the King arena's active car renderer. Enter with --boss=king.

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
			var mesh: bool = king.car_shell.is_valid()
			Log.info("throne", "orthographic car on King" if mesh else "painted car on King")
			return
	Log.warn("throne", "no King here, launch with --boss=king")
