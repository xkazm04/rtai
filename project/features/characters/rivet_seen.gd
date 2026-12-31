class_name RivetSeen
extends Node2D
## n44 seen (`--seen-n44`): you never lose Rivet in a close fight. His drawn figure is printed once
## more over everything else on the actors canvas (the `hero_over` band): his ink lines, his collar
## and the paper keyline round him in full, his flat fills at FILL (rivet_seen.gdshader). A boss he
## stands behind, a man in front of him, a hit burst or his own ghost is thinned over his figure
## and nowhere else. Where nothing covers him his colours land on his own colours and no more than
## his keyline moves, so there is nothing to switch on, to fade or to pop. Two or three sprites, no
## pass, no viewport. Render only.

const FLAG: String = "--seen-n44"
const BAND: StringName = &"hero_over"
const SHADER: String = "res://assets/shaders/rivet_seen.gdshader"
## How strongly his flat fills print over what covers them.
const FILL: float = 0.7
## A man he holds by the neck (n43 claw's finisher) is his own picture, not cover: the print rests
## through the hold and comes back over this many ticks, as the thrown body leaves him. So it does
## while he gets into his car or out of it (n45, VehicleDoorView): the car covers him then.
const BACK_TICKS: float = 10.0
## card_keyline.gdshader's strength.
const KEYLINE: float = 0.9
## The pieces of his figure, bottom up: the running legs under an action (RivetHalves), his card,
## the guard or hit pose that stands in for it (PlayerGuardPose).
const PIECES: Array[NodePath] = [^"halves_legs", ^".", ^"guard_pose"]
## After PlayerGuardPose (1000), the last to place him.
const LAST: int = 1001

## A test or a dev scene pins the answer here: 1 on, 0 off, -1 = read the launch flags.
static var forced: int = -1

static var _shared: ShaderMaterial = null

## What the twins print with (a dev scene swaps it).
var paint: Material = null
var _layer: Node = null
var _rig: CutRig = null
var _rest: float = 1.0
var _when: float = 0.0
var _twins: Array[Sprite2D] = []
var _soles: Array[RivetSoleSheet] = []


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## The hook (RigCastShadows.attach): the second print on the actor `layer`; nothing when off.
static func attach(layer: Node) -> void:
	if not on() or not ViewMode.shared().cards:
		return
	var s: RivetSeen = RivetSeen.new()
	s._layer = layer
	s.name = &"rivet_seen"
	s.z_index = RenderLayers.z(BAND)
	s.process_priority = LAST
	layer.add_child(s)


## True when this body prints through whatever hides it: the occluders leave their ink figure out.
static func shows_through(rig: CutRig) -> bool:
	return on() and rig != null and rig.plan.art_dir == "rivet" and RivetFrames.drawn(rig)


static func material_of() -> ShaderMaterial:
	if _shared == null:
		_shared = ShaderMaterial.new()
		_shared.shader = load(SHADER)
		_shared.set_shader_parameter(&"paper", PaletteTokens.shared().color(&"paper"))
		_shared.set_shader_parameter(&"fill", FILL)
	_shared.set_shader_parameter(&"strength", KEYLINE if CardKeyline.on() else 0.0)
	return _shared


func _ready() -> void:
	paint = material_of()
	for i: int in PIECES.size():
		var twin: Sprite2D = Sprite2D.new()
		twin.centered = false
		twin.hide()
		add_child(twin)
		_twins.append(twin)
		_soles.append(RivetSoleSheet.new())


func _process(_delta: float) -> void:
	follow(_rivet())


## Lays the twins on `rig`'s drawn figure; hides them when he is not one (null, a car, the parts).
func follow(rig: CutRig) -> void:
	var card: Sprite2D = rig.head_card if rig != null and RivetFrames.drawn(rig) else null
	if card != null:
		_hold(rig, card)
	for i: int in PIECES.size():
		var from: Sprite2D = null
		if card != null:
			from = card if i == 1 else card.get_node_or_null(PIECES[i]) as Sprite2D
		_lay(rig, from, i)


func _hold(rig: CutRig, card: Sprite2D) -> void:
	var ticks: float = maxf(rig.t_alive - _when, 0.0) / SimClock.TICK_DT
	_when = rig.t_alive
	if _in_door() or RivetClawSheet.shows(card, RivetClawSheet.GRAB):
		_rest = 0.0
	else:
		_rest = move_toward(_rest, 1.0, ticks / BACK_TICKS)


func _in_door() -> bool:
	if not _layer.has_meta(VehicleDoorView.META):
		return false
	var door: VehicleDoorView = _layer.get_meta(VehicleDoorView.META)
	return door.walking()


func _lay(rig: CutRig, from: Sprite2D, i: int) -> void:
	var twin: Sprite2D = _twins[i]
	var a: float = 0.0
	if from != null and from.texture != null and from.is_visible_in_tree():
		a = from.self_modulate.a * from.modulate.a * _rest
	twin.visible = a > 0.0
	if a <= 0.0:
		return
	twin.texture = from.texture
	twin.hframes = from.hframes
	twin.vframes = from.vframes
	twin.frame = from.frame
	twin.offset = from.offset
	twin.flip_h = from.flip_h
	twin.texture_filter = from.texture_filter
	var own: Material = rig.head_card.material if from.use_parent_material else from.material
	var plain: bool = own == null or own == CardKeyline.material()
	twin.material = paint if plain else own  # a hit's flash and a round's bend bring their own
	twin.self_modulate = Color(from.self_modulate, a if plain else a * FILL)
	twin.global_transform = MotionRigPose.placed(rig) * from.global_transform
	RivetHalfSheet.mirror(from, twin)
	RivetPress.mirror(from, twin)
	var bend: RivetSoleSheet = RivetPlant.bend(rig)
	if bend != null:
		bend.mirror(from, twin, _soles[i])
	else:
		_soles[i].release(twin)


func _rivet() -> CutRig:
	if _rig != null and is_instance_valid(_rig) and _rig.is_visible_in_tree():
		return _rig
	_rig = null
	for rig: CutRig in RigDepthSort.seen_on(_layer):  # n45: in a car he is sought every frame
		if rig.plan.art_dir == "rivet" and rig.is_visible_in_tree():
			_rig = rig
			break
	return _rig
