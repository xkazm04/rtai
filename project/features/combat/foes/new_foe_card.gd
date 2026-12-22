class_name NewFoeCard
extends CastFarCard
## A whole figure at the robot rig's ground point. Its five facings and eight poses
## (tools/art/new_foe_pack.py) follow the kind's actual wind-up and strike clocks.

const CARD: StringName = &"new_foe_card"
const ART: String = "res://features/combat/foes/art/%s.png"
const CELL: Vector2 = Vector2(512.0, 288.0)
const FOOT: Vector2 = Vector2(256.0, 264.0)
## The standing figure's height in the card, and in metres per kind.
const STAND_PX: float = 190.0
const HEIGHT_M: Dictionary[StringName, float] = {
	&"pouncer": 2.0, &"winch": 2.2, &"lobber": 2.1, &"snapper": 2.3
}
const ROWS: int = 8
const ROW_HIT: int = 3
const POSE_ROW: Dictionary[StringName, int] = {
	&"tell_a": 4, &"strike_a": 5, &"tell_b": 6, &"strike_b": 7, &"stagger": ROW_HIT
}
## The drawing a kind rests in after an attack: the pouncer folded low, the winch's arm still
## out, the lobber's arm still up from the throw.
const RECOVER_ROW: Dictionary[StringName, int] = {
	&"pouncer": 4, &"winch": 7, &"lobber": 5, &"snapper": 6
}
const HIT_TICKS: int = 12
const STRIDE_M: float = 0.55
const LEAP_LIFT_M: float = 0.9
## Sideways tremble (px) of the loaded springs once the leap is locked.
const LOCK_SHAKE_PX: float = 1.6
## The lock glint sits this share of the kind's height above its feet.
const HEAD_K: float = 0.8
## n40 foes: the slumped drawing's top, as a share of the standing card's (FigureTop).
const DOWN_TOP_K: float = 0.6

var kind: StringName = &""
var _quiet: bool
var _k: float = 1.0
var _card: Texture2D
var _down: bool = false
var _walked: float = 0.0
var _last: Vector2 = Vector2.INF
var _marks: NewFoeMarks
var _shadow: NewFoeMarks
var _neck: SnapperNeck
var _support: FoeSupport


## Called for every machine each frame: false hides the articulated rig under the card.
static func show_rig(host: ArenaRobotRigs, h: Fighter, rig: CutRig, shown: bool) -> bool:
	if not NewFoes.is_kind(h.archetype):
		return shown
	var card: NewFoeCard = rig.get_meta(CARD) if rig.has_meta(CARD) else null
	if card == null:
		card = NewFoeCard.new()
		card.setup(h.archetype)
		host.add_child(card)
		rig.set_meta(CARD, card)
		@warning_ignore("return_value_discarded")
		rig.tree_exiting.connect(card.queue_free, CONNECT_ONE_SHOT)
	card.update_fighter(h, host.arena)
	card.sync_tint(rig.is_tinted())
	card.visible = shown
	return false


func setup(p_kind: StringName) -> void:
	kind = p_kind
	_card = load(ART % kind)
	texture = _card
	centered = false
	if NewFoesN40.on():
		process_priority = StanceSlump.PRIORITY + 1  # n40 foes: after the slump (_process)
	hframes = RigHeadCard.FRAMES
	vframes = ROWS
	offset = -FOOT
	_k = HEIGHT_M[kind] * SimConst.PX_PER_M / STAND_PX
	_shadow = NewFoeMarks.new()
	_shadow.show_behind_parent = true
	_shadow.material = ContactHatch.material()  # n39 gfx: pen strokes under --look-n39, else null
	_shadow.shadow_r = (0.62 if kind == NewFoes.WINCH else 0.5) * SimConst.PX_PER_M
	add_child(_shadow)
	_marks = NewFoeMarks.new()
	add_child(_marks)
	if kind == NewFoes.SNAPPER:
		_neck = SnapperNeck.new()
		add_child(_neck)


