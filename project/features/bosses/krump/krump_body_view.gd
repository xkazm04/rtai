class_name KrumpBodyView
extends BossView
## General Krump in the arena (found by BossView.make at this path). A placeholder body from
## existing art, fight first (boss-duels night): the SUIT is the war machine's walk sheet at
## command-suit size in parade olive, with a glass cockpit, the medal shield on his front and the
## megaphone rings; the GENERAL of the last stand is the sergeant sheet in the same olive with
## a sabre. Under them, on the ground: the airstrike shells' rings and the megaphone's. The
## framework's BossTellView still draws every attack's zone. Render only (SIM-03).

const SUIT_SHEET: String = "res://features/characters/art/view/p55/war_machine_armed_walk.png"
const MAN_SHEET: String = "res://features/characters/art/view/p55/sergeant_mulroney_armed_walk.png"
## Both sheets: 5 facings across (front .. back), 4 walk frames down.
const COLS: int = 5
const ROWS: int = 4
## A cell's drawn height in metres (the suit about three Rivets tall, the general a touch over one).
const SUIT_CELL_M: float = 8.0
const MAN_CELL_M: float = 3.6
## Metres walked per walk frame.
const STRIDE_M: float = 0.55
## Frames the medal flashes after it turned a round back.
const FLASH_FRAMES: int = 8
## Frames the general flies from the cockpit to the floor when he ejects, and the arc's height (m).
const EJECT_FRAMES: int = 26
const EJECT_UP_M: float = 4.5

var _suit: Texture2D = null
var _man: Texture2D = null
var _ground: Node2D = Node2D.new()
var _paint: KrumpDraw = KrumpDraw.new()
var _walked: float = 0.0
var _last: Vector2 = Vector2.INF
var _tint: Color = Color.WHITE
## Frames since he ejected (-1 in the suit).
var _eject: int = -1


func _ready() -> void:
	_suit = load(SUIT_SHEET) as Texture2D
	_man = load(MAN_SHEET) as Texture2D
	_ground.z_index = -1
	add_child(_ground)
	var err: Error = _ground.draw.connect(_draw_ground)
	assert(err == OK)


func moves() -> KrumpMoves:
	return fight.moves as KrumpMoves


func _process(_delta: float) -> void:
	super._process(0.0)  # the base reads no delta (render only)
	if _last != Vector2.INF and _last.distance_to(fight.body.pos) < 1.0:
		_walked += _last.distance_to(fight.body.pos)
	_last = fight.body.pos
	if moves() != null and moves().ejected:
		_eject += 1
	_ground.queue_redraw()


func _draw() -> void:
	if fight == null or moves() == null:
		return
	var m: KrumpMoves = moves()
	if m.wreck_at != Vector2.INF:
		_tint = KrumpDraw.WRECK
		_figure(_suit, m.wreck_at, m.wreck_facing, SUIT_CELL_M, 0)
		_paint.cockpit(self, m.wreck_at, SUIT_CELL_M, true)
	if fight.state == BossFight.State.DEFEATED and m.ejected:
		_paint.fallen(self, fight.body.pos)
		return
	var b: Fighter = fight.body
	_tint = KrumpDraw.OLIVE if fight.state != BossFight.State.DOWN else KrumpDraw.DOWN
	if m.ejected:
		_figure(_man, b.pos + _eject_lift(m), b.facing, MAN_CELL_M, _frame())
		if _eject >= EJECT_FRAMES:
			_paint.sabre(self, fight)
		return
	if _ejecting():  # the suit shudders while he reaches for the handle
		b = _shaken(b)
	var up: bool = KrumpShield.up(fight, false)
	var flash: bool = fight.now() - m.shield.last_tick <= FLASH_FRAMES
	if b.facing.y < 0.0:  # his back to the camera: the shield is behind the body
		_paint.shield(self, b, SUIT_CELL_M, up, flash)
	_figure(_suit, b.pos, b.facing, SUIT_CELL_M, _frame())
	_paint.cockpit(self, b.pos, SUIT_CELL_M, false)
	if b.facing.y >= 0.0:
		_paint.shield(self, b, SUIT_CELL_M, up, flash)
	if flash:
		_paint.spark(self, m.shield.last_at, SUIT_CELL_M)


func _draw_ground() -> void:
	if fight == null or moves() == null:
		return
	_paint.strikes(_ground, moves().strikes)
	_paint.megaphone(_ground, fight)
	_paint.echo(_ground, fight, moves().echo)


## The transition into the last stand is running.
func _ejecting() -> bool:
	return fight.state == BossFight.State.TRANSITION and fight.phase == fight.spec.phases.size() - 2


## The suit's body, shaken sideways for the frame (a copy: the view never moves the sim's body).
func _shaken(b: Fighter) -> Fighter:
	var copy: Fighter = Fighter.make(Fighter.Kind.BOSS, b.id, b.pos, b.hp)
	copy.radius_m = b.radius_m
	copy.facing = b.facing
	copy.pos.x += 0.12 * (1.0 if fight.now() % 6 < 3 else -1.0)
	return copy


## The first frames on foot: he flies from the cockpit over the suit's back to where he lands.
func _eject_lift(m: KrumpMoves) -> Vector2:
	if _eject < 0 or _eject >= EJECT_FRAMES:
		return Vector2.ZERO
	var k: float = float(_eject) / float(EJECT_FRAMES)
	var back: Vector2 = (m.wreck_at - fight.body.pos) * (1.0 - k)
	return back + Vector2(0.0, -EJECT_UP_M * (1.0 - k * k))


func _frame() -> int:
	return int(_walked / STRIDE_M) % ROWS


## One cell of `sheet` standing on `at` (metres), `cell_m` tall, facing `facing`, in `_tint`.
func _figure(sheet: Texture2D, at: Vector2, facing: Vector2, cell_m: float, frame: int) -> void:
	if sheet == null:
		return
	var cell: Vector2 = Vector2(sheet.get_width() / float(COLS), sheet.get_height() / float(ROWS))
	var col: int = column(facing)
	var h: float = cell_m * KrumpDraw.PX
	var w: float = h * cell.x / cell.y
	var src: Rect2 = Rect2(Vector2(col, frame) * cell, cell)
	var flip: float = -1.0 if facing.x < 0.0 else 1.0
	draw_set_transform(KrumpDraw.px(at), 0.0, Vector2(flip, 1.0))
	var dest: Rect2 = Rect2(Vector2(-w * 0.5, -h * KrumpDraw.FEET_K), Vector2(w, h))
	draw_texture_rect_region(sheet, dest, src, _tint)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The sheet column for a facing: 0 = toward the camera (south) .. 4 = away (north).
static func column(facing: Vector2) -> int:
	var off: float = absf(Vector2.DOWN.angle_to(facing))
	return clampi(roundi(off / (PI / float(COLS - 1))), 0, COLS - 1)
