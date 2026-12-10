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
var _landed: int = -1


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
	var ticks: int = fight.now() - _tick if _tick >= 0 else 1
	_tick = fight.now()
	if ticks > 0:  # a held frame (hit-stop) steps nothing
		_walk(mini(ticks, 6))
	_ground.queue_redraw()
	_air.queue_redraw()


## The feet for the sim ticks since the last frame: frame, shear, footfalls, the trunk's lean.
func _walk(ticks: int) -> void:
	_gait.step(fight.body.pos, fight.body.facing, column(fight.body.facing), ticks)
	_vel = _vel.lerp(_gait.vel, 1.0 - pow(1.0 - LEAN_FOLLOW, float(ticks)))
	for at: Vector2 in _gait.falls:
		_steps.add(at, fight.now())
		KronkWeight.footfall(self, fight, arena)
	var landed: int = moves().stride.landed_tick if moves() != null else -1
	if landed > _landed:  # the lurch comes down: both feet, heavy
		_steps.add(fight.body.pos, fight.now(), KronkSteps.HEAVY)
		KronkWeight.footfall(self, fight, arena, KronkSteps.HEAVY)
	_landed = landed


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
		var src: Rect2 = Rect2(col * CELL, _gait.frame() * CELL, CELL, CELL)
		var top_left: Vector2 = at - Vector2(size.x * 0.5, size.y - FEET_PX * BODY_SCALE)
		_trunk.flip = fight.body.facing.x < -0.3
		_trunk.tint = RUST.darkened(0.5) if down else RUST
		if fight.now() - fight.body.hurt_tick < HURT_FLASH:
			_trunk.tint = Color(1.5, 1.1, 0.8)
		_trunk.feet_px = KronkDraw.px(_gait.shear_m)
		_trunk.lean_px = lean_px()
		_trunk.dip_px = dip_px()
		_trunk.draw(self, _sheet, src, Rect2(top_left, size))
	for c: BossFight in standing_adds():
		_paint.cultist(self, c)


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
	_steps.draw(_ground, fight.now(), KronkDraw.PX, KronkDraw.INK, DUST)
	var squash: Vector2 = Vector2(1.0, SHADOW_M.y / SHADOW_M.x)
	_ground.draw_set_transform(KronkDraw.px(fight.body.pos), 0.0, squash)
	_ground.draw_circle(Vector2.ZERO, SHADOW_M.x * KronkDraw.PX, Color(KronkDraw.INK, 0.34))
	_ground.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_paint.pull(_ground, fight, moves(), arena.rivet.pos if arena != null else Vector2.INF)


func _draw_air() -> void:
	if fight == null or moves() == null:
		return
	_paint.arms(_air, fight)
	_paint.halo(_air, fight, moves().halo)
