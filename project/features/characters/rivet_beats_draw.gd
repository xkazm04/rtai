class_name RivetBeatsDraw
extends RefCounted
## n39 rivet: draws a RivetBeats beat on Rivet's drawn figure. RivetFrames calls card() after it
## placed the card (rotation, scale and position fresh that pose, so nothing adds up), and
## PlayerGuardView calls lean() on the guard pose it just placed. The lean shears about the boot
## line (RivetLean.snap_card's way), the slide moves the whole figure, the collar glow is a twin
## sprite that adds only the vermilion pixels of the same cell (rivet_collar_glow.gdshader).

const GLOW: NodePath = ^"feel_glow"
const SHAPE: StringName = &"beat_shape"
const NO_SHAPE: Vector3 = Vector3(0.0, 1.0, 1.0)
## The boss pitch's unarmed walk, run and knock grids are painted 27 % brighter and pinker than
## every other sheet of his (means (117, 76, 59) against (92, 63, 44)): filmed, he turned pink
## copper whenever he walked with the claw out. The factor per channel that levels the means.
const GRADE: Dictionary[String, Color] = {
	"p55/rivet_walk8.png": Color(0.79, 0.83, 0.75),
	"p55/rivet_run8.png": Color(0.78, 0.83, 0.75),
	"p55/rivet_knock.png": Color(0.78, 0.82, 0.73),
}
const SHADER: Shader = preload("res://features/characters/rivet_collar_glow.gdshader")

static var _mat: ShaderMaterial = null


static func of(rig: CutRig) -> RivetBeats:
	if not rig.has_meta(RivetBeats.META):
		return null
	var feel: RivetBeats = rig.get_meta(RivetBeats.META)
	return feel


## RivetFrames.step's last call on the placed card: the round's bend (n34 R1), then the beat.
static func finish(rig: CutRig, item: Sprite2D) -> void:
	RivetRecoilDraw.apply(rig, item)
	card(rig, item)


## The posed card: lean, size and slide of the beat on top of what RivetFrames placed.
static func card(rig: CutRig, item: Sprite2D) -> void:
	var feel: RivetBeats = of(rig)
	if feel == null:
		return
	grade(item)
	lean(rig, item)
	_hang(item, feel)
	if feel.beat != RivetBeats.Beat.NONE and not rig.dead:
		item.global_position += RivetBeatPose.slide(feel) * CharacterRigs.PX_PER_M
	var lit: bool = (
		item.self_modulate.a > 0.0 and (not rig.dead or feel.beat == RivetBeats.Beat.DEATH)
	)
	glow(item, RivetBeatPose.glow(feel) if lit else 0.0)


## The contact's hang: through IMPACT_HOLD the figure stays on the cell the blow landed in (his
## body's own pause; the screen's hit-stop is the impact lane's).
static func _hang(item: Sprite2D, feel: RivetBeats) -> void:
	if feel.beat != RivetBeats.Beat.IMPACT or feel.age >= RivetBeats.IMPACT_HOLD:
		return
	var cells: int = item.hframes * item.vframes
	if feel.held_frame < 0 or feel.held_cells != cells:
		feel.held_frame = item.frame
		feel.held_cells = cells
		feel.held_flip = item.flip_h
	else:
		item.frame = feel.held_frame
		item.flip_h = feel.held_flip


## Levels a sheet painted off his colours (GRADE); the alpha is the guard pose's and stays.
static func grade(item: Sprite2D) -> void:
	var path: String = str(item.get_meta(RivetFrames.ON, ""))
	var tint: Color = GRADE.get(path.trim_prefix(RivetStrips.DIR), Color.WHITE)
	if not RivetHalfSheet.on(item):  # n44; a half carries its metal in its own tint
		tint = RivetLevel.gain(path, item.frame, tint)
	var now: Color = item.self_modulate
	if now.r != tint.r or now.g != tint.g or now.b != tint.b:
		item.self_modulate = Color(tint.r, tint.g, tint.b, now.a)


## Shears and sizes `item` (placed, its origin on the boot line) by the beat.
static func lean(rig: CutRig, item: Node2D) -> void:
	reshape(item, shape(rig))


