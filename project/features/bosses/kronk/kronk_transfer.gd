class_name KronkTransfer
extends RefCounted

## Draw only. Unload the trailing leg, gather it, then push off the bearing
## foot into the current walk. The gait keeps its own phase and footfalls.
## Store both contacts in world print pixels so a turn need not release them.
const FLAG: String = "--kronk-n41"
const HITCH_SLACK_M: float = 0.25
const PASS: int = 4
const END: int = 20
const RELEASE: Array[StringName] = [&"wide", &"lunge", &"stumble", &"buckle"]

var age: int = END
var settling: bool
var shear: Vector2
var _face: int = -1
var _pose: StringName
var _source: StringName
var _from: int = -1
var _left: bool
var _at: Vector2
var _dir: Vector2
var _braced_at: Vector2
var _placed: Vector4
var _feet: Vector4
var _row: int
var _reverse: int
var _display: int = -1
var _art: KronkAnkles = KronkAnkles.new()


func track(f: BossFight, stance: BossStance, gait: KronkGait, air: bool, ticks: int) -> void:
	var pose: StringName = &"air" if air else KronkLegPose.of(f, stance, gait.vel.length())
	shear = KronkDraw.px(gait.shear_m)
	var elapsed: int = 0 if _hold_hitch(f, pose) else ticks
	step(pose, f.body.pos, f.body.facing, gait.frame(), elapsed)


## A glancing hit can nudge a planted boss over the walking threshold.
## During the locked tell, absorb that nudge at the ankles. A real step,
## turn, hurt pose or the start of the strike releases them immediately.
func _hold_hitch(f: BossFight, pose: StringName) -> bool:
	if pose != &"" or age != 0 or _source != KronkLegPose.WIDE:
		return false
	if f.state != BossFight.State.WINDUP or _dir.dot(f.body.facing) < 0.95:
		return false
	var hitch: int = KronkPoses.hitch_at(f)
	return hitch > 0 and f.t >= hitch and _braced_at.distance_to(f.body.pos) < HITCH_SLACK_M


func step(pose: StringName, pos: Vector2, facing: Vector2, row: int, ticks: int) -> void:
	var col: int = KronkBodyView.column(facing)
	var face: int = col + (5 if facing.x < -0.3 else 0)
	if pose != &"" or _dir.dot(facing) < 0.3:
		_reverse = 0
		settling = false
		age = END
	elif _pose in RELEASE:
		_start()
	else:
		age = mini(END, age + ticks)
	# Mirroring down the middle swaps the two boots. A half-cycle swaps them back.
	var walking: bool = _pose == &"" and pose == &"" and _dir.dot(facing) > 0.3
	if walking and col in [0, 4] and _face % 5 == col and _face != face:
		_reverse = KronkGait.STEP - _reverse
	if _face != face:
		_display = -1
	_face = face
	_pose = pose
	_at = pos
	_dir = facing
	_row = (row + _reverse) % 8
	if settling:
		if age >= PASS and age - ticks < PASS:
			_open_step(col)
		_step_pads(ticks)
		if age >= PASS:
			var want: Vector4 = _feet - _point(KronkDraw.px(_at))
			_display = KronkPads.match_feet(face, _row, want, _display, age)


## In profile and the rear quarter, row 4 crosses both shins in the middle.
## Come out of a wide plant on the open half of that same footfall. Wait
## until the walk drawing takes over, so an early turn can change the choice.
func _open_step(col: int) -> void:
	if _source == KronkLegPose.WIDE and col in [2, 3] and _row == KronkGait.STEP:
		_reverse = KronkGait.STEP - _reverse
		_row = 0


func _start() -> void:
	_source = _pose
	_from = _face
	_braced_at = _at
	_left = (_face % 5 in [0, 4]) != (_face >= 5)
	_placed = KronkPads.pair(_source, _from, 0) + _point(KronkDraw.px(_at))
	_feet = _placed
	_display = -1
	settling = true
	age = 0


func _step_pads(ticks: int) -> void:
	var natural: Vector4 = KronkPads.pair(&"", _face, _row) + _point(KronkDraw.px(_at) + shear)
	var a: Vector2 = _move_pad(Vector2(_placed.x, _placed.y), Vector2(natural.x, natural.y), _left)
	var b: Vector2 = _move_pad(
		Vector2(_placed.z, _placed.w), Vector2(natural.z, natural.w), not _left
	)
	a = Vector2(_feet.x, _feet.y).move_toward(a, 23.0 * ticks)
	b = Vector2(_feet.z, _feet.w).move_toward(b, 23.0 * ticks)
	_feet = Vector4(a.x, a.y, b.x, b.y)
	settling = age < END or _feet != natural


