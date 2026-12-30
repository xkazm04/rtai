class_name KronkCultFigure
extends RefCounted
## n45 (`--cult-walk-n45`, render only): one of Kronk's cultists as a cut-out of painted parts: a
## robe and hood drawn from five sides, two boots (KronkCultFeet), a hook arm, a fist and the chain
## he hauls (KronkCultPose says how he carries them); beaten he folds and lies, a heap. parts() is
## the whole drawing as pieces of the sheet and where they go, so a test and the meter read what is
## drawn. Upright things are laid out in screen px, freed of the camera's squash of the ground.

## His height on the screen (px at Ink.PX_PER_M), and his joints in shares of it.
const TALL: float = 104.0
const HEM: float = 0.13
const SHOULDER: Vector3 = Vector3(0.21, 0.5, 0.05)  # out, up, down the screen when it is nearer
## He turns at most this far a tick, and looks this far off Rivet to where he goes (rad).
const TURN: float = 0.16
const LOOK_AWAY: float = 1.0
## Ticks of the fall: thrown back, down on the ground, and the bounce; then he lies and fades.
const REEL: int = 7
const FALL: int = 15
const BOUNCE: int = 9
const LIES: int = 420
const FADE: int = 60
## His hip over the ground and out to each side, and a boot's height (shares of him).
const HIP: Vector2 = Vector2(0.09, 0.24)
const ANKLE: float = 0.19


class Part:
	var piece: StringName
	var xf: Transform2D


var feet: KronkCultFeet = KronkCultFeet.new()
var pose: KronkCultPose = KronkCultPose.new()
var facing: Vector2 = Vector2.ZERO
## Ticks since he was beaten, -1 while he stands.
var down: int = -1
var _chain: KronkCultChain = KronkCultChain.new()
var _curl: float = 1.0
var _over: float = 1.0
var _out: Array[Part] = []


## `ticks` sim ticks on; `beat` = the fight's tick.
func step(f: BossFight, beat: int, ticks: int) -> void:
	if f.state == BossFight.State.DEFEATED:
		if down < 0:
			var away: Vector2 = (
				f.body.hurt_dir if f.body.hurt_dir != Vector2.ZERO else -f.body.facing
			)
			_over = -1.0 if away.x < 0.0 else 1.0
		down += ticks
	if facing == Vector2.ZERO:
		facing = f.body.facing
	feet.step(f.body.pos, facing, ticks, f.state == BossFight.State.ACTIVE)
	for _i: int in ticks:
		facing = facing.rotated(clampf(facing.angle_to(_look(f)), -TURN, TURN))
		pose.step(f, screen(facing), screen(_hook_side()), feet, beat)
	_chain.step(f.body.pos, facing)


## Walking he looks where he goes, striking at Rivet.
func _look(f: BossFight) -> Vector2:
	var to: Vector2 = f.body.facing
	if f.state != BossFight.State.IDLE or feet.vel.length() < 1.0:
		return to
	return to.rotated(clampf(to.angle_to(feet.vel), -LOOK_AWAY, LOOK_AWAY))


func _hook_side() -> Vector2:
	return Vector2(facing.y, -facing.x)


static func screen(dir: Vector2) -> Vector2:
	return Vector2(dir.x, dir.y * ViewMode.shared().ground_k())


func alpha() -> float:
	return 1.0 - clampf(float(down - LIES) / FADE, 0.0, 1.0)


## Which of the five robes, 0 front .. 4 back.
func column() -> int:
	return clampi(roundi(atan2(-facing.y, absf(facing.x)) / (PI * 0.25)) + 2, 0, 4)


func mirrored() -> bool:
	return facing.x < 0.0 and column() in [1, 2, 3]


## Every piece from the farthest to the nearest, for a man standing at `pos` (m).
func parts(pos: Vector2) -> Array[Part]:
	_out = []
	if down >= REEL:
		_lie(pos)
		return _out
	var side: Vector2 = screen(_hook_side())
	var back: float = 1.0 if side.y > 0.0 else -1.0  # the hook's side is nearer the camera
	var up: bool = pose.now[KronkCultPose.HOOK_Y] < 0.0
	var hook_over: bool = side.y > -0.3 or (up and facing.y > -0.3)
	for link: Transform2D in _chain.links(pos):
		_add(&"chain", link)
	var trunk: Transform2D = _trunk(pos)
	for i: int in [0, 1] if feet.at[0].y < feet.at[1].y else [1, 0]:
		_leg(trunk, i)
	if not hook_over:
		_arm(trunk, side, true)
	if back > 0.0:
		_arm(trunk, -side, false)
	_add(StringName("body_%d" % column()), trunk * _flip(mirrored()))
	if back <= 0.0:
		_arm(trunk, -side, false)
	if hook_over:
		_arm(trunk, side, true)
	return _out


