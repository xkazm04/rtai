class_name SurvivalLook
extends Node
## n45 survival-look on the entry (--survival-look-n45): the camera that stops at the yard's edge,
## the mouse that aims from where Rivet then stands, and an end one can read: his fall plays, a
## card says what brought him down, and one key plays again. A run started straight from the play
## page has all of it, and Esc, as one from the test menu does.

var session: SurvivalYard
var view: CollectCallView
## The fall, the card and one key for the next round.
var ending: RunEnd
var _camera: SurvivalCamera


## null with the switch off.
static func attach(
	p_mode: Node, p_session: SurvivalYard, p_view: CollectCallView, p_bot: bool
) -> SurvivalLook:
	var camera: SurvivalCamera = SurvivalCamera.shipped()
	if camera == null:
		return null
	var out: SurvivalLook = SurvivalLook.new()
	out._camera = camera
	out.session = p_session
	out.view = p_view
	out.process_priority = -1  # before the view places its camera
	p_mode.add_child(out)
	out.ending = RunEnd.attach(p_mode, p_session, p_bot)
	return out


func _process(_delta: float) -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	view.focus = _camera.centre(_rivet(), session.interior, size, view.px_per_m, _k())


## Rivet on the screen (px): LiveInput's aim origin.
func origin_px() -> Vector2:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var eye: Vector2 = view.focus if view.focus.is_finite() else _rivet()
	return SurvivalCamera.on_screen(_rivet(), eye, size, view.px_per_m, _k())


func _rivet() -> Vector2:
	return session.stage.arena.rivet.pos


func _k() -> float:
	return ViewMode.shared().ground_k()
