class_name SoulPress
extends RefCounted
## n45 souls-feel: a soul key pressed a moment too early is kept and answered, not lost. While
## another soul stands on the street the press waits for him, and he goes as soon as his strike is
## done (he used to linger up to a second, and every press in that time was refused); a soul whose
## clock runs out within SOON_TICKS comes the moment it does. One press is kept, the last one. It
## takes the aim of the tick it goes on, so the player can still point.

## A clock with no more than this left (0.3 s) is worth waiting for.
const SOON_TICKS: int = 18
## The soul on the street has these ticks after his strike to be seen, then fades over LEAVE_TICKS.
const SEEN_TICKS: int = 8
const LEAVE_TICKS: int = 9
## Kerf waits this long for a foe where the player points who stands no more than NEAR_M beyond his
## reach, or behind a wall: he cuts him as he steps in or out. His reach stays what it is.
const STEP_IN_TICKS: int = 45
const NEAR_M: float = 1.5

var enabled: bool = SoulsFeel.on()
## The soul that comes next (&"" = no press is kept).
var form: StringName = &""
## True while the soul on the street makes room: he fades over LEAVE_TICKS.
var leaving: bool = false
## The ticks a kept Kerf still waits for his foe.
var step_in: int = 0
var _stepped_in: bool = false


## A refused press. True when it is kept: it is no refusal then.
func keep(ghost: GhostDeploy, id: StringName) -> bool:
	if not enabled or not _worth(ghost, id, ghost.last_refusal):
		return false
	form = id
	ghost.last_refusal = &""
	return true


## Each tick without a new press: the kept one goes on the first tick it may.
func go(ghost: GhostDeploy, c: PlayerCommand, forms: GhostForms) -> void:
	if form == &"":
		return
	var stage := ghost.dump.stage_now
	var why: StringName = refusal(ghost, forms, form)
	if stage.arena.rivet.alive() and (_worth(ghost, form, why) or _awaits(ghost, c, why)):
		return
	var id: StringName = form
	var once: bool = _stepped_in
	drop()
	_stepped_in = once  # he waits for a foe once a press
	if not stage.arena.rivet.alive():
		return
	ghost.last_refusal = why
	if why == &"":
		ghost.dump.press(ghost, stage, c, id, forms)
	else:
		ghost.refuse(id)
	_stepped_in = form != &""


## Why a press of soul `id` brings nobody now (&"" = he comes).
static func refusal(ghost: GhostDeploy, forms: GhostForms, id: StringName) -> StringName:
	if forms.table.form(id) == null or not forms.locks.allows(forms.table, id):
		return GhostLocks.LOCKED
	var row: GhostAttacks.DeployRow = ghost.strike.attacks.deploy.get(id)
	if row == null or not row.enabled:
		return &"disabled"
	if ghost.cooldowns.has(id):
		return &"cooldown"
	if (
		ghost.phase == GhostDeploy.Phase.ACTIVE
		or not forms.settled()
		or forms.current() != GhostForms.BASE
	):
		return &"busy"
	return &""


func _worth(ghost: GhostDeploy, id: StringName, why: StringName) -> bool:
	if why == &"cooldown":
		return ghost.cooldowns[id] <= SOON_TICKS
	return why == &"busy" and ghost.phase == GhostDeploy.Phase.ACTIVE


## Kerf's press found nobody inside his reach (TonnageDump.press). True when it is kept.
func keep_kerf(ghost: GhostDeploy, c: PlayerCommand) -> bool:
	if not enabled or _stepped_in or not beyond(ghost, c):
		return false
	form = KerfStage.GHOST
	_stepped_in = true
	step_in = STEP_IN_TICKS
	return true


func _awaits(ghost: GhostDeploy, c: PlayerCommand, why: StringName) -> bool:
	var stage := ghost.dump.stage_now
	if form != KerfStage.GHOST or why != &"" or step_in <= 0:
		return false
	step_in -= 1
	if step_in == 0:
		return false
	ghost.aim(stage, c, form)
	var foe: Fighter = GhostDeploySpot.kerf_target(
		stage, ghost.spot, ghost.facing, ghost.strike.attacks
	)
	ghost.clear()
	return foe == null


## A foe where the player points, in the cone Kerf looks in, whom he cannot take yet: a step past
## his reach or behind a wall. Asked only when Kerf's own look found nobody.
static func beyond(ghost: GhostDeploy, c: PlayerCommand) -> bool:
	var stage := ghost.dump.stage_now
	var attacks: GhostAttacks = ghost.strike.attacks
	var reach: float = attacks.deploy[KerfStage.GHOST].range_m
	var cone: float = deg_to_rad(attacks.num(KerfStage.GHOST, &"cone_deg"))
	var rivet: Fighter = stage.arena.rivet
	var aim: Vector2 = c.aim if c.aim != Vector2.ZERO else rivet.facing
	for foe: Fighter in stage.arena.hostiles:
		var to: Vector2 = foe.pos - rivet.pos
		if foe.alive() and to.length() <= reach + NEAR_M and absf(aim.angle_to(to)) <= cone:
			return true
	return false


## Each tick with a press kept: the soul on the street makes room once his strike has been seen.
func hurry(ghost: GhostDeploy, tick: int) -> void:
	if form == &"" or leaving or ghost.phase != GhostDeploy.Phase.ACTIVE:
		return
	var dump: TonnageDump = ghost.dump
	if dump.kerf.chain.pending() or dump.strike_age(ghost, tick) < SEEN_TICKS:
		return
	leaving = true
	ghost.ticks_left = mini(ghost.ticks_left, LEAVE_TICKS)


## How long the soul on the street takes to fade at the end of his `life` ticks. View only.
func fade_ticks(life: int) -> int:
	return LEAVE_TICKS if leaving else maxi(2, ceili(life / 3.0))


func drop() -> void:
	form = &""
	step_in = 0
	_stepped_in = false
	leaving = false


## A number key of a soul that is not Rivet's yet used to do nothing at all. View only.
func say_locked(ghost: GhostDeploy, c: PlayerCommand, forms: GhostForms) -> void:
	if not enabled:
		return
	var stage := ghost.dump.stage_now
	var actions: PlayerActions = stage.pilot.actions
	if c.was_pressed(actions, &"car") and GhostNumberKeys.car_may_enter(stage.vehicles):
		return  # the same key opens the car beside him
	for id: StringName in forms.table.deploy_slots:
		if c.was_pressed(actions, GhostNumberKeys.action(forms.table, id)):
			ghost.last_refusal = GhostLocks.LOCKED
			ghost.refuse(id)
			return


func write_state(out: StreamPeerBuffer) -> void:
	if form == &"":
		return
	out.put_utf8_string("soul_press")
	out.put_utf8_string(form)
	out.put_8(int(leaving))
	out.put_32(step_in)
