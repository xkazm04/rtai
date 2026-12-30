class_name KrumpWeight
extends RefCounted
## n43 weight (render only, --weight-n43): the command suit (and the general, on foot) as one
## body: dome, epaulettes, fists, belt and boots travel from one cell to the next (PoseCarry).
## Both are painted straight into KrumpBodyView's body node, whose own transform already leans,
## squashes and throws him; the carry works on what is seen, so a jump there travels too.

var _carry: PoseCarry = null
var _host: Node2D = null
var _tick: int = -1
var _now: int = 0
var _kind: PoseBeat.Kind = PoseBeat.Kind.REST
var _ground: Vector2 = Vector2.ZERO
var _walk: String = ""
var _was: String = ""
var _goal: Texture2D = null
var _goal_line: int = 0


## Null with the flag off.
static func make(body: StringName, host: Node2D, walk: String) -> KrumpWeight:
	if not WeightFlag.on():
		return null
	var w: KrumpWeight = KrumpWeight.new()
	w._carry = PoseCarry.new(body)
	w._carry.rim_ink = BossView.INK_INK
	w._host = host
	w._walk = walk
	return w


## Is `cell` (sheet, line) one of the suit's drawings of a blow taken?
static func thrown(cell: Vector2i) -> bool:
	if cell.x == KrumpSuitSheet.Sheet.REELS:
		return true
	return cell == Vector2i(KrumpSuitSheet.Sheet.HURT, KrumpSuitSheet.Hurt.STAGGER)


## A cell's pixel to where `draw_texture_rect_region` would put it.
static func fit(dest: Rect2, src: Rect2) -> Transform2D:
	return Transform2D(0.0, dest.size / src.size, 0.0, dest.position)


## Before the body is drawn: the fight's beat, and the cell of the blow about to land.
func read(f: BossFight, hurt: bool, goal: Texture2D, line: int) -> void:
	_now = f.now()
	_kind = PoseBeat.of(f, hurt)
	_ground = KrumpDraw.px(f.body.pos)
	_goal = goal if PoseBeat.sets_out(f) else null
	_goal_line = line
	var rimmed: bool = hurt and _carry.body == &"general"  # the rim his own draw gives those rows
	_carry.rim = KrumpGeneral.RIM_PX if rimmed and BossPoseFlag.on() else 0.0


## Follows the cell `src` of `sheet`, whose pixels land on the host by `place`, and draws it bent.
## False: nothing travels, the caller draws the cell as it is.
func draw(ci: CanvasItem, sheet: Texture2D, src: Rect2, place: Transform2D, tint: Color) -> bool:
	if not hosts(ci):
		return false
	follow(sheet, src, place)
	return paint(ci, tint)


## False: the empty suit, left where it stood.
func hosts(ci: CanvasItem) -> bool:
	return ci == _host


func follow(sheet: Texture2D, src: Rect2, place: Transform2D) -> void:
	var seen: Transform2D = Transform2D(0.0, -_ground) * _host.transform * place
	var cell: Vector2i = Vector2i((src.position / src.size).round())
	var d: PoseDrawing = PoseDrawing.make(sheet, cell, seen)
	var ahead: PoseDrawing = d.other(Vector2i(cell.x, _goal_line), _goal) if _goal != null else null
	var ticks: int = 0 if _tick < 0 else maxi(_now - _tick, 0)
	_tick = _now
	var strides: bool = d.path == _walk and _was == _walk  # four drawings a stride: flow them
	_was = d.path
	_carry.follow(d, PoseBeat.Kind.STEP if strides else _kind, ticks, ahead)


## How far limb `mark` still is from its place in the drawing (px of the host).
func off(mark: int) -> Vector2:
	var all: PackedVector2Array = _carry.offsets()
	if mark >= all.size():
		return Vector2.ZERO
	return _host.transform.affine_inverse().basis_xform(all[mark])


func paint(ci: CanvasItem, tint: Color) -> bool:
	var back: Transform2D = _host.transform.affine_inverse() * Transform2D(0.0, _ground)
	return _carry.draw(ci.get_canvas_item(), back, PackedColorArray([tint]))
