class_name KronkTrunk
extends RefCounted
## Render only. The torso leans and dips about the hip. The walk shear
## holds the stance foot at the sole line (255 of the 288 px sheet).

const HIP_K: float = 0.556
const SOLE_K: float = 0.885
const TORSO_CELL: float = 320.0
const TORSO_HIP: Vector2 = Vector2(160.0, 250.0)
const SHEET_CELL: float = 288.0
## Optional art in five columns, front to back.
const TORSO: String = "res://features/bosses/kronk/art/kronk_trunk.png"
const LEGS: String = "res://features/bosses/kronk/art/kronk_legs.png"
## --boss-poses. The broken trunk lists and vents steam at the turret ring.
const BROKEN: String = "res://features/bosses/kronk/art/kronk_trunk_broken.png"
## REACH leads with a shoulder, REAR lifts both, WIND twists, BRACE crouches.
const POSE_DIR: String = "res://features/bosses/kronk/art/kronk_trunk_%s.png"
const POSES: Array[StringName] = [&"reach", &"rear", &"wind", &"brace", &"recoil", &"struck"]
## Recoil from a perfect parry and collapse under a counter win over BROKEN.
const HURT_POSES: Array[StringName] = [&"recoil", &"struck"]
## The active pose is held HOLD_TICKS into recovery.
const TELL_POSE: Dictionary[StringName, StringName] = {
	&"claw_jab": &"brace",
	&"magnet_pull": &"reach",
	&"magnet_slam": &"rear",
	&"magnet_slam_twin": &"rear",
	&"stomp": &"rear",
	&"crane_sweep": &"wind",
	&"claw_back": &"wind",
}
const BLOW_POSE: Dictionary[StringName, StringName] = {
	&"claw_jab": &"reach",
	&"magnet_pull": &"brace",
	&"magnet_slam": &"brace",
	&"magnet_slam_twin": &"brace",
	&"stomp": &"brace",
	&"scrap_hurl": &"reach",
}
const HOLD_TICKS: int = 10

var pins: Vector4 = Vector4.INF
var sockets: bool
var fixed_aim: bool
var facing: Vector2 = Vector2.RIGHT
var rise: float
var lean_px: Vector2 = Vector2.ZERO
var feet_px: Vector2 = Vector2.ZERO
var dip_px: float = 0.0
var tint: Color = Color.WHITE
## The same without the sheet's rust (his own trunk is painted in its colours).
var shade: Color = Color.WHITE
## Mirrored left to right (he faces left).
var flip: bool = false
## Kronk's own trunk (art/kronk_trunk.png: one TORSO_CELL square per view, front .. back), drawn
## over the legs in place of the sheet's trunk when it is there; `view` is the column.
var torso: Texture2D = null
var view: int = 0
var torso_broken: Texture2D = null
var broken: bool = false
## n39 r2: the blow's pose sheets by name, and the one to draw now (&"": his own trunk).
var poses: Dictionary[StringName, Texture2D] = {}
var pose: StringName = &""
## His own legs (with his own trunk only): drawn in place of the sheet's, in their own colours.
var legs: Texture2D = null
## n40: a pose strip of his own legs (KronkLegPose.draw, whole and unsheared); null = the walk.
var leg_pose: Texture2D = null
var transfer: KronkTransfer


## Loads his own trunk and legs where they exist.
func load_art() -> void:
	if ResourceLoader.exists(TORSO):
		torso = load(TORSO) as Texture2D
	if torso != null and ResourceLoader.exists(LEGS):
		legs = load(LEGS) as Texture2D
	if torso != null and ResourceLoader.exists(BROKEN):
		torso_broken = load(BROKEN) as Texture2D
	for id: StringName in POSES if torso != null else []:
		if ResourceLoader.exists(POSE_DIR % id):
			poses[id] = load(POSE_DIR % id) as Texture2D


## n39 r2: the trunk pose the fight shows now (&"": his own trunk; also with the flag off).
static func pose_of(f: BossFight) -> StringName:
	if f == null or not BossPoseFlag.on():
		return &""
	if BossHurt.counter_age(f) >= 0:
		return &"struck"
	if BossHurt.perfect_age(f) >= 0:
		return &"recoil"
	if BossHurt.guarding(f):
		return &"brace"  # a hit glanced off his brace: he hunches behind his shoulders
	if f.attack == null:
		return &""
	if f.state == BossFight.State.WINDUP:
		return TELL_POSE.get(_row(f), &"")
	if f.state == BossFight.State.ACTIVE and KronkWind.swings(f):
		return &"reach"  # n45: his shoulder goes with the swing
	var held: bool = f.state == BossFight.State.RECOVER and f.t >= 0 and f.t <= HOLD_TICKS
	if f.state == BossFight.State.ACTIVE or held:
		return BLOW_POSE.get(_row(f), &"")
	return &""


