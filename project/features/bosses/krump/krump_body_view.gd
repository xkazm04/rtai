class_name KrumpBodyView
extends BossView
## General Krump in the arena (found by BossView.make at this path). The SUIT is a placeholder
## from existing art, the war machine's walk sheet at command-suit size in parade olive
## (glass cockpit, medal shield, megaphone rings); the GENERAL has his own sheets (KrumpGeneral).
## Both stand on the floor through KrumpGait and throw their blows with KrumpPose (n37);
## KrumpFloor draws the shadow, dust and marks under him, KrumpEject the eject. The framework's
## BossTellView still draws every attack's zone. Render only (SIM-03).

const SUIT_SHEET: String = "res://features/characters/art/view/p55/war_machine_armed_walk.png"
## The suit's sheet: 5 facings across (front .. back), 4 walk frames down; a cell's drawn height
## (m, about three Rivets) and where the soles sit in it (share of its height from the top).
const COLS: int = 5
const ROWS: int = 4
const SUIT_CELL_M: float = 8.0
const SUIT_FEET_K: float = 0.9
## How high each body rides mid-step and at full lift (m), and how far it leans (rad).
const SUIT_RIDE: Vector3 = Vector3(0.16, 0.6, 0.09)
const MAN_RIDE: Vector3 = Vector3(0.05, 0.4, 0.2)
## The general's blows move his body this much of the suit's.
const MAN_POSE_K: float = 0.45
const WRECK_SAG: float = 0.9  # the empty suit stands this much lower than the live one
const HURT_FLASH: int = 3  # frames his body flashes cream after a hit
const JET_UP_K: float = 0.4  # the jet pack's height on the suit (share of its cell)
const FLASH_FRAMES: int = 8  # frames the medal flashes after it turned a round back

var _suit: Texture2D = null
var _man: KrumpGeneral = null
var _ground: Node2D = Node2D.new()
var _body: Node2D = Node2D.new()
var _paint: KrumpDraw = KrumpDraw.new()
var _floor: KrumpFloor = KrumpFloor.new()
var _tint: Color = Color.WHITE
var _tick: int = -1
var _stomped: bool = false
var _sag: float = 1.0  # the drawn height of the next _figure against the sheet's (wreck sags)
var _eject: int = -1  # frames since he ejected (-1 in the suit)


func _ready() -> void:
	_suit = load(SUIT_SHEET) as Texture2D
	_man = KrumpGeneral.new()
	_ground.z_index = -1
	add_child(_ground)
	add_child(_body)
	var errs: Array[Error] = [_ground.draw.connect(_draw_ground), _body.draw.connect(_draw_body)]
	assert(errs.all(func(e: Error) -> bool: return e == OK))


func moves() -> KrumpMoves:
	return fight.moves as KrumpMoves


func _process(_delta: float) -> void:
	super._process(0.0)  # the base reads no delta (render only)
	var m: KrumpMoves = moves()
	if m == null:
		return
	if m.ejected:
		_eject += 1
		if _eject == KrumpEject.FRAMES:  # he lands
			_floor.add(KrumpGait.Event.LAND, fight.body.pos, m.wreck_facing * -1.0, 1.6)
	if fight.now() != _tick:  # the gait's events of this sim tick, once
		_tick = fight.now()
		for i: int in m.gait.events.size():
			var at: Vector2 = m.gait.events_at[i]
			_floor.add(m.gait.events[i], at, m.gait.heading, fight.body.radius_m * 2.0)
	_floor.age()
	var pose: KrumpPose = KrumpPose.of(fight, MAN_POSE_K if m.ejected else 1.0)
	_stomp_dust(pose)
	_body.transform = _stance(m.gait, SUIT_RIDE if not m.ejected else MAN_RIDE, pose)
	_ground.queue_redraw()
	_body.queue_redraw()


func _draw() -> void:
	if fight == null or moves() == null:
		return
	var m: KrumpMoves = moves()
	if m.wreck_at != Vector2.INF:
		_tint = KrumpDraw.WRECK
		_sag = WRECK_SAG  # the empty suit sags
		_figure(self, _suit, m.wreck_at, m.wreck_facing, 0)
		_sag = 1.0
		_paint.cockpit(self, m.wreck_at, SUIT_CELL_M * WRECK_SAG, true)
		KrumpEject.smoke(self, m.wreck_at, SUIT_CELL_M * WRECK_SAG, fight.now())
		KrumpEject.burst(self, fight, m, _eject, SUIT_CELL_M)
	if fight.state == BossFight.State.DEFEATED and m.ejected:
		_paint.fallen(self, fight.body.pos)


