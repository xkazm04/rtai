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
## A footfall drops the trunk this far (px) and it comes back over DIP_TICKS.
const DIP_PX: float = 10.0
const DIP_TICKS: int = 12
## The crouch before a lurch sinks the trunk this far (px).
const CROUCH_PX: float = 22.0
## The trunk's lean in px per m/s: behind a start and ahead of a stop (LAG), into a steady walk
## (FWD), and how fast the lean follows (per tick).
const LEAN_LAG: float = 6.0
const LEAN_FWD: float = 2.4
const LEAN_MAX: float = 36.0
const LEAN_FOLLOW: float = 0.1
const DUST: Color = Color("#B9AD98")
## A Rivet behind the body (within this half-width and this far up the floor, m) shows through
## it: the body is drawn this much lighter.
const BEHIND_M: Vector2 = Vector2(3.2, 9.5)
const SEE_THROUGH: float = 0.55
## The shadow he stands on: its half-size round the feet (m).
const SHADOW_M: Vector2 = Vector2(2.7, 1.5)

var _sheet: Texture2D = null
var _ground: Node2D = Node2D.new()
var _air: Node2D = Node2D.new()
var _paint: KronkDraw = KronkDraw.new()
var _gait: KronkGait = KronkGait.new()
var _steps: KronkSteps = KronkSteps.new()
var _trunk: KronkTrunk = KronkTrunk.new()
var _vel: Vector2 = Vector2.ZERO
var _tick: int = -1
var _beats: KronkBeats = KronkBeats.new()
var _plates: KronkPlates = KronkPlates.new()
var _sway: KronkSway = KronkSway.new()


func _ready() -> void:
	if ResourceLoader.exists(SHEET):
		_sheet = load(SHEET) as Texture2D
	_beats.steps = _steps
	_beats.view = self
	_beats.sound = KronkSound.attach(self)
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
	_beats.arena = arena
	if blood != null and moves() != null:  # scrap is metal: sparks and oil, never red
		for b: Fighter in moves().halo.list():
			blood.victims.robot_ids[b.id] = true
	var ticks: int = fight.now() - _tick if _tick >= 0 else 1
	_tick = fight.now()
	if ticks > 0:  # a held frame (hit-stop) steps nothing
		_walk(mini(ticks, 6))
	_air.modulate.a = 1.0 - SEE_THROUGH * 0.7 * hides_rivet()
	_ground.queue_redraw()
	_air.queue_redraw()


## The feet for the sim ticks since the last frame: frame, shear, footfalls, the trunk's lean.
func _walk(ticks: int) -> void:
	_gait.step(fight.body.pos, fight.body.facing, column(fight.body.facing), ticks)
	_vel = _vel.lerp(_gait.vel, 1.0 - pow(1.0 - LEAN_FOLLOW, float(ticks)))
	for at: Vector2 in _gait.falls:
		_beats.footfall(fight, at)
	_beats.watch(fight, moves())
	var from: Vector2 = Vector2.RIGHT
	if arena != null:
		from = (fight.body.pos - arena.rivet.pos).normalized()
	if _plates.watch(fight.hp_frac(), fight.body.pos, from, fight.now()) > 0:
		_beats.sound.play(KronkSound.CLANG, fight.body.pos, fight.now())
	var carry: Vector3 = carriage()
	_sway.lean_px = lean_px() + Vector2(carry.x, carry.y + carry.z)
	_sway.follow(fight, moves().magnet if moves() != null else null, ticks)


func _draw() -> void:
	if fight == null:
		return
	var at: Vector2 = KronkDraw.px(fight.body.pos)
	var beaten: bool = fight.state == BossFight.State.DEFEATED
	var down: bool = beaten or fight.state == BossFight.State.DOWN
	if _sheet == null:
		draw_circle(at, fight.body.radius_m * KronkDraw.PX, KronkDraw.INK)
	else:
		var size: Vector2 = Vector2.ONE * CELL * BODY_SCALE
		var col: int = column(fight.body.facing)
		var src: Rect2 = Rect2(col * CELL, _gait.frame() * CELL, CELL, CELL)
		var top_left: Vector2 = at - Vector2(size.x * 0.5, size.y - FEET_PX * BODY_SCALE)
		_trunk.flip = fight.body.facing.x < -0.3
		var carry: Vector3 = carriage()
		_trunk.tint = RUST.darkened(0.45 if beaten else 0.2) if down else RUST
		if fight.now() - fight.body.hurt_tick < HURT_FLASH:
			_trunk.tint = Color(1.5, 1.1, 0.8)
		_trunk.tint.a = 1.0 - SEE_THROUGH * hides_rivet()
		_trunk.feet_px = KronkDraw.px(_gait.shear_m)
		_trunk.lean_px = lean_px() + Vector2(carry.x, carry.y)
		_trunk.dip_px = dip_px() + carry.z
		_trunk.draw(self, _sheet, src, Rect2(top_left, size))
	_paint.cultists(self, standing_adds(), fight.body.pos.y, false)