## n40 (--bossart-n40): the delayed slam (the duel's extra row) is posed as the slam it delays.
static func _row(f: BossFight) -> StringName:
	var slow: bool = f.attack.id == &"magnet_slam_slow" and BossArtN40.on()
	return &"magnet_slam" if slow else f.attack.id


## n39: Rivet's defence has paid and Kronk should look it: his stance is broken (DOWN), a parry
## has his recovery running long (KronkPress.reel: t under 0), or the parry is fresh (BossHurt).
static func is_broken(f: BossFight, stance: BossStance) -> bool:
	if f == null or not BossPoseFlag.on():
		return false
	var reeling: bool = f.state == BossFight.State.RECOVER and f.t < 0
	var fell: bool = KronkGuardDrop.age(f) >= 0  # n45: Rivet worked his guard open
	return f.state == BossFight.State.DOWN or reeling or fell or BossHurt.parried(f, stance)


## `src` is the cell in the sheet (px), `dst` where it goes.
func draw(ci: CanvasItem, sheet_in: Texture2D, src: Rect2, dst: Rect2) -> void:
	if (leg_pose != null or transfer != null) and KronkLegPose.draw(self, ci, src, dst):
		return
	var sheet: Texture2D = legs if legs != null else sheet_in
	var tex: Vector2 = sheet.get_size()
	var u0: float = (src.end.x if flip else src.position.x) / tex.x
	var u1: float = (src.position.x if flip else src.end.x) / tex.x
	var v0: float = src.position.y / tex.y
	var v1: float = src.end.y / tex.y
	var vh: float = lerpf(v0, v1, HIP_K)
	var x0: float = dst.position.x
	var x1: float = dst.position.x + dst.size.x
	var y0: float = dst.position.y
	var y1: float = dst.position.y + dst.size.y
	var yh: float = lerpf(y0, y1, HIP_K) + dip_px
	var top: Vector2 = lean_px + Vector2(0.0, dip_px)
	var foot: Vector2 = feet_px * ((1.0 - HIP_K) / (SOLE_K - HIP_K))
	var c: Color = shade if legs != null else tint
	var cols: PackedColorArray = PackedColorArray([c, c, c, c])
	ci.draw_polygon(
		PackedVector2Array(
			[Vector2(x0, yh), Vector2(x1, yh), Vector2(x1, y1) + foot, Vector2(x0, y1) + foot]
		),
		cols,
		PackedVector2Array([Vector2(u0, vh), Vector2(u1, vh), Vector2(u1, v1), Vector2(u0, v1)]),
		sheet
	)
	if torso == null:
		ci.draw_polygon(
			PackedVector2Array(
				[Vector2(x0, y0) + top, Vector2(x1, y0) + top, Vector2(x1, yh), Vector2(x0, yh)]
			),
			cols,
			PackedVector2Array(
				[Vector2(u0, v0), Vector2(u1, v0), Vector2(u1, vh), Vector2(u0, vh)]
			),
			sheet
		)
	else:
		torso_on(ci, Vector2((x0 + x1) * 0.5, yh), dst.size.x / SHEET_CELL)


## His own trunk over the legs: its hip point on `hip`, `k` dst px per sheet px; the top leans.
func torso_on(ci: CanvasItem, hip: Vector2, k: float) -> void:
	var cols: PackedColorArray = PackedColorArray([shade, shade, shade, shade])
	var tl: Vector2 = hip - TORSO_HIP * k
	var side: float = TORSO_CELL * k
	var key: StringName = pose if poses.has(pose) else &""
	var art: Texture2D = poses.get(pose, torso)
	if broken and torso_broken != null and not (pose in HURT_POSES and poses.has(pose)):
		art = torso_broken
		key = &"broken"
	if sockets:
		pins = KronkSockets.pins(self, key, hip, k)
	tl.y -= KronkSockets.HINGE * rise * k
	var height: float = side * (1.0 + rise)
	var n: float = art.get_size().x / TORSO_CELL
	var u0: float = (float(view) + (1.0 if flip else 0.0)) / n
	var u1: float = (float(view) + (0.0 if flip else 1.0)) / n
	ci.draw_polygon(
		PackedVector2Array(
			[
				tl + lean_px,
				tl + Vector2(side, 0.0) + lean_px,
				tl + Vector2(side, height),
				tl + Vector2(0.0, height)
			]
		),
		cols,
		PackedVector2Array(
			[Vector2(u0, 0.0), Vector2(u1, 0.0), Vector2(u1, 1.0), Vector2(u0, 1.0)]
		),
		art
	)
