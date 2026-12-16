class_name FoeShieldCardView
extends CastFarCard
## The door carrier uses a whole sprite at its robot rig's ground point.

const CARD: StringName = &"door_carrier_card"
const HEIGHT_M: float = 2.0
## The down-facing walk spans 158 source pixels at 55 degrees and 163 at 70.
const BODY_PX: float = 160.0
const HIT_HOLD_S: float = 0.20
const STEP_PX: float = (
	StreetQuestCards.STRIDE_M * SimConst.PX_PER_M / StreetWalkerCards.STRIDE_FRAMES
)

var pose: CastCardPose = CastCardPose.new()
var _walk_cell: int = -1
var _measured_walk: bool
var _shadow: CardContactShadow


func _init() -> void:
	_shadow = CardContactShadow.mount(self)


static func enabled(h: Fighter) -> bool:
	return ArenaRobotRigs.takes(h) and CastCards.current(h.archetype) != null


## The sprite is a sibling so hiding the articulated rig also hides its detail children.
static func show_rig(host: ArenaRobotRigs, h: Fighter, rig: CutRig, shown: bool) -> bool:
	if h.archetype != &"shield_robot":
		return shown
	var card: FoeShieldCardView = rig.get_meta(CARD) if rig.has_meta(CARD) else null
	var sheets: CastCards.Sheets = CastCards.current(h.archetype)
	if sheets == null:
		if card != null:
			card.hide()
		return shown
	if card == null:
		card = FoeShieldCardView.new()
		host.add_child(card)
		rig.set_meta(CARD, card)
		@warning_ignore("return_value_discarded")
		rig.tree_exiting.connect(card.queue_free, CONNECT_ONE_SHOT)
	sheets.walk = walk_sheet(sheets.walk)
	card.pose.sheets = sheets
	card.update_fighter(h, host.arena)
	card.sync_tint(rig.is_tinted())
	card.visible = shown
	return false


## The shipped four-drawing walk gives way to the one CastDoorAnchors.WALK selects (n29: the eight).
static func walk_sheet(path: String) -> String:
	if path.get_file() != CastDoorAnchors.FOUR:
		return path
	return path.get_base_dir().path_join(CastDoorAnchors.WALK)


func update_fighter(h: Fighter, arena: CombatArena) -> void:
	var moved: bool = pose.previous.is_finite() and pose.previous != h.pos
	pose.travel(h.pos)
	pose.observe_step(EnemyRigFeed.contact_on(arena), arena.tick, moved)
	pose.hit_hold = HIT_HOLD_S
	pose.opens_on_hit = false
	pose.attack = attack_row(h, arena)
	var last_ground: Vector2 = position
	draw_pose(pose, h, moved, arena.tick)
	if pose.contact_step and _contact != null:
		_walk_cell = -1
		_shadow.follow(self, h.pos * SimConst.PX_PER_M)
		return
	if not (moved and _plants(frame_coords.x)):
		_rescale(moved)
	if texture.resource_path == pose.sheets.walk and not _plants(frame_coords.x):
		var cell: int = frame * 2 + int(flip_h)
		if (
			moved
			and cell == _walk_cell
			and position.distance_squared_to(last_ground) <= STEP_PX * STEP_PX
		):
			position = last_ground
		_walk_cell = cell
	else:
		_walk_cell = -1
	_shadow.follow(self, h.pos * SimConst.PX_PER_M)


func _configure(data: CastCardPose, path: String) -> void:
	super._configure(data, path)
	_measured_walk = (
		path.get_file() == CastDoorAnchors.FOUR
		and _contact != null
		and LaunchArgs.value("--cop-step") != "off"
	)


## Place measured soles at the slab carrier's final size. Rescaling after a registered
## roll changes the distance between the planted boot and the upper body on exchange.
func _place(at: Vector2, face: Vector2i, moving: bool, data: CastCardPose) -> void:
	var nominal: Vector2 = _base_scale
	var plant: bool = _plants(face.x)
	if _contact != null and _contact.registered != null:
		_contact.registered.plant_diagonals = plant and face.x == 1
	if plant or (data.contact_step and _contact != null):
		_base_scale = Vector2.ONE * HEIGHT_M * data.sheets.body_scale * SimConst.PX_PER_M / BODY_PX
	super._place(at, face, moving, data)
	if not data.contact_step and plant and moving and face.x == 2:
		# The profile starts with zero travel. Commit its first moving foothold at
		# touchdown instead of easing the support shoe across the following ticks.
		var registered: StreetPatrolPose = _contact.registered
		position += registered.landing - registered.eased_landing
		registered.eased_landing = registered.landing
	_base_scale = nominal


func _plants(column: int) -> bool:
	return _measured_walk and column in [1, 2]


## The door's own height replaces the placement's base scale. A walking drawing keeps its
## anchored sole where the placement planted it, so the rescale cannot slide it (n29).
func _rescale(moved: bool) -> void:
	var sole: Vector2 = _sole_local()
	var planted: Vector2 = transform * sole
	scale = Vector2.ONE * HEIGHT_M * pose.sheets.body_scale * SimConst.PX_PER_M / BODY_PX
	if moved:
		position += planted - transform * sole


## The anchored sole of the drawn cell in the sprite's own space (zero when not anchored).
func _sole_local() -> Vector2:
	if _contact == null or _contact.registered == null:
		return Vector2.ZERO
	var p: StreetPatrolPose = _contact.registered
	var ink: Vector4 = p.marks[p.face * p.count + p.row]
	return Vector2(-ink.x if flip_h else ink.x, ink.y)


static func attack_row(h: Fighter, arena: CombatArena) -> int:
	var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
	if mind == null or mind.shield == null:
		return -1
	if mind.shield.lunge_left > 0:
		return 2
	var lock_ticks: int = ceili(mind.agent.arch.telegraph_ticks * 0.5)
	return CastCardPose.attack_frame(h.swing_left, lock_ticks, arena.tick - mind.agent.shot_tick)
