class_name RivetRecoilDraw
extends RefCounted
## n34 recoil R1: beside the whole figure's kick (RivetLean.snap_card) a round bends the drawn ARM
## and WEAPON on the card itself (rivet_recoil.gdshader): the gun turns up about his shoulder (the
## muzzle flip), folds back along the barrel, then eases to rest by the fire cell's last tick
## (REST_TICK), no pop back. The boots and body stay put. n43: on an armed walk or run grid his
## whole upper body rocks. Clocked by the kick's decay (RivetLean.age_ticks); weighted per gun in
## DRAW. Only on a cell with a measured muzzle. View only. `--gun-recoil-draw=off` keeps the body
## kick alone.

const SHADER: String = "res://features/characters/rivet_recoil.gdshader"
## The shoulder above the boot line, in drawn figure heights (RivetFrames.FIG_PX).
const SHOULDER_K: float = 0.45
## The arm + gun capsule's half width (110-space px).
const RADIUS_PX: float = 26.0
## The boot line's ends (+- this share of the figure height) stay put: no warp within FOOT_GUARD_PX
## of them (110-space px; the camera fire cell draws the gun between his boots).
const FOOT_K: float = 0.15
const FOOT_GUARD_PX: float = 14.0
## n43, on the run: his whole upper body rocks about his hips (HIP_K up) and bends between WAIST_K
## (still, whole; shares of the figure height), by ROCK of the standing lift.
const HIP_K: float = 0.30
const WAIST_K: Vector2 = Vector2(0.24, 0.40)
const ROCK: float = 0.6
## card_keyline.gdshader's strength.
const RIM: float = 0.9
## The rise: full this many ticks after the round (half on the round's own frame).
const RISE_TICKS: float = 1.0
## The fire cell holds FIRE_TICKS after a round (RivetFrames); the rest cell after it has no
## measured muzzle, so the recoil is back to 0 on the fire cell's last tick (else it pops).
const REST_TICK: float = RivetFrames.FIRE_TICKS - 1.0
## The fall's share of smoothstep (the rest is linear): a soft start, no steep middle.
const FALL_SMOOTH: float = 0.3
## Per gun: x = the muzzle's lift (110-space px, turned about the shoulder), y = the fold back along
## the barrel (110-space px), z = ticks held full, w = the rest tick (capped at REST_TICK).
## ZERO = no drawn recoil (the flamer's jet).
const DRAW_DEFAULT: Vector4 = Vector4(8.0, 3.0, 1.0, 6.0)
const DRAW: Dictionary[StringName, Vector4] = {
	&"pistol": Vector4(9.0, 4.0, 1.0, 6.0),
	&"gloria": Vector4(9.0, 5.0, 1.0, 6.0),
	&"machine_pistol": Vector4(5.0, 2.0, 0.0, 4.0),
	&"electro_gun": Vector4(8.0, 3.0, 1.0, 6.0),
	&"ray_gun": Vector4(8.0, 3.0, 1.0, 6.0),
	&"homing_shard": Vector4(8.0, 3.0, 1.0, 6.0),
	&"assault-rifle": Vector4(6.0, 3.0, 0.0, 5.0),
	&"plasma_rifle": Vector4(7.0, 4.0, 1.0, 6.0),
	&"shotgun": Vector4(12.5, 7.0, 1.0, 6.0),
	&"hand_cannon": Vector4(12.5, 7.0, 1.0, 6.0),
	&"rocket_launcher": Vector4(6.0, 10.0, 1.0, 6.0),
	&"mini_nuke": Vector4(6.0, 10.0, 1.0, 6.0),
	&"gatling": Vector4(2.0, 2.0, 0.0, 3.0),
	&"flamethrower": Vector4.ZERO,
}
const MAT: StringName = &"rivet_recoil_mat"
const NOW: StringName = &"rivet_recoil_now"

static var enabled: bool = true
static var _shader: Shader = null


## The recoil's envelope (0..1) `age` ticks after a round of `weapon`; 0 with no round up (INF).
static func envelope(weapon: StringName, age: float) -> float:
	var w: Vector4 = draw_of(weapon)
	if w == Vector4.ZERO or is_inf(age) or age < 0.0:
		return 0.0
	var rise: float = clampf((age + 1.0) / (RISE_TICKS + 1.0), 0.0, 1.0)
	var end: float = maxf(minf(w.w, REST_TICK), w.z + 0.001)
	var x: float = clampf((age - w.z) / (end - w.z), 0.0, 1.0)
	return rise * (1.0 - lerpf(x, smoothstep(0.0, 1.0, x), FALL_SMOOTH))


static func draw_of(weapon: StringName) -> Vector4:
	return DRAW.get(weapon, DRAW_DEFAULT)


## Each pose step (RivetFrames.step, after place): bends the card's arm + gun for this frame's
## recoil, or gives the card back its own material at rest.
static func apply(rig: CutRig, card: Sprite2D) -> void:
	var warp: Warp = warp_of(rig, card)
	var mat: ShaderMaterial = null
	if card.has_meta(MAT):
		mat = card.get_meta(MAT)
	if warp == null or rig.is_tinted():
		card.remove_meta(NOW)
		if mat != null and card.material == mat:
			card.material = CastFarCard.tint_of(false)  # n39 gfx: the keyline, null when off
		return
	if mat == null:
		if _shader == null:
			_shader = load(SHADER) as Shader
		mat = ShaderMaterial.new()
		mat.shader = _shader
		card.set_meta(MAT, mat)
	warp.feed(mat)
	card.material = mat
	card.set_meta(NOW, warp)


