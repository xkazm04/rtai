extends RefCounted
## Supersample only the 3D pass. Ink, labels and interaction coordinates stay in
## the original canvas. Offline frames allow a 2 × 2 resolve at 1280 × 800.
## Dense scenes can budget fewer extra 3D samples during play and timing.
## Do not displace a handheld budget or a scaling policy owned by the caller.

const MAX_PIXELS: float = 2560.0 * 1600.0
var _budget: float = MAX_PIXELS
var _window: Window
var _msaa: Viewport.MSAA
var _scale: float


static func scale_for(size: Vector2i, budget: float = MAX_PIXELS) -> float:
	if size.x <= 0 or size.y <= 0:
		return 1.0
	return clampf(sqrt(maxf(budget, 0.) / size.x / size.y), 1.0, 2.0)


static func offline() -> bool:
	return OS.get_environment("RTAI_FIELD_MODE") in ["review", "film"]


func mount(window: Window, budget: float = MAX_PIXELS) -> void:
	if _window or DeviceProfile.shared().is_handheld():
		return
	if window.scaling_3d_mode != Viewport.SCALING_3D_MODE_BILINEAR or window.use_taa:
		return
	if not is_equal_approx(window.scaling_3d_scale, 1.0):
		return
	_budget = budget
	if offline():
		_budget = MAX_PIXELS
	_window = window
	_scale = window.scaling_3d_scale
	_msaa = window.msaa_3d
	if _msaa == Viewport.MSAA_DISABLED:
		window.msaa_3d = Viewport.MSAA_2X
	@warning_ignore("return_value_discarded")
	window.size_changed.connect(_resize)
	_resize()


func release() -> void:
	if not is_instance_valid(_window):
		return
	_window.size_changed.disconnect(_resize)
	_window.scaling_3d_scale = _scale
	_window.msaa_3d = _msaa
	_window = null


func _resize() -> void:
	_window.scaling_3d_scale = scale_for(_window.size, _budget)
