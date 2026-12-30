class_name TorqueBodyView
extends BossView
## Torque in the arena: TorqueCard (straight down the thug rig) and TorqueFx. Render only (SIM-03).

const HIT_SHOVE: float = 26.0
const MAX_STEPS: int = 4
## His forearms ride this share of the way up to his shoulder line.
const ARMS_K: float = 0.6
## Standing nearer the camera than Rivet he is drawn over Rivet's rig (its parts span 32 z).
const FRONT_Z: int = 40
## The thug card's gunmetal lifted toward the sheet's rusty tan, so he reads against the lot.
const RUST: Color = Color(1.0, 1.0, 1.0)
## Overheated, his whole body burns toward amber (the heat is on him, never on the floor).
const HOT: Color = Color(1.6, 1.05, 0.55)
## His own sheets are brass already: the thug's HOT burnt them to a flat orange with no detail
## left, so on them the fever is a warm cast that keeps the plates readable.
const HOT_OWN: Color = Color(1.22, 1.0, 0.8)
## The thug's walk sheet was painted warmer than its attack and hit sheets: this pulls it to them,
## so he does not change colour between a step and a blow.
const WALK_MATCH: Color = Color(0.7, 0.73, 0.82)
const PHASE_GLOW: Array[float] = [0.0, 0.18, 0.42]
## Beaten, his plate cools to this over COOL_TICKS.
const COLD: Color = Color(0.62, 0.62, 0.68)
const COOL_TICKS: int = 110
## Which arm strikes per attack (BodyPlan.L / R); the others swap by tick.
const ARMS: Dictionary[StringName, int] = {&"jab": BodyPlan.L, &"cross": BodyPlan.R}

## The cast's own scale (SimConst.PX_PER_M) under this view's (BossView.INK_PX_PER_M): cards and fx.
var _cast: Node2D = Node2D.new()
var _card: TorqueCard = null
var _fx: TorqueFx = TorqueFx.new()
var _dust: TorqueDust = TorqueDust.new()
var _strikes: TorqueStrikeFx = TorqueStrikeFx.new()
var _states: TorqueStateFx = TorqueStateFx.new()
var _rig: CutRig = null
var _tick: int = -1
var _last: Vector2 = Vector2.ZERO
var _hurt_seen: int = 0
var _was: int = -1
var _base_z: int = 0
var _dead: int = -1


func moves() -> TorqueMoves:
	return fight.moves as TorqueMoves


func _ready() -> void:
	SheetsAhead.attach(self, TorqueActs.sheets(WarmArts.arts()))  # n45
	_base_z = z_index
	_cast.scale = Vector2.ONE * (BossView.INK_PX_PER_M / SimConst.PX_PER_M)
	add_child(_cast)
	_dust.z_index = -2
	_cast.add_child(_dust)
	_cast.add_child(_fx)
	_strikes.z_index = 2
	_cast.add_child(_strikes)
	_states.z_index = 3
	_cast.add_child(_states)


func _process(_delta: float) -> void:
	super._process(0.0)  # the base reads no delta (render only)
	if fight == null or moves() == null:
		return
	BossHurt.note(fight, stance)  # n39 r2: his card asks BossHurt with the fight alone
	if arena != null and not ViewMode.shared().is_flat():  # nearer the camera than Rivet: over him
		var walls: ArenaWalls = arena.walls if fight.brain != null else null
		z_index = _base_z + TorqueTellFront.z(fight, arena.rivet.pos, walls)  # n40: tells over
	var sheets: CastCards.Sheets = CastCards.current(TorqueCard.ID)
	sheets = TorqueWardrobe.dressed(sheets) if sheets != null else null
	if sheets != null:
		_pose_card(sheets)
	else:
		_pose_rig()
	if _card != null:
		_card.visible = sheets != null
	if _rig != null:
		_rig.visible = sheets == null
	_fx.shoulders = _card.shoulders() if sheets != null and _card != null else Vector2.INF
	_fx.drawn_pack = sheets != null and sheets.walk.begins_with(TorqueWardrobe.ART_DIR)
	_fx.follow(fight, moves(), sheets != null)
	var ground: Vector2 = fight.body.pos * SimConst.PX_PER_M
	var arms: Vector2 = (
		(_fx.shoulders - ground) * ARMS_K if _fx.shoulders.is_finite() else Vector2.ZERO
	)
	_strikes.follow(fight, arms, _card, _rig)
	_states.follow(fight, moves(), arms / ARMS_K)


## PropOcclusion redraws a wall in front of Rivet, lifting CutRigs on the near side.
## Torque's card lives outside that sort. Lift it only across the same wall.
static func depth(at: Vector2, hero: Vector2, walls: ArenaWalls) -> int:
	if at.y <= hero.y:
		return 0
	if walls != null:
		for b: Rect2 in walls.boxes:
			if hero.y >= b.position.y or at.y < b.position.y:
				continue
			var edge: Rect2 = b.grow(PropOcclusion.BODY_W_M * 0.5)
			if minf(at.x, hero.x) >= edge.position.x and maxf(at.x, hero.x) <= edge.end.x:
				return FRONT_Z + PropOcclusion.FRONT_DZ
	return FRONT_Z


