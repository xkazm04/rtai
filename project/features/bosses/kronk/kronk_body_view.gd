class_name KronkBodyView
extends BossView
## Kronk in the arena (found by BossView.make at this path), built big: his own legs and trunk
## (or the war machine's walk sheet, rusted) under a drawn crane boom with the magnet disc, a
## claw arm, the scrap halo, the scrap heaps and the hooded cultists (KronkDraw). BossTellView
## still draws every attack's zone. Render only (SIM-03): reads the fight each frame.

const SHEET: String = "res://features/characters/art/view/p55/war_machine_planted8_armed_walk.png"
const CELL: int = 288
const FRAMES: int = 8
## The sheet's columns: front, front three-quarter, side, back three-quarter, back.
const COLS: int = 5
## 2.0 since n37 (it was 2.4: 9.8 m of sprite on a body of 2 m radius, taller than the screen
## has room for under the boss bar).
const BODY_SCALE: float = 2.0
## The body's ground point (between the feet) sits this far up from the cell's bottom edge (px
## in the sheet): the rings and fans are centred there.
const FEET_PX: float = 66.0
## The legs are the war machine's: tinted to the painted trunk's browns (its mean over the legs').
const RUST: Color = Color(0.95, 0.78, 0.6)
## A footfall drops the trunk this far (px) and it comes back over DIP_TICKS.
const DIP_PX: float = 10.0
const DIP_TICKS: int = 12
## The lurch's hop lifts the drawn body this far at its top (px).
const HOP_PX: float = 50.0
## The crouch before a lurch sinks the trunk this far (px).
const CROUCH_PX: float = 22.0
## The trunk's lean in px per m/s: behind a start and ahead of a stop (LAG), into a steady walk
## (FWD), and how fast the lean follows (per tick).
const LEAN_LAG: float = 6.0
const LEAN_FWD: float = 2.4
const LEAN_MAX: float = 36.0
const LEAN_FOLLOW: float = 0.1
const DUST: Color = Color("#B9AD98")
const SEE_THROUGH: float = KronkCarriage.SEE_THROUGH
## The shadow he stands on: its half-size round the feet (m).
const SHADOW_M: Vector2 = Vector2(2.3, 1.3)

var _sheet: Texture2D = null
var _ground: Node2D = Node2D.new()
var _air: Node2D = Node2D.new()
var _paint: KronkDraw = KronkDraw.new()
var _gait: KronkGait = KronkGait.new()
var _steps: KronkSteps = KronkSteps.new()
var _trunk: KronkTrunk = KronkTrunk.new()
var _vel: Vector2 = Vector2.ZERO
var _tick: int = -1
var _hop: float = 0.0
var _beats: KronkBeats = KronkBeats.new()
var _plates: KronkPlates = KronkPlates.new()
var _sway: KronkSway = KronkSway.new()


func _ready() -> void:
	if ResourceLoader.exists(SHEET):
		_sheet = load(SHEET) as Texture2D
	_trunk.load_art()
	_gait.scale_k = BODY_SCALE / KronkGait.SHEET_SCALE
	_beats.steps = _steps
	_beats.view = self
	_beats.sound = KronkSound.attach(self)
	KronkXray.attach(self)  # Rivet behind him: a silhouette over a near-solid giant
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
	_hop = moves().stride.airborne() if moves() != null else 0.0
	if _hop > 0.0:
		_gait.glide(fight.body.pos, fight.body.facing, column(fight.body.facing))
	else:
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
	_sway.lean_px = lean_px() + Vector2(carry.x, carry.y + carry.z - HOP_PX * _hop)
	_sway.follow(fight, moves().magnet if moves() != null else null, ticks)


func _draw() -> void:
	if fight == null:
		return
	var at: Vector2 = KronkDraw.px(fight.body.pos)
	if _sheet == null:
		draw_circle(at, fight.body.radius_m * KronkDraw.PX, KronkDraw.INK)
	else:
		var size: Vector2 = Vector2.ONE * CELL * BODY_SCALE
		var col: int = column(fight.body.facing)
		var src: Rect2 = Rect2(col * CELL, _gait.frame() * CELL, CELL, CELL)
		var top_left: Vector2 = at - Vector2(size.x * 0.5, size.y - FEET_PX * BODY_SCALE)
		top_left.y -= HOP_PX * _hop  # the lurch leaves the ground
		_trunk.view = col
		_trunk.flip = fight.body.facing.x < -0.3
		_trunk.broken = KronkTrunk.is_broken(fight, stance)  # n39: he looks broken
		_trunk.pose = KronkTrunk.pose_of(fight)  # n39 r2: a trunk per blow family
		var carry: Vector3 = carriage()
		_trunk.shade = KronkCarriage.shade(fight, hides_rivet())
		_trunk.tint = RUST * _trunk.shade
		_trunk.feet_px = KronkDraw.px(_gait.shear_m)
		_trunk.lean_px = lean_px() + Vector2(carry.x, carry.y)
		_trunk.dip_px = dip_px() + carry.z
		_trunk.leg_pose = KronkLegPose.sheet(KronkLegPose.of(fight, stance, _gait.vel.length()))
		_trunk.draw(self, _sheet, src, Rect2(top_left, size))
	_paint.cultists(self, standing_adds(), fight.body.pos.y, false)


## 0..1: Rivet stands behind the drawn body (KronkCarriage.hides): it is drawn see-through.
func hides_rivet() -> float:
	return KronkCarriage.hides(fight, arena.rivet.pos) if arena != null else 0.0


## How he carries the trunk for the blow, the hit or the break he is in (KronkCarriage).
func carriage() -> Vector3:
	var from: Vector2 = Vector2.ZERO
	if arena != null:
		from = (fight.body.pos - arena.rivet.pos).normalized()
	return KronkCarriage.of(fight, from) + KronkCarriage.recoil(fight, stance)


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
		dip = maxf(dip, CROUCH_PX * float(st.beat) / float(maxi(st.crouch_for(moves().tuning), 1)))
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
	var shadow_r: float = SHADOW_M.x * KronkDraw.PX * (1.0 - 0.22 * _hop)
	_ground.draw_circle(Vector2.ZERO, shadow_r, Color(KronkDraw.INK, 0.44 - 0.08 * _hop))
	_ground.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_paint.halo(_ground, fight, moves().halo, true)  # the chunks passing behind him
	_paint.pull(_ground, fight, moves(), arena.rivet.pos if arena != null else Vector2.INF)


func _draw_air() -> void:
	if fight == null or moves() == null:
		return
	_plates.draw(_air, fight.now(), KronkDraw.PX, true)
	_paint.arms(_air, fight, _sway)
	_paint.halo(_air, fight, moves().halo, false)