## 0..1: Rivet stands behind the drawn body (farther up the floor, inside its width and
## height), so the giant is drawn see-through and the player never loses him.
func hides_rivet() -> float:
	if arena == null:
		return 0.0
	var d: Vector2 = arena.rivet.pos - fight.body.pos
	var side: float = 1.0 - smoothstep(BEHIND_M.x * 0.6, BEHIND_M.x, absf(d.x))
	var depth: float = (
		smoothstep(0.2, 1.2, -d.y) * (1.0 - smoothstep(BEHIND_M.y * 0.8, BEHIND_M.y, -d.y))
	)
	return side * depth


## How he carries the trunk for the blow, the hit or the break he is in (KronkCarriage).
func carriage() -> Vector3:
	var from: Vector2 = Vector2.ZERO
	if arena != null:
		from = (fight.body.pos - arena.rivet.pos).normalized()
	return KronkCarriage.of(fight, from)


## The trunk's lean (px): it hangs back as he starts, carries on as he stops, tips into a walk.
func lean_px() -> Vector2:
	var lean: Vector2 = (_gait.vel - _vel) * -LEAN_LAG + _vel * LEAN_FWD
	return lean.limit_length(LEAN_MAX)


## The trunk drops onto the legs at a footfall and comes back up.
func dip_px() -> float:
	var last: Vector2 = _steps.last()
	var age: float = float(fight.now()) - last.x
	var dip: float = 0.0
	if last.x >= 0.0 and age < float(DIP_TICKS):
		dip = DIP_PX * last.y * (1.0 - age / float(DIP_TICKS))
	var st: KronkStride = moves().stride if moves() != null else null
	if st != null and st.lurch == KronkStride.Lurch.CROUCH:  # he gathers himself for the lurch
		dip = maxf(dip, CROUCH_PX * float(st.beat) / float(maxi(moves().tuning.crouch_ticks, 1)))
	return dip


## The sheet column for a facing: 0 toward the camera (down the screen) .. 4 away from it.
static func column(facing: Vector2) -> int:
	var up: float = -facing.y  # 1 = away from the camera
	return clampi(roundi((up + 1.0) * 0.5 * float(COLS - 1)), 0, COLS - 1)


func _draw_ground() -> void:
	if fight == null or moves() == null:
		return
	_paint.heaps(_ground, moves().solids())
	_paint.quake(_ground, moves().stride, moves().tuning)
	_plates.draw(_ground, fight.now(), KronkDraw.PX, false)
	_paint.cultists(_ground, standing_adds(), fight.body.pos.y, true)
	_steps.draw(_ground, fight.now(), KronkDraw.PX, KronkDraw.INK, DUST)
	var squash: Vector2 = Vector2(1.0, SHADOW_M.y / SHADOW_M.x)
	_ground.draw_set_transform(KronkDraw.px(fight.body.pos), 0.0, squash)
	_ground.draw_circle(Vector2.ZERO, SHADOW_M.x * KronkDraw.PX, Color(KronkDraw.INK, 0.34))
	_ground.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_paint.halo(_ground, fight, moves().halo, true)  # the chunks passing behind him
	_paint.pull(_ground, fight, moves(), arena.rivet.pos if arena != null else Vector2.INF)


func _draw_air() -> void:
	if fight == null or moves() == null:
		return
	_plates.draw(_air, fight.now(), KronkDraw.PX, true)
	_paint.arms(_air, fight, _sway)
	_paint.halo(_air, fight, moves().halo, false)
