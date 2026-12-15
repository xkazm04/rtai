class_name KronkTransfer
extends RefCounted
## Render-only release from a planted attack. The front pad carries the weight.
## The rear boot folds in, then the matching walk cel takes over at that pad.
## Positions are in the unmirrored 288 px sheet, measured on the last nine rows
## of the bearing sole. Front and back views plant the near (left) boot.

const FLAG: String = "--kronk-n41"
const PASS: int = 5
const END: int = 13
const LUNGE: Array[Vector2] = [
	Vector2(88, 272), Vector2(217, 269), Vector2(209, 258), Vector2(207, 237), Vector2(91, 263)
]
const WIDE: Array[Vector2] = [
	Vector2(67, 272), Vector2(220, 254), Vector2(197, 258), Vector2(213, 243), Vector2(73, 263)
]
const WALK: Array[Vector2] = [
	Vector2(107, 273), Vector2(210, 262), Vector2(194, 259), Vector2(207, 237), Vector2(107, 264)
]

var plant_px: Vector2
var gather_px: Vector2
var age: int = END
var _pose: StringName = &""
var _source: StringName = &""
var _at: Vector2
var _face: int = -1
var _start: int = 0
var _bias: int = 0


func step(pose: StringName, pos: Vector2, facing: Vector2, row: int, ticks: int) -> void:
	var col: int = KronkBodyView.column(facing)
	var face: int = col + (5 if facing.x < -0.3 else 0)
	if pose != &"" or face != _face:
		age = END
		_bias = 0
	elif _pose == KronkLegPose.LUNGE or _pose == KronkLegPose.WIDE:
		_source = _pose
		age = 0
		_start = KronkGait.WIDE[col] if col != 4 else 0
		_bias = _start - row
	else:
		age = mini(END, age + ticks)
	if pose != &"":
		_at = pos
	_face = face
	_pose = pose


## Preserve the gait's distance clock and footfall events. Only the displayed
## row is rephased. A turn, hop, new tell or hit always wins immediately.
func frame(row: int) -> int:
	if age <= PASS:
		return _start
	return posmod(row + _bias, KronkGait.FRAMES)


func anchor(pos: Vector2, scale_px: float) -> Vector2:
	var col: int = _face % 5
	var planted: Vector2 = LUNGE[col] if _source == KronkLegPose.LUNGE else WIDE[col]
	var diff: Vector2 = planted - WALK[col]
	if _face >= 5:
		diff.x = -diff.x
	return (diff * scale_px + KronkDraw.px(_at - pos)).limit_length(48.0)


func apply(trunk: KronkTrunk, pos: Vector2, scale_px: float) -> void:
	trunk.transfer = self
	if age >= END:
		return
	var weight: float = sin(PI * float(age) / END)
	trunk.dip_px += 13.0 * weight
	trunk.lean_px.x += (-1.0 if trunk.flip else 1.0) * 9.0 * weight
	if age >= PASS:
		var blend: float = smoothstep(float(PASS), float(END), float(age))
		trunk.feet_px = anchor(pos, scale_px).lerp(trunk.feet_px, blend)
		return
	trunk.leg_pose = KronkLegPose.sheet(_source)
	plant_px = KronkDraw.px(_at - pos).limit_length(32.0)
	var near_left: bool = trunk.view == 0 or trunk.view == 4
	var left: bool = near_left != trunk.flip
	var k: float = smoothstep(0.0, float(PASS), float(age))
	gather_px = Vector2(-1.0 if left else 1.0, -0.53) * k * 36.0


## Two joined panels. The seam runs through the gap between the boots.
## Hold the upper edge under the hip, bringing only the free ankle forward.
func draw_pass(trunk: KronkTrunk, ci: CanvasItem, src: Rect2, dst: Rect2) -> void:
	var tex: Texture2D = trunk.leg_pose
	var near: float = (src.end.x if trunk.flip else src.position.x) / tex.get_width()
	var far: float = (src.position.x if trunk.flip else src.end.x) / tex.get_width()
	var middle: float = (near + far) * 0.5
	var top: Vector2 = dst.position + Vector2.DOWN * trunk.dip_px
	var bot: Vector2 = Vector2(dst.position.x, dst.end.y) + plant_px
	var half: Vector2 = Vector2.RIGHT * dst.size.x * 0.5
	var c: Color = trunk.shade
	var l: Vector2 = gather_px if gather_px.x > 0.0 else Vector2.ZERO
	var r: Vector2 = gather_px if gather_px.x < 0.0 else Vector2.ZERO
	var uv: PackedVector2Array = [
		Vector2(near, 0), Vector2(middle, 0), Vector2(middle, 1), Vector2(near, 1)
	]
	ci.draw_polygon([top, top + half, bot + half, bot + l], [c, c, c, c], uv, tex)
	uv = [Vector2(middle, 0), Vector2(far, 0), Vector2(far, 1), Vector2(middle, 1)]
	ci.draw_polygon(
		[top + half, top + half * 2, bot + half * 2 + r, bot + half], [c, c, c, c], uv, tex
	)
	var hip: Vector2 = top + half + Vector2.DOWN * dst.size.y * KronkTrunk.HIP_K
	trunk.torso_on(ci, hip, dst.size.x / KronkTrunk.SHEET_CELL)