func _move_pad(at: Vector2, goal: Vector2, bearing: bool) -> Vector2:
	var first: float = 6.0 if bearing else 0.0
	var last: float = 16.0 if bearing else 9.0
	var k: float = smoothstep(first, last, float(age))
	var lift: float = 16.0 if bearing else 34.0
	# A foot that's already travelling up to a higher step or down to
	# meet the ground has its own vertical clearance.
	lift *= 1.0 - smoothstep(14.0, 76.0, absf(at.y - goal.y))
	return at.lerp(goal, k) + Vector2.UP * sin(k * PI) * lift


static func _point(v: Vector2) -> Vector4:
	return Vector4(v.x, v.y, v.x, v.y)


func frame(row: int) -> int:
	return _display if age >= PASS and settling else (row + _reverse) % 8


func carry() -> Vector2:
	if age >= END:
		return Vector2.ZERO
	var t: float = float(age)
	var push: float = smoothstep(0.0, 5.0, t) * (1.0 - smoothstep(5.0, 12.0, t))
	var settle: float = smoothstep(5.0, 12.0, t) * (1.0 - smoothstep(12.0, 19.0, t))
	var dip: float = smoothstep(9.0, 15.0, t) * (1.0 - smoothstep(15.0, 20.0, t))
	var lean: float = -1.0 if _left else 1.0
	return Vector2(lean * (21.0 * push - 12.0 * settle), 21.0 * push - 12.0 * settle + 14.0 * dip)


func apply(trunk: KronkTrunk, f: BossFight) -> void:
	trunk.fixed_aim = f.locked or (f.attack != null and f.attack.lock >= f.attack.windup)
	trunk.rise = rise(f, trunk)
	trunk.transfer = self if settling else null
	if age >= END:
		return
	var burden: Vector2 = carry()
	trunk.dip_px += burden.y
	trunk.lean_px.x += burden.x
	if age < PASS:
		trunk.leg_pose = KronkLegPose.sheet(_source)
		if trunk.leg_pose == null:
			trunk.transfer = null


func draw_pass(trunk: KronkTrunk, ci: CanvasItem, dst: Rect2) -> void:
	var face: int = _from if age < PASS else _face
	var ink: StringName = _source if age < PASS else &""
	var nominal: Vector4 = KronkPads.pair(ink, face, maxi(_display, 0))
	var desired: Vector4 = _feet - _point(KronkDraw.px(_at))
	var adjustment: Vector4 = KronkAnkles.solve(nominal, desired, trunk.dip_px)
	var tex: Texture2D = trunk.leg_pose if age < PASS else trunk.legs
	var tile: Rect2 = Rect2((face % 5) * 288, 0 if age < PASS else _display * 288, 288, 288)
	if face >= 5:
		tile.position.x += tile.size.x
		tile.size.x = -tile.size.x
	_art.nominal = nominal
	_art.adjustment = adjustment
	_art.dip = trunk.dip_px
	_art.tint = trunk.shade
	_art.show_legs(ci, tex, tile, dst)
	var hip: Vector2 = Vector2(
		dst.get_center().x, dst.position.y + dst.size.y * KronkTrunk.HIP_K + trunk.dip_px
	)
	trunk.torso_on(ci, hip, dst.size.x / KronkTrunk.SHEET_CELL)


## Keep the ring at the same height where a short brace becomes a tall walk.
func rise(f: BossFight, trunk: KronkTrunk) -> float:
	if age >= END or f.state != BossFight.State.RECOVER or f.attack == null:
		return 0.0
	if not BossPoseFlag.on() or trunk.broken or trunk.pose in KronkTrunk.HURT_POSES:
		return 0.0
	var pose: StringName = KronkTrunk.BLOW_POSE.get(KronkTrunk._row(f), &"")
	if pose not in [&"brace", &"reach"] or not trunk.poses.has(pose):
		return 0.0
	var t: float = float(f.t - KronkTrunk.HOLD_TICKS)
	var power: float = 1.0 if pose == &"brace" else 0.36
	if t <= 0.0 and trunk.pose == pose:
		return 0.37 * power * smoothstep(-5.0, 0.0, t)
	if t > 0.0 and trunk.pose == &"":
		return -0.24 * power * (1.0 - smoothstep(1.0, 7.0, t))
	return 0.0
