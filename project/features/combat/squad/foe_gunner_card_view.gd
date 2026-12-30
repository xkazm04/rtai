class_name FoeGunnerCardView
extends CastFarCard
## Robot gunner A drawn as a whole sprite at his robot rig's ground point. The rig stays the
## body (sim, hit shove, power-down); with the card on, the sprite is its only drawing.

const CARD: StringName = &"robot_gunner_card"
const ID: StringName = &"robot_gunner"
const HIT_HOLD_S: float = 0.20

var pose: CastCardPose = CastCardPose.new()
var _shadow: CardContactShadow
var _planted: Transform2D
var _planted_row: int = -1
var _runner: int = -1
var _brace: FoeGunnerBrace = FoeGunnerBrace.new() if FoeGunnerBrace.on() else null  # n45


func _init() -> void:
	_shadow = CardContactShadow.mount(self)


## The sprite is a sibling so hiding the articulated rig also hides its detail children.
static func show_rig(host: ArenaRobotRigs, h: Fighter, rig: CutRig, shown: bool) -> bool:
	if h.archetype != ID:
		return shown
	var card: FoeGunnerCardView = rig.get_meta(CARD) if rig.has_meta(CARD) else null
	var sheets: CastCards.Sheets = CastCards.current(h.archetype)
	if sheets == null:
		if card != null:
			card.hide()
		return shown
	if card == null:
		card = FoeGunnerCardView.new()
		host.add_child(card)
		rig.set_meta(CARD, card)
		@warning_ignore("return_value_discarded")
		rig.tree_exiting.connect(card.queue_free, CONNECT_ONE_SHOT)
	card.pose.sheets = sheets
	if host.pipe != null:
		card.pose.death_length = host.pipe.table.length(&"death_robot")
	card.update_fighter(h, host.arena)
	card.sync_tint(rig.is_tinted())
	card.visible = shown
	return false


func update_fighter(h: Fighter, arena: CombatArena) -> void:
	var moved: bool = pose.previous.is_finite() and pose.previous != h.pos
	pose.travel(h.pos)
	pose.run_velocity = FoeGaitDrive.run_velocity(h, arena, pose.sheets)
	pose.observe_step(EnemyRigFeed.contact_on(arena), arena.tick, moved)
	_track_run(h.id)
	pose.hit_hold = HIT_HOLD_S
	pose.opens_on_hit = false
	pose.attack = pose.stance(h, arena, FoeCastView.attack_row(h, arena))
	if _brace != null:
		_man_cannon(h, arena)
	draw_pose(pose, h, moved, arena.tick)
	if not pose.contact_step:
		_hold_stop(moved)
	var ground: Vector2 = h.pos * SimConst.PX_PER_M
	if _brace != null and _brace.row >= 0 and h.alive():
		transform = FoeGunnerBrace.sunk(transform, ground, _brace.tall)
		position += _brace.lag * SimConst.PX_PER_M
		ground += _brace.lag * SimConst.PX_PER_M
		if _brace.row != FoeGunnerBrace.DOWN:
			FoeGunnerMuzzle.publish(self, h)
	_shadow.follow(self, ground)


## n45: from the first tick of the wind-up to the last shell's kick he is drawn at the cannon.
func _man_cannon(h: Fighter, arena: CombatArena) -> void:
	var braced: CastCards.Sheets = FoeGunnerBrace.sheets_of(pose.sheets)
	StreetStrips.prefetch(braced.attack)  # a worker reads it while he walks up, once
	var mind: SquadMind = arena.squad_ai.minds.get(h.id) if arena.squad_ai != null else null
	if mind == null:
		return
	var arch: EnemyRoster.Archetype = mind.agent.arch
	var told: int = arch.sig.plant_ticks if arch.sig != null else arch.telegraph_ticks
	var age: int = arena.tick - mind.agent.shot_tick
	_brace.pos = h.pos
	_brace.read(arena.tick, h.tell_left, told, h.burst_left, age)
	if _brace.row >= 0:
		pose.sheets = braced
		pose.attack = _brace.row


## A halt keeps the last planted drawing and placement, so the body does not jump to the plain
## standing cell (18 px at 32 px/m): a stop adds nothing to the walk's own drawing steps.
func _hold_stop(moved: bool) -> void:
	if texture.resource_path != pose.sheets.walk:
		_planted_row = -1
	elif moved:
		_planted = transform
		_planted_row = frame_coords.y
	elif _planted_row >= 0:
		transform = _planted
		frame_coords.y = _planted_row


## A whole machine card never enters the human rig pool. Its own previous
## drawing still matters when a heavy turn crosses the run threshold.
func _track_run(actor: int) -> void:
	if not pose.contact_step:
		pose.contact_steps = null
		return
	if pose.contact_steps == null or actor != _runner:
		pose.contact_steps = FoeHandoff.new()
		_runner = actor
		if _contact != null:
			_contact.reset()
	pose.contact_steps.begin()
