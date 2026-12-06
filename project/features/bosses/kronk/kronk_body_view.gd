class_name KronkBodyView
extends BossView
## Kronk in the arena (found by BossView.make at this path). A placeholder body from existing
## machine parts, built big: the war machine's planted walk sheet, scaled up and rusted, under a
## drawn crane boom with the magnet disc, a claw arm, the scrap halo, the scrap heaps and the
## hooded cultists (KronkDraw). The framework's BossTellView still draws every attack's zone.
## Render only (SIM-03): reads the fight each frame.

const SHEET: String = "res://features/characters/art/view/p55/war_machine_planted8_armed_walk.png"
const CELL: int = 288
const FRAMES: int = 8
## The sheet's columns: front, front three-quarter, side, back three-quarter, back.
const COLS: int = 5
const BODY_SCALE: float = 2.4
## The body's ground point (between the feet) sits this far up from the cell's bottom edge (px
## in the sheet): the rings and fans are centred there.
const FEET_PX: float = 66.0
const RUST: Color = Color(1.0, 0.62, 0.36)
const HURT_FLASH: int = 5
## Metres walked per walk frame.
const STRIDE_M: float = 0.55

var _sheet: Texture2D = null
var _ground: Node2D = Node2D.new()
var _air: Node2D = Node2D.new()
var _paint: KronkDraw = KronkDraw.new()
var _walked: float = 0.0
var _last: Vector2 = Vector2.INF


func _ready() -> void:
	if ResourceLoader.exists(SHEET):
		_sheet = load(SHEET) as Texture2D
	_ground.z_index = -1
	_air.z_index = 2
	add_child(_ground)
	add_child(_air)
	var errs: Array[Error] = [_ground.draw.connect(_draw_ground), _air.draw.connect(_draw_air)]
	assert(errs.all(func(e: Error) -> bool: return e == OK))


func moves() -> KronkMoves:
	return fight.moves as KronkMoves


func _process(_delta: float) -> void:
	super._process(0.0)  # the base reads no delta (render only)
	if fight == null:
		return
	if blood != null and moves() != null:  # scrap is metal: sparks and oil, never red
		for b: Fighter in moves().halo.list():
			blood.victims.robot_ids[b.id] = true
	if _last != Vector2.INF:
		_walked += fight.body.pos.distance_to(_last)
	_last = fight.body.pos
	_ground.queue_redraw()
	_air.queue_redraw()


func _draw() -> void:
	if fight == null:
		return
	var at: Vector2 = KronkDraw.px(fight.body.pos)
	var down: bool = fight.state in [BossFight.State.DOWN, BossFight.State.DEFEATED]
	if _sheet == null:
		draw_circle(at, fight.body.radius_m * KronkDraw.PX, KronkDraw.INK)
	else:
		var size: Vector2 = Vector2.ONE * CELL * BODY_SCALE
		var col: int = column(fight.body.facing)
		var flip: bool = fight.body.facing.x < -0.3
		var row: int = int(_walked / STRIDE_M) % FRAMES
		var src: Rect2 = Rect2(col * CELL, row * CELL, CELL, CELL)
		var top_left: Vector2 = at - Vector2(size.x * 0.5, size.y - FEET_PX * BODY_SCALE)
		var dst: Rect2 = Rect2(top_left, size)
		if flip:
			dst = Rect2(top_left, Vector2(-size.x, size.y))  # a negative width mirrors in place
		var tint: Color = RUST.darkened(0.5) if down else RUST
		if fight.now() - fight.body.hurt_tick < HURT_FLASH:
			tint = Color(1.5, 1.1, 0.8)
		draw_texture_rect_region(_sheet, dst, src, tint)
	for c: BossFight in standing_adds():
		_paint.cultist(self, c)


## The sheet column for a facing: 0 toward the camera (down the screen) .. 4 away from it.
static func column(facing: Vector2) -> int:
	var up: float = -facing.y  # 1 = away from the camera
	return clampi(roundi((up + 1.0) * 0.5 * float(COLS - 1)), 0, COLS - 1)


func _draw_ground() -> void:
	if fight == null or moves() == null:
		return
	_paint.heaps(_ground, moves().solids())
	_paint.pull(_ground, fight, moves(), arena.rivet.pos if arena != null else Vector2.INF)


func _draw_air() -> void:
	if fight == null or moves() == null:
		return
	_paint.arms(_air, fight)
	_paint.halo(_air, fight, moves().halo)
