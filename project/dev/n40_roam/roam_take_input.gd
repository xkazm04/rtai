class_name RoamTakeInput
extends InputSource
## n40 roam (dev): the stick of roam_probe. `pin`: n39's pin take (CarPinInput `out`: the PIT, the
## pin, the crew out, key 1 a second later, then at the nearest officer); `chase`: on foot at wanted
## 2, a sprint south off the door's sidewalk and west for RUN_TICKS with the police after him,
## then he stands. Whenever the fight pocket is open and he is on foot, the gauntlet's test player
## (GauntletBot on a BotProfile: `average` by default) has the stick: it walks in, claws, guards,
## parries and rolls.

const RUN_TICKS: int = 170
## --roam-parry: the scripted guard raises fresh this many ticks before a blow lands (inside the
## stance book's 8-tick window) and stays down from the wind-up's start (its 18-tick rearm).
const PARRY_AT: int = 3
const PARRY_M: float = 3.0
const SOUTH_TICKS: int = 50

var take: String = "pin"
var pin: CarPinInput = null
var bot: GauntletBot = null
var stage: RoamStage
var actions: PlayerActions
var last_tick: int = 0
## Ticks the bot had the stick.
var bot_ticks: int = 0
## --roam-parry=on: a scripted hand over the bot's that times the guard against every blow it sees
## winding up within PARRY_M (the take shows a parry a person reading the raised arm would make).
var parry: bool = false
## Ticks the scripted hand saw a blow winding up / held the guard for one (probe).
var parry_seen: int = 0
var parry_raised: int = 0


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
		return _parry(bot.sample(tick)) if parry else bot.sample(tick)
	if pin != null:
		return pin.sample(tick)
	if take == "chase" and tick < RUN_TICKS:  # off the door's sidewalk, then west along the road
		var south: bool = tick < SOUTH_TICKS
		var x: int = 0 if south else -TickInput.AXIS_MAX
		return TickInput.new(1 << actions.bit(&"sprint"), x, TickInput.AXIS_MAX if south else 0)
	return TickInput.new()


## The bot's input with the guard timed against the nearest blow winding up at Rivet: down through
## the wind-up, up (fresh, facing the blow) its last PARRY_AT ticks.
func _parry(t: TickInput) -> TickInput:
	var r: Fighter = stage.arena.rivet
	var foe: Fighter = null
	for h: Fighter in stage.pocket.members():
		if h.alive() and h.swing_left > 0 and h.pos.distance_to(r.pos) <= PARRY_M:
			foe = h if foe == null or h.swing_left < foe.swing_left else foe
	if foe == null:
		return t
	parry_seen += 1
	var guard: int = 1 << actions.bit(&"guard")
	var hands: int = guard | (1 << actions.bit(&"melee")) | (1 << actions.bit(&"fire"))
	var low: int = (1 << actions.aim_shift) - 1
	var buttons: int = t.buttons & low & ~hands
	if foe.swing_left <= PARRY_AT:
		buttons |= guard
		parry_raised += 1
	buttons |= PlayerCommand.pack_aim(foe.pos - r.pos, actions)
	return TickInput.new(buttons, t.move_x, t.move_y)