## The live body, under the gait's transform (the node `_body`).
func _draw_body() -> void:
	if fight == null or moves() == null:
		return
	var m: KrumpMoves = moves()
	if fight.state == BossFight.State.DEFEATED and m.ejected:
		return
	var b: Fighter = fight.body
	var down: bool = fight.state == BossFight.State.DOWN
	_tint = KrumpDraw.DOWN if down else (Color.WHITE if m.ejected else KrumpDraw.OLIVE)
	if fight.now() - b.hurt_tick < HURT_FLASH:  # a hit shows on him
		_tint = _tint.lerp(KrumpDraw.CREAM, 0.65)
	if m.ejected:
		_draw_general(m, b)
		return
	var ejecting: bool = KrumpEject.running(fight)
	if ejecting:  # the suit shudders while he reaches for the handle
		b = KrumpEject.shaken(fight)
	var up: bool = KrumpShield.up(fight, false)
	var flash: bool = fight.now() - m.shield.last_tick <= FLASH_FRAMES
	if b.facing.y < 0.0:  # his back to the camera: the shield is behind the body
		_paint.shield(_body, b, SUIT_CELL_M, up, flash)
	_figure(_body, _suit, b.pos, b.facing, m.gait.frame())
	_paint.cockpit(_body, b.pos, SUIT_CELL_M, false)
	if b.facing.y >= 0.0:
		_paint.shield(_body, b, SUIT_CELL_M, up, flash)
	if flash:
		_paint.spark(_body, m.shield.last_at, SUIT_CELL_M)
	_paint.swing(_body, fight, SUIT_CELL_M)
	if ejecting:
		KrumpEject.sparks(_body, fight, SUIT_CELL_M)
	if m.tempo.left > 0 and fight.state == BossFight.State.IDLE:
		_paint.breath(_body, b.pos, SUIT_CELL_M, fight.now(), m.tempo.gloating)
	if m.gait.pose == KrumpGait.Pose.AIR:
		var pack: Vector2 = Vector2(0.0, -SUIT_CELL_M * JET_UP_K * 0.819)  # m up the screen
		_floor.jets(_body, b.pos + pack, m.gait.heading, b.radius_m, fight.now())


## The general on foot: his walk or fence cell, his blade's marks, his gloat.
func _draw_general(m: KrumpMoves, b: Fighter) -> void:
	var fly: Vector2 = KrumpEject.lift(fight, m, _eject)
	var moving: bool = m.gait.pose != KrumpGait.Pose.STAND
	var near: float = fight.brain.seen.dist if fight.brain != null else INF
	var pose: int = KrumpGeneral.row(fight, m.fence, near, moving)
	var cell: Vector2i = Vector2i(pose if fly == Vector2.ZERO else -1, m.gait.frame())
	_man.draw(_body, b.pos + fly, b.facing, cell, _tint)
	if _eject >= KrumpEject.FRAMES:
		_paint.sabre(_body, fight, m.fence)
	if m.tempo.left > 0 and m.tempo.gloating:
		_paint.breath(_body, b.pos, KrumpGeneral.CELL_M * 0.75, fight.now(), true)


func _draw_ground() -> void:
	if fight == null or moves() == null:
		return
	var m: KrumpMoves = moves()
	_floor.draw(_ground)
	var flying: bool = m.ejected and _eject < KrumpEject.FRAMES
	if fight.state != BossFight.State.DEFEATED and not flying:
		_floor.shadow(_ground, fight.body.pos, fight.body.radius_m, m.gait.lift)
		if not m.ejected:
			_floor.wash(_ground, fight.body.pos, fight.body.radius_m, m.gait.lift)
	_paint.strikes(_ground, m.strikes)
	_paint.megaphone(_ground, fight)
	_paint.echo(_ground, fight, m.echo)


## The body's transform about its feet for this frame: up with the step's bob and the lift, turned
## and stretched by the lean along his path, squashed while a landing plants, and thrown about
## by the blow he is in (KrumpPose). `ride` = (bob m, lift m, lean rad).
func _stance(g: KrumpGait, ride: Vector3, pose: KrumpPose) -> Transform2D:
	var feet: Vector2 = KrumpDraw.px(fight.body.pos)
	var up: float = (g.bob() * ride.x + g.lift * ride.y + pose.up) * KrumpDraw.PX
	var squash: float = 0.07 * g.plant + pose.squash
	var lean: Vector2 = g.heading * g.lean + pose.dir * pose.lean * 0.8
	var size: Vector2 = Vector2(1.0 + squash, 1.0 - squash + 0.05 * lean.y)
	var t: Transform2D = Transform2D(lean.x * ride.z + pose.tip, size, 0.0, Vector2.ZERO)
	var shift: Vector2 = KrumpDraw.px(Vector2(pose.shift.x, pose.shift.y * KrumpFloor.FLAT))
	return Transform2D(0.0, feet + shift + Vector2(0.0, -up)) * t * Transform2D(0.0, -feet)


## The stomp comes down: dust and a mark where the foot lands, once.
func _stomp_dust(pose: KrumpPose) -> void:
	var flat: bool = pose.squash >= KrumpPose.STOMP_SQUASH and fight.state == BossFight.State.ACTIVE
	if flat and not _stomped:
		_floor.add(KrumpGait.Event.LAND, fight.body.pos, Vector2.DOWN, fight.body.radius_m * 3.0)
	_stomped = flat


## One cell of `sheet` standing on `at` (metres), `cell_m` tall, facing `facing`, in `_tint`.
func _figure(ci: CanvasItem, sheet: Texture2D, at: Vector2, facing: Vector2, frame: int) -> void:
	if sheet == null:
		return
	var cell: Vector2 = Vector2(sheet.get_width() / float(COLS), sheet.get_height() / float(ROWS))
	var col: int = column(facing)
	var h: float = SUIT_CELL_M * KrumpDraw.PX
	var w: float = h * cell.x / cell.y
	var src: Rect2 = Rect2(Vector2(col, frame) * cell, cell)
	var flip: float = -1.0 if facing.x < 0.0 else 1.0
	ci.draw_set_transform(KrumpDraw.px(at), 0.0, Vector2(flip, _sag))
	var dest: Rect2 = Rect2(Vector2(-w * 0.5, -h * SUIT_FEET_K), Vector2(w, h))
	ci.draw_texture_rect_region(sheet, dest, src, _tint)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## The sheet column for a facing: 0 = toward the camera (south) .. 4 = away (north).
static func column(facing: Vector2) -> int:
	var off: float = absf(Vector2.DOWN.angle_to(facing))
	return clampi(roundi(off / (PI / float(COLS - 1))), 0, COLS - 1)