## The beat and his sway as (shear in radians, x factor, y factor); NO_SHAPE at rest.
static func shape(rig: CutRig) -> Vector3:
	var feel: RivetBeats = of(rig)
	if feel == null or (rig.dead and feel.beat != RivetBeats.Beat.DEATH):
		return NO_SHAPE
	var size: Vector2 = RivetBeatPose.scale(feel)
	if RivetClawSheet.shows(rig.head_card, RivetClawSheet.GRAB):
		size = Vector2.ONE  # n43 claw: he keeps his size while he grips a man
	if RivetDodge.shows(rig):  # n44: the drawing tucks and lands; only a perfect dodge pops
		var pop: float = size.x if feel.beat == RivetBeats.Beat.PERFECT else 1.0
		return Vector3(0.0, pop, pop)
	if rig.clips.rolling():  # the roll ball only pops: a shear would bend its spin
		return Vector3(0.0, size.x, size.x)
	var push: Vector2 = RivetBeatPose.push(feel)
	if rig.clips.strike_t < 0.0:  # a strike has its own lean (RivetLean) and the beat's
		push += feel.sway
	var d: Vector2 = push / maxf(RivetLean.SNAP_REF * height_m(), 0.01)
	var shear: float = atan(clampf(d.x, -0.6, 0.6))
	var tall: float = size.x * size.y * (1.0 - clampf(d.y, -0.5, 0.5)) / cos(shear)
	return Vector3(shear, size.x, tall)


static func reshape(item: Node2D, by: Vector3) -> void:
	if by == NO_SHAPE:
		return
	item.global_skew += by.x
	var gs: Vector2 = item.global_scale
	item.global_scale = Vector2(gs.x * by.y, gs.y * by.z)


## The guard sheet's row for `rig` this frame: the beat's, else `base` (PlayerGuardPose.Phase).
static func phase(rig: CutRig, base: int) -> int:
	var feel: RivetBeats = of(rig)
	if feel == null or not RivetFrames.drawn(rig):  # a ghost form or the parts rig: as before
		return base
	feel.falls = ViewMode.shared().art in ["p55", "p70"]
	return RivetBeatRows.fitted(feel, feel.guard_phase(base), RivetFrames.oct_of(rig))


## The facing the row is drawn in: his own, or the one that faces the blow (a hit, the fall).
static func oct(rig: CutRig, row: int) -> int:
	var feel: RivetBeats = of(rig)
	var own: int = RivetFrames.oct_of(rig)
	return RivetBeatRows.oct(feel, row, own) if feel != null else own


## The guard pose PlayerGuardView just placed over the card: the same lean, and the collar.
static func guard(rig: CutRig) -> void:
	var feel: RivetBeats = of(rig)
	var pose: Sprite2D = rig.head_card.get_node_or_null(^"guard_pose") as Sprite2D
	if feel == null or pose == null:
		return
	var by: Vector3 = shape(rig) if pose.visible else NO_SHAPE
	pose.set_meta(SHAPE, by)  # PlayerGuardPose places itself again, last in the frame
	reshape(pose, by)
	# A perfect parry's first ticks: the deflect is drawn over the flares that answer it (in a
	# clinch the star, the impact flare and the sparks all sat on him: filmed in the melee yard).
	var front: bool = pose.visible and feel.beat == RivetBeats.Beat.PERFECT and feel.bracing()
	pose.z_as_relative = not front
	pose.z_index = RenderingServer.CANVAS_ITEM_Z_MAX if front else 0
	glow(pose, RivetBeatPose.glow(feel) if pose.visible else 0.0)


## His standing height on screen (m) under the current art key.
static func height_m() -> float:
	var art: String = ViewMode.shared().art
	var h: float = RivetFrames.HEIGHT_BY_ART.get(art, RivetFrames.HEIGHT_M)
	return h * RivetFrames.height_k * PlayerScale.k()


## The collar's glow over `src` (the card or the guard pose): `amount` 0 hides it.
static func glow(src: Sprite2D, amount: float) -> void:
	var twin: Sprite2D = src.get_node_or_null(GLOW) as Sprite2D
	if amount <= 0.01:
		if twin != null:
			twin.hide()
		return
	if twin == null:
		twin = Sprite2D.new()
		twin.name = GLOW.get_name(0)
		twin.centered = false
		twin.material = _material()
		src.add_child(twin)
	twin.texture = src.texture
	twin.hframes = src.hframes
	twin.vframes = src.vframes
	twin.frame = src.frame
	twin.offset = src.offset
	twin.flip_h = src.flip_h
	RivetPress.mirror(src, twin)  # n45
	_material().set_shader_parameter(&"amount", clampf(amount, 0.0, 1.0))
	twin.show()


static func _material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = SHADER
	return _mat
