class_name RoamTakeInput
extends InputSource
## n40 roam (dev): the stick of roam_probe. `pin`: n39's pin take (CarPinInput `out`: the PIT, the
## pin, the crew out, key 1 a second later, then at the nearest officer); `chase`: on foot at wanted
## 2, a sprint south off the door's sidewalk and west for RUN_TICKS with the police after him,
## then he stands. Whenever the fight pocket is open and he is on foot, the gauntlet's test player
## (GauntletBot on a BotProfile: `average` by default) has the stick: it walks in, claws, guards,
## parries and rolls.

const RUN_TICKS: int = 170
const SOUTH_TICKS: int = 50

var take: String = "pin"
var pin: CarPinInput = null
var bot: GauntletBot = null
var stage: RoamStage
var actions: PlayerActions
var last_tick: int = 0
## Ticks the bot had the stick.
var bot_ticks: int = 0


## `souls` false: the bot fights with his own body only (no form unlocked, no deploy), so the take
## shows the claw, the guard and the parry rather than a Hauler stomp that clears the pocket.
func _init(p_stage: RoamStage, p_actions: PlayerActions, profile: StringName, souls: bool) -> void:
	stage = p_stage
	actions = p_actions
	var view: BotViewArena = BotViewArena.new(stage, actions, true)
	var skill: BotProfile = BotProfile.shipped(profile)
	if not souls:
		skill.form_use = 0.0
		var forms: GhostForms = stage.pilot.ghosts.forms
		for form: GhostFormDef in forms.table.forms.values():
			form.unlock = &"roam_probe_never"
		forms.apply_locks([] as Array[StringName])
	bot = GauntletBot.new(view, actions, skill, 1)


func sample(tick: int) -> TickInput:
	last_tick = tick
	var seated: bool = stage.arena.rivet.get_meta(ArenaCarSeat.SEATED, false)
	if stage.pocket.open and stage.arena.rivet.alive() and not seated:
		bot_ticks += 1
		return bot.sample(tick)
	if pin != null:
		return pin.sample(tick)
	if take == "chase" and tick < RUN_TICKS:  # off the door's sidewalk, then west along the road
		var south: bool = tick < SOUTH_TICKS
		var x: int = 0 if south else -TickInput.AXIS_MAX
		return TickInput.new(1 << actions.bit(&"sprint"), x, TickInput.AXIS_MAX if south else 0)
	return TickInput.new()
