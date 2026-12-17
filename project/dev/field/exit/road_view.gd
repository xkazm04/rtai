extends ExitRoad04
## Cache frames on half-metre knots for drawing only. The
## drive model still owns its exact centre, lane and collision coordinates.
const FIRST := -31
const LAST := 3061
const RUN := (LAST - FIRST) * 2 + 1
const BRANCH := 841
var _frames: Array[Transform3D] = []
var _right := PackedVector3Array()


func _init() -> void:
	super()
	for s: int in range(FIRST * 2, LAST * 2 + 1):
		_record(.5 * s, 0)
	for side: int in [-1, 1]:
		for s: int in range(2240, 3081):
			_record(.5 * s, side)


func _record(s: float, route: int) -> void:
	var axis: Transform3D = super.frame(s, route, 0.)
	_frames.append(axis)
	var scale: float = width(s) / EDGE if route else 1.
	var bearing: float = heading(s)
	var bank: float = sin(-bend(s, route) * .124)
	var lateral := Vector3(cos(bearing) * scale, bank, sin(bearing) * scale)
	@warning_ignore("return_value_discarded")
	_right.append(lateral)


func frame(s: float, side: int = 0, x: float = 0.) -> Transform3D:
	if s < FIRST or s >= LAST or (side and (s < FORK or s >= JOIN)):
		return super.frame(s, side, x)
	var lower: int = floori(s * 2.)
	var i: int = lower - FIRST * 2
	if side:
		i = RUN + lower - int(FORK) * 2 + (BRANCH if side > 0 else 0)
	var t: float = s * 2. - lower
	var view: Transform3D = _frames[i]
	var right: Vector3 = _right[i]
	if t > .0:
		view = view.interpolate_with(_frames[i + 1], t)
		right = right.lerp(_right[i + 1], t)
	view.origin += x * right
	return view