## Screen px about the ground point `m` (m).
static func on(m: Vector2) -> Transform2D:
	var k: float = ViewMode.shared().ground_k()
	return Transform2D(Vector2.RIGHT, Vector2(0.0, 1.0 / k), m * BossView.INK_PX_PER_M)


static func _flip(yes: bool) -> Transform2D:
	return Transform2D(Vector2(-1.0 if yes else 1.0, 0.0), Vector2.DOWN, Vector2.ZERO)


func _add(piece: StringName, xf: Transform2D) -> void:
	var p: Part = Part.new()
	p.piece = piece
	p.xf = xf
	_out.append(p)


## The robe: its hem's middle over his ground, sunk, pushed and leaning as the pose says.
func _trunk(pos: Vector2) -> Transform2D:
	var low: float = pose.now[KronkCultPose.LOW]
	var push: Vector2 = screen(facing) * pose.now[KronkCultPose.PUSH] * TALL
	var hem: Vector2 = push + Vector2(0.0, -HEM * TALL * (1.0 - clampf(low * 1.6, 0.0, 0.8)))
	var squat: Vector2 = Vector2(1.0 + low * 0.35, 1.0 - low * 0.75)
	return on(pos) * Transform2D(pose.now[KronkCultPose.LEAN], squat, 0.0, hem)


## A shin from under the robe down into its boot.
func _leg(trunk: Transform2D, i: int) -> void:
	var piece: StringName = &"boot_side"
	if absf(facing.x) < 0.5:
		piece = &"boot_front" if facing.y > 0.0 else &"boot_back"
	var flip: Transform2D = _flip(facing.x < 0.0 and piece == &"boot_side")
	var lift: float = feet.high[i] * BossView.INK_PX_PER_M
	var boot: Transform2D = on(feet.at[i]) * Transform2D(0.0, Vector2(0.0, -lift))
	var out: float = (
		HIP.x * signf(screen(_hook_side()).x) * (1.0 if i == KronkCultFeet.GOOD else -1.0)
	)
	var hip: Transform2D = on(Vector2.ZERO)
	hip.origin = trunk * (Vector2(out * absf(facing.y), HEM - HIP.y) * TALL)
	var shin: Vector2 = hip.affine_inverse() * (boot * Vector2(0.0, -ANKLE * TALL))
	var long: Vector2 = Vector2(maxf(shin.length(), 1.0) / shin_px(), 1.0)
	_add(&"leg", hip * Transform2D(shin.angle(), long, 0.0, Vector2.ZERO))
	_add(piece, boot * flip)


static func shin_px() -> float:
	return KronkCultMarks.BOX[&"leg"].size.x * TALL / KronkCultMarks.TALL


## An arm from its shoulder on `trunk` to the pose's hand; the hook's curl opens where he looks.
func _arm(trunk: Transform2D, side: Vector2, hook: bool) -> void:
	var from: Vector2 = Vector2(side.x * SHOULDER.x, side.y * SHOULDER.z - SHOULDER.y) * TALL
	var to: Vector2 = pose.hand(KronkCultPose.HOOK_X if hook else KronkCultPose.FIST_X)
	var bottom: float = to.orthogonal().dot(screen(facing)) * -1.0
	if hook and absf(bottom) > 0.2:
		_curl = signf(bottom)
	var size: Vector2 = Vector2(clampf(to.length(), 0.45, 1.3), _curl if hook else 1.0)
	var free: Transform2D = on(Vector2.ZERO)
	free.origin = trunk * from
	_add(&"hook" if hook else &"fist", free * Transform2D(to.angle(), size, 0.0, Vector2.ZERO))


## Thrown back, then the heap, which lands with a small bounce.
func _lie(pos: Vector2) -> void:
	var t: float = clampf(float(down - REEL) / float(FALL - REEL), 0.0, 1.0)
	var bounce: float = sin(clampf(float(down - FALL) / BOUNCE, 0.0, 1.0) * PI) * 3.0
	var piece: StringName = &"kneel" if t < 1.0 else &"heap"
	var lean: float = _over * 0.5 * t if t < 1.0 else 0.0
	var xf: Transform2D = Transform2D(lean, Vector2(_over * 8.0 * t, -bounce))
	_add(piece, on(pos) * xf * _flip(_over < 0.0))


## Where either boot's sole is drawn (m), read off the drawing itself; none once he is down.
func soles(pos: Vector2) -> Array[Vector2]:
	var drawn: Array[Vector2] = []
	for p: Part in parts(pos):
		if p.piece.begins_with("boot"):
			drawn.append(p.xf.origin / BossView.INK_PX_PER_M)
	if drawn.is_empty():
		return []
	if feet.at[0].y >= feet.at[1].y:
		drawn.reverse()
	return drawn
