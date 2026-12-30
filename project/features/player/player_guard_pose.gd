class_name PlayerGuardPose
extends Sprite2D
## Four painted phases, each with five facings from front to back. The sprite shares the
## standing card's foot anchor. The card continues to pose underneath for the release.
## 05 GA-09: the sheet is a grid (a row per phase, AST-05's 4,096 px), each cell padded with
## SOLE_PAD empty rows under the soles (tools/art/rivet_guard.py).

enum Phase { REST = -1, LOW, MID, HELD, STAGGER, DEFLECT, HIT, FALL, LAND }

const CHILD: NodePath = ^"guard_pose"
const STRIP: String = "rivet_guard.png"
## n39 (--rivet-feel, RivetBeatRows): the rows past STAGGER live on a second sheet in this
## sheet's own layout and figure scale (tools/art/rivet_beat.py).
const BEAT_STRIP: String = "rivet_beat.png"
const PHASES: int = 4
const SOLE_PAD: int = 2

## n39 (--rivet-feel): the pose places itself once more after every other node of the frame (a
## card re-posed after PlayerGuardView would carry its child along).
static var late: bool = false

var _art: String
var _strip: String
var _px: float
var _size_k: float = 0.0


static func apply(card: Sprite2D, art: String, phase: Phase, octant: int) -> void:
	var pose: PlayerGuardPose = card.get_node_or_null(CHILD) as PlayerGuardPose
	if phase == Phase.REST or art not in ["p55", "p70"]:
		if pose != null and pose.visible:
			if card.self_modulate.a == 0.0:
				card.self_modulate.a = pose.self_modulate.a
			pose.hide()
		return
	if pose == null:
		pose = PlayerGuardPose.new()
		pose.name = CHILD.get_name(0)
		pose.centered = false
		pose.hide()
		card.add_child(pose)
	var strip: String = BEAT_STRIP if phase >= Phase.DEFLECT else STRIP
	if pose._art != art or pose._strip != strip:
		pose._set_strip(art, strip)
	# Hit flashes apply to both sheets. The recoil material samples only the gun card's cell.
	pose.use_parent_material = (
		not card.has_meta(RivetRecoilDraw.MAT)
		or card.material != card.get_meta(RivetRecoilDraw.MAT)
	)
	# The combo pitch mixer can write a fresh card alpha between consecutive guard frames.
	if not pose.visible or card.self_modulate.a != 0.0:
		pose.self_modulate = card.self_modulate
		card.self_modulate.a = 0.0
	pose.frame = (phase % PHASES) * RigHeadCard.FRAMES + RigHeadCard.OCT_FRAME[octant]
	if late:  # n39: the card's sheet grade (RivetBeatsDraw.GRADE) is not this sheet's
		var tint: Color = RivetLevel.gain(RivetPaint.sheet_of(pose), pose.frame)
		pose.self_modulate = Color(tint.r, tint.g, tint.b, pose.self_modulate.a)
	pose.show()
	pose.flip_h = RigHeadCard.OCT_FLIP[octant] == 1
	pose._size_k = pose._px * RivetFrames.height_k * PlayerScale.k()
	# n39 round 4: every row takes his standing strips' fit (the fall ends on their sprawl cell).
	pose._size_k *= RivetFit.of(art)
	pose._size_k /= RivetLevel.size(RivetPaint.sheet_of(pose), pose.frame)  # n44: his own size
	pose._place(card)


func _ready() -> void:
	process_priority = 1000


func _process(_delta: float) -> void:
	var card: Sprite2D = get_parent() as Sprite2D
	if late and visible and card != null and _size_k > 0.0:
		var by: Vector3 = get_meta(RivetBeatsDraw.SHAPE, RivetBeatsDraw.NO_SHAPE)
		_place(card)
		RivetBeatsDraw.reshape(self, by)
	if late:
		RivetGuardProp.follow(self)  # n39 round 4: a held weapon rides the pose placed just now


func _place(card: Sprite2D) -> void:
	var by: Vector2 = get_meta(RivetHalves.SHIFT, Vector2.ZERO)  # n43: a hit rides his legs
	var size: float = get_meta(RivetHalves.SIZE, 1.0)  # n43: at his running size
	global_transform = Transform2D(
		0.0, Vector2.ONE * _size_k * size, 0.0, card.global_position + by
	)


func _set_strip(art: String, strip: String) -> void:
	_art = art
	_strip = strip
	var path: String = RivetStrips.DIR.path_join(art).path_join(strip)
	texture = StreetStrips.get_tex(RivetPaint.twin(path))  # n45: his painted neck
	hframes = RigHeadCard.FRAMES
	vframes = PHASES
	var cell_width: float = texture.get_width() / float(hframes)
	var cell_height: float = texture.get_height() / float(vframes)
	offset = Vector2(-cell_width * 0.5, RivetStrips.foot_px(path) + SOLE_PAD - cell_height)
	var height: float = RivetFrames.HEIGHT_BY_ART.get(art, RivetFrames.HEIGHT_M)
	_px = height * CharacterRigs.PX_PER_M / (RivetFrames.FIG_PX * RivetRes.of(path))
