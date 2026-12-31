class_name ArenaRobotRigs
extends Node2D
## Lane ghost-powers: the arena's robot (CombatArena's BOSS brain: the robot thug that the Kerf
## and Ohm beats spawn) drawn on the robot thug's own rig (ThugPlan: gunmetal parts, one round
## optic, no red, no vermilion) in place of a cop rig, so the ghosts' machine multipliers land on a
## machine on screen. Render only: reads the arena every frame, owns one CutRig per robot and poses
## it on CharacterRigs' own tick count; a hit shoves it, its death is the power-down
## (DeathPipe.kill_robot). Dev A/B: `--no-robot-rig` keeps the old cop rig (ArenaRigs reads it).
## n35 deaths: the death is keyed on the killing blow's damage type; a type death is drawn by
## `deaths` (RobotDeaths) in place of the card, from the card as it was last drawn alive.

const DOWN_FLAGS: int = RigFeed.Flag.DEAD | RigFeed.Flag.DOWN
## A hit's shove on the heavy frame (CutRig.hit strength; a cop's flinch is about 60).
const HIT_SHOVE: float = 40.0
## Pose steps caught up in one frame at most (a hitch never fast-forwards a long clip).
const MAX_STEPS: int = 4

var arena: CombatArena = null
var rigs: CharacterRigs = null
var pipe: DeathPipe = null
## The view's blood: each robot's id is told to it (its death leaks oil, not red).
var blood: CombatBlood = null
## ArenaRigs' consumed (signature kill) and decayed bodies, shared by reference.
var consumed: Dictionary[int, bool] = {}
var gone: Dictionary[int, bool] = {}
## n35 deaths: the type deaths (their victims' cards and rigs stay hidden).
var deaths: RobotDeaths = RobotDeaths.new()
## n45 dead-linger: who keeps the bodies in the picture (null: the switch is off).
var linger: CorpseLinger = null
var _by_id: Dictionary[int, CutRig] = {}
var _squad_looks: ArenaSquadLooks = ArenaSquadLooks.new()
var _feed: RigFeed = RigFeed.new(1)
var _last: Dictionary[int, Vector2] = {}
var _hurt_seen: Dictionary[int, int] = {}
var _dead: Dictionary[int, Fighter] = {}
var _ticks: int = -1
var _answer: RobotHitAnswer
var _spares: RobotRigSpares = RobotRigSpares.new()  # d40: each kind's rig built before it arrives


## True for the fighters this view draws (ArenaRigs leaves them out of the cop feed).
static func takes(h: Fighter) -> bool:
	return (
		(h.kind == Fighter.Kind.BOSS or (h.machine and h.archetype != &""))
		and not h.brain_owned
		and not OS.get_cmdline_user_args().has("--no-robot-rig")
	)


## The robot rig for fighter `id` (null when it has none yet).
func rig_for(id: int) -> CutRig:
	return _by_id.get(id, null)


func _process(_delta: float) -> void:
	if arena == null or rigs == null:
		return
	var steps: int = 0 if _ticks < 0 else mini(rigs.ticks_stepped - _ticks, MAX_STEPS)
	_ticks = rigs.ticks_stepped
	_bind_deaths()
	_spares.step(self, arena)
	if _answer == null and RobotHitAnswer.enabled():
		_answer = RobotHitAnswer.new()
		_answer.bind(self)
		add_child(_answer)
	deaths.sweep(gone)
	for h: Fighter in arena.hostiles:
		if not takes(h):
			continue
		_pose_fighter(h, steps)
	# A street clear can retire fighters before their visual clock runs out.
	for id: int in _dead.keys():
		var h: Fighter = _dead[id]
		if arena.hostiles.has(h):
			continue
		if _lingers(id):
			_pose_fighter(h, steps)
		elif deaths.clock != null:
			_retire(id)
		else:  # The comparison keeps the last pose of an untyped card after a street clear.
			@warning_ignore("return_value_discarded")
			_dead.erase(id)


func _lingers(id: int) -> bool:
	return deaths.clock != null and deaths.clock.decay.bodies.has(id)


func _retire(id: int) -> void:
	_by_id[id].queue_free()  # its sibling card follows the rig's tree_exiting signal
	deaths.forget(id)
	for d: Dictionary in [_dead, _by_id, _last, _hurt_seen]:
		@warning_ignore("return_value_discarded")
		d.erase(id)


