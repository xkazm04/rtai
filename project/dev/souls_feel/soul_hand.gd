class_name SoulHand
extends GauntletTestPlayer
## n45 souls-feel: the shipped gauntlet bot, but the four soul keys are pressed by a hand that acts
## like a person's: it points at one foe, now and then presses two souls close together, and now and
## then presses one that is not back yet. It has its own dice, so the bot's play is not changed.

const REST: Vector2i = Vector2i(50, 150)
const SECOND: Vector2i = Vector2i(12, 50)
const SECOND_CHANCE: float = 0.35
const BLIND_CHANCE: float = 0.25
## A foe who has just come near is not answered on the tick.
const LOOK: Vector2i = Vector2i(15, 60)
const SLIP_M: float = 0.5
const DOWN_TICKS: int = 5
const POINT_TICKS: int = 40
const OWN_KEYS: Array[StringName] = [
	&"ghost_deploy",
	&"power_gearbox",
	&"ghost_deploy_1",
	&"ghost_deploy_2",
	&"ghost_deploy_3",
	&"ghost_deploy_4",
]

## The first form of this hand: it pressed the moment a foe came near.
var hasty: bool = false
## He points at nobody farther away than this.
var reach_m: float = 10.0
var target: Fighter = null
## The key pressed on this very tick (&"" = none).
var pressed: StringName = &""
var _dice: RandomNumberGenerator
var _next: int = 90
var _key: StringName = &""
var _until: int = -1
var _slip: Vector2 = Vector2.ZERO
var _second: bool = false


func bind(run: GauntletRun, session: ArenaSession) -> void:
	super.bind(run, session)
	_dice = RngRegistry.new(_bot_seed).stream(&"soul_hand")


func sample(tick: int) -> TickInput:
	var word: TickInput = super.sample(tick)
	var acts: PlayerActions = _stage.pilot.actions
	var buttons: int = word.buttons
	for id: StringName in OWN_KEYS:
		buttons &= ~(1 << acts.bit(id))
	pressed = &""
	if tick >= _next and tick > _until + 2 and _stage.arena.rivet.alive():
		_choose(tick)
	if target != null and (tick <= _until or not hasty and _waiting(tick)):
		var forms: GhostForms = _stage.pilot.ghosts.forms
		buttons &= (1 << acts.aim_shift) - 1
		var to: Vector2 = target.pos + _slip - _stage.arena.rivet.pos
		buttons |= PlayerCommand.pack_aim(to.normalized(), acts, to.length())
		if tick > _until:
			return TickInput.new(buttons, word.move_x, word.move_y)
		buttons |= 1 << acts.bit(GhostNumberKeys.action(forms.table, _key))
		if _key == DentStage.GHOST:
			buttons |= 1 << acts.bit(&"car")  # the key 1 is both: Dent, and into a car
	return TickInput.new(buttons, word.move_x, word.move_y)


## He keeps pointing until the soul has come, for as long as a person would wait for one.
func _waiting(tick: int) -> bool:
	var ghost: GhostDeploy = _stage.pilot.ghosts.deploy
	return tick <= _until + POINT_TICKS and target.alive() and ghost.form != _key


func _choose(tick: int) -> void:
	target = _nearest()
	if target == null:
		_next = tick + (10 if hasty else _dice.randi_range(LOOK.x, LOOK.y))
		_second = false
		return
	_key = _soul()
	if _key == &"":
		_next = tick + 10
		return
	pressed = _key
	_until = tick + DOWN_TICKS
	_slip = Vector2.from_angle(_dice.randf() * TAU) * _dice.randf() * SLIP_M
	_second = not _second and _dice.randf() < SECOND_CHANCE
	var wait: Vector2i = SECOND if _second else REST
	_next = tick + _dice.randi_range(wait.x, wait.y)


## A soul that is back; now and then any of the four, whatever its clock says.
func _soul() -> StringName:
	var ghosts: GhostPilot = _stage.pilot.ghosts
	var all: Array[StringName] = ghosts.forms.table.deploy_slots
	if _dice.randf() < BLIND_CHANCE:
		return all[_dice.randi_range(0, all.size() - 1)]
	var back: Array[StringName] = []
	for id: StringName in all:
		if (
			not ghosts.deploy.cooldowns.has(id)
			and ghosts.forms.locks.allows(ghosts.forms.table, id)
		):
			back.append(id)
	return back[_dice.randi_range(0, back.size() - 1)] if not back.is_empty() else &""


func _nearest() -> Fighter:
	var from: Vector2 = _stage.arena.rivet.pos
	var best: Fighter = null
	for foe: Fighter in _stage.arena.hostiles:
		if not foe.alive() or not foe.exposed or foe.pos.distance_to(from) > reach_m:
			continue
		if best == null or foe.pos.distance_to(from) < best.pos.distance_to(from):
			best = foe
	return best