## This frame's warp on `card`, null at rest.
static func warp_of(rig: CutRig, card: Sprite2D) -> Warp:
	if not enabled or rig.dead or rig.clips.strike_t >= 0.0 or card.texture == null:
		return null
	var path: String = str(card.get_meta(RivetFrames.ON, ""))
	var weapon: StringName = RivetFrames.weapon_of(rig)
	var e: float = envelope(weapon, RivetLean.age_ticks(rig))
	var res: float = RivetWalk.res_of(card)
	var at: Vector2 = RivetMuzzle.point(path, card.frame) * res
	if RivetWalk.is_grid(card):  # n43: fired on the run, his arm kicks and his legs run on
		at = RivetArmedRun.point(path, card.frame) if RivetHalves.on() else RivetArmedRun.NONE
	if e <= 0.0 or at.x < 0.0:
		return null
	var w: Warp = Warp.new()
	w.tex_px = Vector2(card.texture.get_size())
	var size: Vector2 = w.tex_px / Vector2(card.hframes, card.vframes)
	@warning_ignore("integer_division")
	var row: int = card.frame / card.hframes
	var cell: Vector2 = Vector2(card.frame % card.hframes, row) * size
	w.cell_px = Vector4(cell.x, cell.y, size.x, size.y)
	w.pivot = Vector2(size.x * 0.5, -card.offset.y - SHOULDER_K * RivetFrames.FIG_PX * res)
	w.turn = w.pivot
	w.muzzle = at
	w.radius = RADIUS_PX * res
	var half: float = FOOT_K * RivetFrames.FIG_PX * res
	w.feet = Vector4(size.x * 0.5 - half, -card.offset.y, size.x * 0.5 + half, -card.offset.y)
	w.foot_guard = FOOT_GUARD_PX * res
	var k: Vector4 = draw_of(weapon)
	var d: Vector2 = w.muzzle - w.pivot
	var side: float = clampf(2.0 * d.x / maxf(d.length(), 1.0), -1.0, 1.0)
	w.theta = -k.x * res / maxf(d.length(), 1.0) * e * side
	w.fold = k.y * res * e
	if RivetWalk.is_grid(card):
		w.rock(-card.offset.y, RivetFrames.FIG_PX * res)
	for i: int in 3:  # keep the lifted muzzle inside the cell (a gun drawn near its top edge)
		if (w.muzzle + w.moved(w.muzzle)).y >= 2.0 * res:
			break
		w.theta *= 0.5
	return w


## The drawn muzzle's push this frame (cell texels, unmirrored) on `card`; ZERO at rest.
static func muzzle_push(card: Sprite2D) -> Vector2:
	if not card.has_meta(NOW):
		return Vector2.ZERO
	var w: Warp = card.get_meta(NOW)
	return w.moved(w.muzzle)


## One frame's warp: the shader's uniforms (cell texels) and its forward map.
class Warp:
	extends RefCounted
	var cell_px: Vector4
	var tex_px: Vector2
	var pivot: Vector2
	var muzzle: Vector2
	## Where it turns: the shoulder, or on the run his hips, with the bend's two heights.
	var turn: Vector2
	var waist: Vector2 = Vector2(-1.0, -1.0)
	var rim: float = 0.0
	var theta: float
	var fold: float
	var radius: float
	var feet: Vector4
	var foot_guard: float

	## The whole upper body in place of the arm, over boots at `foot`, `tall` texels high.
	func rock(foot: float, tall: float) -> void:
		var reach: float = maxf(muzzle.distance_to(pivot), 1.0)
		turn = Vector2(pivot.x, foot - HIP_K * tall)
		theta *= ROCK * reach / maxf(muzzle.distance_to(turn), 1.0)
		waist = Vector2(foot - WAIST_K.y * tall, foot - WAIST_K.x * tall)
		rim = RIM if CardKeyline.on() else 0.0

	## The push (cell texels) the warp gives the point `q` (cell texels): rivet_recoil.gdshader.
	func moved(q: Vector2) -> Vector2:
		var d: Vector2 = muzzle - pivot
		var t: float = (q - pivot).dot(d) / maxf(d.length_squared(), 1.0)
		var off: float = q.distance_to(pivot + d * clampf(t, 0.0, 1.6))
		var foot: float = minf(
			q.distance_to(Vector2(feet.x, feet.y)), q.distance_to(Vector2(feet.z, feet.w))
		)
		var wt: float = smoothstep(0.2, 0.7, t) * (1.0 - smoothstep(radius * 0.6, radius, off))
		if waist.y > 0.0:
			wt = smoothstep(0.0, 0.35, t) * (1.0 - smoothstep(radius * 0.45, radius * 0.8, off))
			wt = maxf(1.0 - smoothstep(waist.x, waist.y, q.y), wt)
		wt *= smoothstep(foot_guard * 0.4, foot_guard, foot)
		var turned: Vector2 = (q - turn).rotated(theta) + turn
		return (turned - q - d.normalized() * fold) * wt

	func feed(mat: ShaderMaterial) -> void:
		mat.set_shader_parameter("cell_px", cell_px)
		mat.set_shader_parameter("tex_px", tex_px)
		mat.set_shader_parameter("pivot", pivot)
		mat.set_shader_parameter("muzzle", muzzle)
		mat.set_shader_parameter("turn", turn)
		mat.set_shader_parameter("waist", waist)
		mat.set_shader_parameter("keyline", rim)
		mat.set_shader_parameter("theta", theta)
		mat.set_shader_parameter("fold", fold)
		mat.set_shader_parameter("radius", radius)
		mat.set_shader_parameter("feet", feet)
		mat.set_shader_parameter("foot_guard", foot_guard)