func _pose_fighter(h: Fighter, steps: int) -> void:
	var rig: CutRig = _rig(h)
	if _answer != null and MeleeShutdown.primed(h, arena.tick):
		_answer.overload(h, rig)
	_die(h, rig)  # before the cards redraw: a type death copies the card as last drawn alive
	rig.visible = not consumed.has(h.id) and not gone.has(h.id) and not deaths.taken.has(h.id)
	if not h.alive() and deaths.clock != null and not _lingers(h.id):
		rig.visible = false
	rig.visible = FoeShieldCardView.show_rig(self, h, rig, rig.visible)
	rig.visible = FoeTurretCardView.show_rig(self, h, rig, rig.visible)
	rig.visible = FoeWarCardView.show_rig(self, h, rig, rig.visible)
	rig.visible = FoeGunnerCardView.show_rig(self, h, rig, rig.visible)
	rig.visible = FoeThugCardView.show_rig(self, h, rig, rig.visible)
	rig.visible = NewFoeCard.show_rig(self, h, rig, rig.visible)  # n39 foes
	_row(h)
	RigInput.apply(rig, _feed, 0)
	if rig.t_alive == 0.0:
		StreetPerformance.start_flat_robot(rig, h, arena)
	_react(h, rig)
	for _k: int in steps:
		rig.drive(SimClock.TICK_DT)
	RigDetail.sync(rig)
	if not h.alive() and deaths.clock != null and deaths.clock.decay.bodies.fade_k(h.id) > 0.0:
		var card: Sprite2D = RobotDeaths.card_of(rig)
		if card != null:
			deaths.clock.apply(card, h.id, card.scale)  # its view placed it afresh above
		elif rig.visible:
			deaths.clock.apply(rig, h.id, Vector2.ONE * CutRig.SC * rig.plan.size_k)


func _rig(h: Fighter) -> CutRig:
	if not _by_id.has(h.id):
		var rig: CutRig = _spares.take(self, h.archetype)
		rig = RobotRigSpares.build(self, h.archetype) if rig == null else rig
		rig.actor_id = h.id
		rig.position = h.pos * SimConst.PX_PER_M
		rig.snap_facing(h.facing.angle())
		_by_id[h.id] = rig
		if blood != null:
			blood.victims.robot_ids[h.id] = true
	return _by_id[h.id]


## Feed row 0: the robot's place, velocity and facing; the thug winds up a claw and the gunner aims.
func _row(h: Fighter) -> void:
	var at: Vector2 = h.pos * SimConst.PX_PER_M
	var vel: Vector2 = (at - _last.get(h.id, at)) * float(SimClock.TICK_RATE)
	_last[h.id] = at
	_feed.count = 0
	@warning_ignore("return_value_discarded")
	_feed.put(0, h.id, BodyPlan.Kind.COP, at, vel)
	_feed.face[0] = h.facing.angle()
	_feed.aim[0] = at + h.facing * 4.0 * SimConst.PX_PER_M
	_feed.flags[0] = DOWN_FLAGS if not h.alive() else 0
	if h.machine and h.alive() and h.weapon != &"":
		_feed.flags[0] = RigFeed.Flag.GUN_OUT | RigFeed.Flag.AIMING
	_squad_looks.swing(h, _feed, 0)


## A new hurt tick shoves the living frame away from Rivet.
func _react(h: Fighter, rig: CutRig) -> void:
	var away: Vector2 = (h.pos - arena.rivet.pos).normalized()
	if h.hurt_tick > _hurt_seen.get(h.id, h.hurt_tick) and h.alive():
		rig.hit(away, HIT_SHOVE)
		rig.clips.flash()
	_hurt_seen[h.id] = h.hurt_tick


## The first dead frame plays the death: the power-down on the rig, and the type death (n35)
## unless a signature kill consumed the body.
func _die(h: Fighter, rig: CutRig) -> void:
	if h.alive():
		var revived: bool = _dead.erase(h.id)
		if revived and deaths.clock != null:
			deaths.forget(h.id)
			rig.modulate = Color.WHITE
			rig.scale = Vector2.ONE * CutRig.SC * rig.plan.size_k
			var card: Sprite2D = RobotDeaths.card_of(rig, false)
			if card != null:
				card.modulate = Color.WHITE
		return
	if _dead.has(h.id) or pipe == null:
		return
	_dead[h.id] = h
	if deaths.clock != null and deaths.weapon_of(h.id) == &"":
		# A view opened mid-fight can first see a fighter already dead.
		deaths.clock.book(h.id, h.hurt_tick if h.hurt_tick >= 0 else arena.tick)
		deaths.clock.step(arena.tick)
	var away: Vector2 = (h.pos - arena.rivet.pos).normalized()
	var kind: StringName = pipe.kill_robot(rig, away, deaths.type_of(h.id))
	Log.info(
		"robot_deaths",
		"%s %s by %s at tick %d" % [kind, h.archetype, deaths.weapon_of(h.id), arena.tick]
	)
	if not consumed.has(h.id):
		@warning_ignore("return_value_discarded")
		deaths.play(h, rig, kind, away)


func _bind_deaths() -> void:
	if deaths.get_parent() == null:
		add_child(deaths)
		linger = CorpseLinger.attach(self)
	deaths.bind(arena)