func update_fighter(h: Fighter, arena: CombatArena) -> void:
	var brain: NewFoeBrain = NewFoes.brain_for(arena, h) if h.alive() else null
	var ground: Vector2 = h.pos * SimConst.PX_PER_M
	if _last.is_finite():
		_walked += _last.distance_to(h.pos)
	var moved: bool = _last.is_finite() and _last.distance_to(h.pos) > 0.004
	_last = h.pos
	var face: Vector2i = RigHeadCard.frame_of(h.facing.angle())
	_quiet = h.archetype == NewFoes.POUNCER and StreetPerformance.quiet(h, arena)
	var down: bool = NewFoesN40.broken(arena, h)  # n40 foes: a broken one draws its own body
	var held: bool = down or NewFoesN40.held(arena, h)  # a stunned one its recoil
	var drawn: NewFoeBrain = null if held else brain  # no leap, tremble or glint frozen by it
	_draw_down(down and not NewFoeDown.rising(arena, h))
	var row: int = NewFoeDown.broken_row(h.id, arena.tick) if _down else ROW_HIT
	frame_coords = Vector2i(face.x, row if held else row_of(h, drawn, arena.tick, moved))
	flip_h = face.y == 1
	var at: Vector2 = ground - Vector2(0.0, lift_px(drawn, arena.tick))
	at.x += lock_shake(drawn, arena.tick)
	transform = Transform2D(0.0, Vector2.ONE * _k, 0.0, at)
	_step(arena, face, at, drawn != null and at == ground)
	FoeFootprint.publish(self, _support)
	_jolt_on_hit(h, arena.tick, ground)
	var inv: Transform2D = transform.affine_inverse()
	_shadow.transform = inv * Transform2D(0.0, ground)
	_marks.transform = inv
	_marks.cable(self, h, brain as WinchBrain, held)
	_marks.shell(self, brain as LobberBrain, arena.tick, held)
	if _neck != null:
		_neck.transform = inv
		_neck.read(self, h, brain as SnapperBrain, held)
	var head: Vector2 = at - Vector2(0.0, HEIGHT_M[kind] * HEAD_K * SimConst.PX_PER_M)
	_marks.glint(head, locked(drawn, arena.tick), arena.tick)


func _step(arena: CombatArena, face: Vector2i, at: Vector2, on_ground: bool) -> void:
	if not on_ground or frame_coords.y > 2 or not EnemyRigFeed.contact_on(arena):
		_support = null
		return
	if _support == null:
		_support = FoeSupport.new(FoeSupportProfile.pair(kind))
	transform = _support.draw(at, face, Vector2.ONE * _k, Vector2.ZERO)
	frame_coords.y = _support.row


## n40 foes: the share of the cell's height FigureTop puts the figure's top at (its bar, the
## stance book's sparks): lower while a broken kind slumps in its down drawing; 1 otherwise.
static func top_k(card: Sprite2D) -> float:
	var own: NewFoeCard = card as NewFoeCard
	return DOWN_TOP_K if own != null and own._down else 1.0


## n40 foes: a broken kind with a down card is drawn from it, and the slump's lean is taken off
## (its drawing already sags).
func _draw_down(down: bool) -> void:
	var tex: Texture2D = NewFoeDown.texture(kind) if down else null
	if (tex != null) == _down:
		return
	_down = tex != null
	texture = tex if _down else _card
	vframes = NewFoeDown.ROWS if _down else ROWS


## n40 foes: a hit shoves and tilts the card along the blow (MachineJolt, CastFarCard._process),
## as every other machine's card does; the n39 cards only flashed, and through a wind-up or a
## strike drawing a hit read as nothing at all.
func _jolt_on_hit(h: Fighter, tick: int, at: Vector2) -> void:
	if not (NewFoesN40.on() and h.alive() and MachineJolt.on()):
		return
	_jolt_age = _watch_blow(h, tick)
	_jolt_blow = h.hurt_dir if h.hurt_dir != Vector2.ZERO else -h.facing
	_jolt_at = at


func _process(_delta: float) -> void:
	settle_jolt()  # CastFarCard's own _process
	if _down:
		rotation = 0.0


## The card row of fighter `h` now.
func row_of(h: Fighter, brain: NewFoeBrain, tick: int, moved: bool) -> int:
	if not h.alive() or brain == null:
		return ROW_HIT if not h.alive() else 0
	if brain.pose == NewFoeBrain.RECOVER:
		return RECOVER_ROW[kind]
	if POSE_ROW.has(brain.pose):
		return POSE_ROW[brain.pose]
	if tick - h.hurt_tick < HIT_TICKS:
		return ROW_HIT
	return 1 + int(_walked / STRIDE_M) % 2 if moved else 0


## The leap's arc over the ground, in px (the shadow stays under it).
func lift_px(brain: NewFoeBrain, tick: int) -> float:
	if brain == null or kind != NewFoes.POUNCER or brain.phase != PouncerBrain.P_LEAP:
		return 0.0
	return sin(PI * brain.progress(tick)) * LEAP_LIFT_M * SimConst.PX_PER_M


## True for the ticks a first attack's aim is locked: the moment a sidestep starts to work.
func locked(brain: NewFoeBrain, tick: int) -> bool:
	if brain == null or not brain.attacking() or brain.pose != NewFoeBrain.TELL_A:
		return false
	return brain.until - tick <= brain.row.ticks("lock_s") + brain.lock_more


func lock_shake(brain: NewFoeBrain, tick: int) -> float:
	if _quiet or brain == null or brain.pose != NewFoeBrain.TELL_A or kind != NewFoes.POUNCER:
		return 0.0
	if brain.until - tick > brain.row.ticks("lock_s"):
		return 0.0
	return LOCK_SHAKE_PX if tick % 4 < 2 else -LOCK_SHAKE_PX