func _pose_card(sheets: CastCards.Sheets) -> void:
	if _card == null:
		_card = TorqueCard.new()
		_card.size_k = moves().tuning.card_k
		_cast.add_child(_card)
	var heat: TorqueHeat = moves().heat
	var glow: float = 1.0 if heat.state != TorqueHeat.State.COOL else heat.level * 0.4
	glow = maxf(glow, phase_glow(fight.phase))
	var own: bool = sheets.walk.begins_with(TorqueWardrobe.ART_DIR)
	_card.modulate = RUST.lerp(HOT_OWN if own else HOT, glow)
	if fight.state == BossFight.State.DEFEATED:  # the fever goes out of the wreck
		_dead = fight.now() if _dead < 0 else _dead
		var gone: float = clampf(float(fight.now() - _dead) / float(COOL_TICKS), 0.0, 1.0)
		_card.modulate = _card.modulate.lerp(COLD, gone)
	_card.size_k = moves().tuning.card_k * (TorqueWardrobe.OWN_K if own else 1.0)
	_card.pose.sheets = sheets
	_card.update_boss(fight, moves())
	if not own and _card.texture != null and _card.texture.resource_path == sheets.walk:
		_card.modulate *= WALK_MATCH  # the walk sheet is bronze, the attack and hit sheets charcoal
	_dust.radius_px = fight.body.radius_m * SimConst.PX_PER_M
	_dust.feed(_card.gait, fight.now())
	_card.sync_tint(fight.now() - fight.body.hurt_tick < 4 and fight.body.alive())


## The fever shows on him phase by phase: cold steel, a warm cast running hot, half amber in
## the fever (and his stacks smoke from the second phase on: TorqueFx).
static func phase_glow(phase: int) -> float:
	return PHASE_GLOW[clampi(phase, 0, PHASE_GLOW.size() - 1)]


## The take probe's row (dev): the gait's move when it is a pose of his own, and its lift.
func take_row() -> Dictionary:
	if _card == null or not _card.visible:
		return {}
	var kind: TorqueGait.Kind = _card.gait.kind
	var own: bool = kind != TorqueGait.Kind.PROWL
	var label: String = TorqueGait.Kind.keys()[kind]
	var row: Dictionary = {"pose": label.to_lower() if own else "", "lift": _card.gait.lift_m}
	row["reel"] = moves().reeling()
	row["warded"] = moves().ward.up
	var ph: TorquePhrase = moves().phrase
	row["breath"] = ph != null and ph.breathing()
	row["hold"] = ph != null and ph.hold > 0
	row["vent"] = moves().heat.state == TorqueHeat.State.VENT
	row["hot"] = moves().heat.hot()
	row["intro"] = moves().squaring_up(fight)
	return row


func _pose_rig() -> void:
	var at: Vector2 = BossView.ink_px(fight.body.pos)
	if _rig == null:
		_rig = CutRig.new()
		add_child(_rig)
		_rig.setup(ThugPlan.build(moves().tuning.size_k), RigVariant.rivet())
		_rig.actor_id = fight.body.id
		_rig.position = at
		_rig.snap_facing(fight.body.facing.angle())
		_last = at
		_hurt_seen = fight.body.hurt_tick
	var steps: int = 0 if _tick < 0 else clampi(fight.now() - _tick, 0, MAX_STEPS)
	_tick = fight.now()
	if steps > 0:
		_rig.vel_in = (at - _last) / (SimClock.TICK_DT * float(steps))
		_last = at
		_rig.position = at
		_rig.face_to = fight.body.facing.angle()
		_rig.aim_at = at + fight.body.facing * 4.0 * BossView.INK_PX_PER_M
		for _k: int in steps:
			_rig.drive(SimClock.TICK_DT)
		TorqueRigPose.pose(_rig, fight)
		RigDetail.sync(_rig)
	_react()


## The rig: a new hurt shoves the frame; each attack plays from its tell; death powers it down.
func _react() -> void:
	var b: Fighter = fight.body
	if b.hurt_tick > _hurt_seen and b.alive():
		_rig.hit(-b.facing, HIT_SHOVE)
	_hurt_seen = b.hurt_tick
	var legacy: bool = fight.brain == null or _rig.tilt_up != Vector2.ZERO
	if legacy and fight.state == BossFight.State.WINDUP and _was != BossFight.State.WINDUP:
		var a: BossAttack = fight.attack
		var dt: float = SimClock.TICK_DT
		var arm: int = ARMS.get(a.id, fight.now() % 2)
		_rig.clips.strike(_rig, a.windup * dt, a.active * dt, a.recovery * dt, arm)
	_was = fight.state
	if fight.state == BossFight.State.DEFEATED and not _rig.clips.down:
		_rig.clips.down = true
		_rig.clips.die(false)


func _draw() -> void:
	pass  # the card or the rig is his body; the base disc stays off
