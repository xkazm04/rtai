class_name RivetSlamMark
extends Node2D
## n43 claw: what the slam leaves. A short chop from over the dome to the claw while it falls, and
## where it lands a few ink cracks and a puff of dust that are gone in half a second. A child of
## RivetSwipeView, which draws nothing sideways for a slam. Render only.

const REACH_M: float = 0.95
const TOP_M: float = 2.3
const CHOP_TICKS: int = 5
const CRACK_TICKS: int = 34
const CRACKS: int = 7
const WIDTH_PX: float = 7.0

var _rigs: CharacterRigs
var _rivet_id: int
var _at: Vector2
var _top: Vector2
var _tick: int = -1000
var _was: bool = false
var _chop: bool = true  # not across a man he has just seized
var _ground: Node2D
var _dust: RobotDeathArt


static func make(rigs: CharacterRigs, rivet_id: int) -> RivetSlamMark:
	var m: RivetSlamMark = RivetSlamMark.new()
	m._rigs = rigs
	m._rivet_id = rivet_id
	m.process_priority = 13
	return m


func _ready() -> void:
	_ground = Node2D.new()
	_ground.z_index = -70  # under every figure of the rigs' band
	add_child(_ground)
	_dust = RobotDeathArt.on(_ground, SimConst.PX_PER_M, 43)
	@warning_ignore("return_value_discarded")
	_ground.draw.connect(_cracks)


func _process(_delta: float) -> void:
	var rig: CutRig = _rigs.rig_for(_rivet_id)
	var down: bool = rig != null and RivetBlow.falls(rig)
	down = down and RivetBlow.row(rig) == RivetBlow.Row.DOWN
	if down and not _was:
		var aim: Vector2 = Vector2.from_angle(rig.face_to)
		aim.y *= ViewMode.shared().ground_k()
		_at = rig.global_position + aim * REACH_M * SimConst.PX_PER_M
		_top = rig.global_position + Vector2(aim.x * 6.0, -TOP_M * SimConst.PX_PER_M)
		_tick = _rigs.ticks_stepped
	_was = down
	visible = age() < CRACK_TICKS
	_chop = rig != null and not RivetClawSheet.shows(rig.head_card, RivetClawSheet.GRAB)
	if visible:
		queue_redraw()
		_ground.queue_redraw()


func age() -> int:
	return _rigs.ticks_stepped - _tick


## The chop: a blade of cream from the dome's top to the claw, thin at the top, gone in 5 ticks.
func _draw() -> void:
	if age() >= CHOP_TICKS or not _chop:
		return
	var a: Vector2 = to_local(_top.lerp(_at, age() / float(CHOP_TICKS) * 0.8))
	var b: Vector2 = to_local(_at)
	var bow: Vector2 = (b - a).orthogonal().normalized() * -9.0 * (1.0 if b.x >= a.x else -1.0)
	var fill: PackedVector2Array = PackedVector2Array([a])
	var back: PackedVector2Array = PackedVector2Array()
	for i: int in range(1, 9):
		var u: float = i / 8.0
		var p: Vector2 = a.lerp(b, u) + bow * sin(u * PI)
		var w: Vector2 = bow.normalized() * WIDTH_PX * pow(u, 1.4) * (1.0 - age() / 6.0)
		@warning_ignore("return_value_discarded")
		fill.append(p + w)
		@warning_ignore("return_value_discarded")
		back.insert(0, p - w * 0.4)
	fill.append_array(back)
	if not Geometry2D.triangulate_polygon(fill).is_empty():
		draw_colored_polygon(fill, RivetSwipeView.CREAM)
	draw_polyline(fill, RobotDeathArt.INK, 1.5, true)


func _cracks() -> void:
	var t: float = float(age())
	var at: Vector2 = _ground.to_local(_at)
	_dust.dust(at, age(), 0.55)
	var fade: float = 1.0 - smoothstep(CRACK_TICKS * 0.55, float(CRACK_TICKS), t)
	var grow: float = smoothstep(-1.0, 3.0, t)
	for i: int in CRACKS:
		var turn: float = TAU * (i + RobotDeathArt.hash01(_tick, i) * 0.7) / CRACKS
		var run: float = (0.35 + 0.4 * RobotDeathArt.hash01(_tick, i + 20)) * grow
		var line: PackedVector2Array = PackedVector2Array()
		for k: int in 4:
			var bend: float = turn + (RobotDeathArt.hash01(_tick, i * 4 + k) - 0.5) * 0.9
			var step: Vector2 = Vector2(cos(bend), sin(bend) * ViewMode.shared().ground_k())
			@warning_ignore("return_value_discarded")
			line.append(at + step * run * SimConst.PX_PER_M * (0.25 + 0.25 * k))
		_ground.draw_polyline(line, Color(RobotDeathArt.INK, 0.9 * fade), 2.2 - 0.2 * (i % 3), true)
