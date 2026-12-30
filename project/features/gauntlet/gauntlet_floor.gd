class_name GauntletFloor
extends ArenaFloorView
## Street paint under the arena's solid props. Only a change in the retained blocks invalidates
## the floor between view-mode changes. The camera and actors use the same metre coordinates.

var street: GauntletStreet
var blocks: GauntletFloorBlocks = GauntletFloorBlocks.new()
var _previous_solid: Callable
var _ahead: GauntletBlockAhead = GauntletBlockAhead.new()


func _ready() -> void:
	super._ready()
	_previous_solid = StreetDeadPlan.solid
	StreetDeadPlan.solid = street.pose_solid_px
	@warning_ignore("return_value_discarded")
	street.window_changed.connect(_window_changed)


func _exit_tree() -> void:
	if street != null and StreetDeadPlan.solid == street.pose_solid_px:
		StreetDeadPlan.solid = _previous_solid


func _draw() -> void:
	super._draw()
	_ahead.step(street)


func _window_changed() -> void:
	if _static != null:
		_static.queue_redraw()


func _ground(ci: CanvasItem, arena: ArenaStage) -> void:
	var first: GauntletSegment = street.window[0]
	if is_zero_approx(first.start_x):
		# Beyond the street's closed west gate, the city still fills the camera at spawn.
		ci.draw_set_transform(Ink.px(Vector2(-first.length_m, 0.0)))
		GauntletFrontage.draw(ci, first)
		ci.draw_set_transform(Vector2.ZERO)
	# _install appends the west gate after all retained station props.
	ArenaFloorStatic.barrier(ci, GauntletFrontage.px(arena.walls.boxes[-1]))
	blocks.sync(ci as Node2D, street.window, arena)  # d40: each block's paint held, drawn once
