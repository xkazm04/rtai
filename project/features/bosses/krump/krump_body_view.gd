class_name KrumpBodyView
extends BossView
## General Krump in the arena (found by BossView.make at this path). The SUIT has its own
## sheets since n38 (KrumpSuitSheet: walk, attack poses, stagger, wreck; the medal shield is
## drawn on its arm); the GENERAL has his own since n37 (KrumpGeneral). KrumpGait stands them on the
## floor, KrumpPose throws their blows, KrumpFloor draws what lies under him, KrumpEject the eject,
## KrumpTells his marks (zones on) or the body tells (zones off). Render only (SIM-03).

const COLS: int = 5
const SUIT_CELL_M: float = KrumpSuitSheet.CELL_M  # the suit's drawn height: about three Rivets
## How high each body rides mid-step and at full lift (m), and how far it leans (rad).
const SUIT_RIDE: Vector3 = Vector3(0.16, 0.6, 0.09)
const MAN_RIDE: Vector3 = Vector3(0.05, 0.4, 0.2)
## The general's blows move his body this much of the suit's.
const MAN_POSE_K: float = 0.45
const WRECK_SAG: float = 0.9  # the empty suit stands this much lower than the live one
const HURT_FLASH: int = 3  # frames his body flashes cream after a hit
const JET_UP_K: float = 0.4  # the jet pack's height on the suit (share of its cell)
const FLASH_FRAMES: int = 8  # frames the medal flashes after it turned a round back
## A Rivet clearly north of the suit (farther from the camera by more than its radius) is drawn
## behind it: past his rig's parts. Nearer than that he stays on top (never lost behind it).
const OVER_Z: int = RigDepthSort.STEP

var _suit: KrumpSuitSheet = null
var _man: KrumpGeneral = null
var _ground: Node2D = Node2D.new()
var _body: Node2D = Node2D.new()
var _paint: KrumpDraw = KrumpDraw.new()
var _tells: KrumpTells = KrumpTells.new()  # n38: zones on, or the body tells
var _floor: KrumpFloor = KrumpFloor.new()
var _look: KrumpLook = KrumpLook.new()  # n45: the side he shows, his feet after a blow
var _arm: KrumpMedalArm = KrumpMedalArm.new()  # the medal shield on his fist
var _call: KrumpCall = KrumpCall.new()  # n45: the flare he calls the shells with
var _tint: Color = Color.WHITE
var _tick: int = -1
var _stomped: bool = false
var _eject: int = -1  # frames since he ejected (-1 in the suit)


func _ready() -> void:
	_suit = KrumpSuitSheet.new()
	_man = KrumpGeneral.new()
	_suit.medal = _arm
	_suit.weight = KrumpWeight.make(&"suit", _body, KrumpSuitSheet.WALK)  # n43 (null: off)
	_man.weight = KrumpWeight.make(&"general", _body, KrumpGeneral.WALK)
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
	_look.step(fight, m.gait.speed)
	_look.amend(pose, fight, m.ejected)
	_stomp_dust(pose)
	_body.transform = _stance(m.gait, SUIT_RIDE if not m.ejected else MAN_RIDE, pose)
	var far: float = fight.body.pos.y - fight.body.radius_m  # n38: clearly behind the suit
	var behind: bool = arena != null and arena.rivet.pos.y < far
	_body.z_index = OVER_Z if behind and not m.ejected else 0
	_ground.queue_redraw()
	_body.queue_redraw()


func _draw() -> void:
	if fight == null or moves() == null:
		return
	var m: KrumpMoves = moves()
	if m.wreck_at != Vector2.INF:
		var empty: Vector2i = Vector2i(KrumpSuitSheet.Sheet.HURT, KrumpSuitSheet.Hurt.WRECK)
		_suit.draw(self, m.wreck_at, m.wreck_facing, empty, Color(0.85, 0.85, 0.82))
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
	_tint = KrumpLook.beaten() if down and m.ejected else Color.WHITE  # the suit's own colours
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
	_arm.hold(b, _look.facing, fight.now(), up, flash)
	var parried: bool = BossHurt.parried(fight, stance)  # n39: a turned blow staggers him
	var cell: Vector2i = KrumpSuitSheet.cell(fight, m.gait.frame(), parried, _look.going)
	_suit.weigh(fight, parried or KrumpWeight.thrown(cell))  # n43
	_suit.bend = BossThrow.bend(fight, stance)  # n39 r2: thrown back, folded by the counter
	var at: Vector2 = b.pos + BossThrow.shove_m(fight, stance)
	_suit.draw(_body, at, _look.facing, cell, _tint)
	_call.draw(_body, fight, KrumpCall.hand(_suit, at, _look.facing, cell))
	if flash:
		_paint.spark(_body, _arm.met(m.shield.last_at))
	_paint.swing(_body, fight, SUIT_CELL_M)
	_tells.body(_body, fight, m, SUIT_CELL_M)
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
	if _look.going and pose == KrumpGeneral.Row.GUARD:
		pose = KrumpGeneral.NO_ROW  # n45: he walks out of his cut, he does not glide en garde
	pose = KrumpGeneral.hurt_row(fight, stance, pose)  # n39: a turned blow knocks him back
	var cell: Vector2i = Vector2i(pose if fly == Vector2.ZERO else -1, m.gait.frame())
	_man.weigh(fight, pose)  # n43
	_man.bend = KrumpLook.bend(BossThrow.bend(fight, stance))
	_man.draw(_body, b.pos + fly + BossThrow.shove_m(fight, stance), _look.facing, cell, _tint)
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
		_floor.shadow(
			_ground,
			fight.body.pos + BossThrow.feet_m(fight, stance),
			fight.body.radius_m,
			m.gait.lift
		)
		if not m.ejected:
			_floor.wash(_ground, fight.body.pos, fight.body.radius_m, m.gait.lift)
	_tells.ground(_ground, fight, m, _paint, arena)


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


## The sheet column for a facing: 0 = toward the camera (south) .. 4 = away (north).
static func column(facing: Vector2) -> int:
	var off: float = absf(Vector2.DOWN.angle_to(facing))
	return clampi(roundi(off / (PI / float(COLS - 1))), 0, COLS - 1)
