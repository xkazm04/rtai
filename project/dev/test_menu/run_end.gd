class_name RunEnd
extends RefCounted
## n45: how a run that a person sees ends, in the yard and on the street: the world goes on while
## Rivet falls, then a card says what happened and one key plays again.
## Opened straight from the play page a run has Esc too, as one from the test menu does.

## A bot has no hand for the card: its run closes this long after the card is up.
const BOT_READS_S: float = 3.0
const STREET_FLAG: String = "--gauntlet-end-n45"

var mode: Node
var session: GauntletSession
var bot: bool = false
## The street's card also names the scrap the run earned.
var names_scrap: bool = false
## The ticks of the first wave and of the end (-1 = not yet).
var _from: int = -1
var _to: int = -1
var _shown: bool = false


## `p_mode` is an entry with a `run`.
static func attach(p_mode: Node, p_session: GauntletSession, p_bot: bool) -> RunEnd:
	var out: RunEnd = RunEnd.new()
	out.mode = p_mode
	out.session = p_session
	out.bot = p_bot
	@warning_ignore("return_value_discarded")
	p_session.world.context().events.wave_started.connect(out._begin, CONNECT_ONE_SHOT)
	if not p_bot and not TestModeLaunch.handed(p_mode.scene_file_path):
		p_mode.add_child.call_deferred(TestModePause.make(p_mode))
	return out


## The gauntlet's: null with the switch off, for a bot, and in a dev entry built on the gauntlet
## (it has its own end). The ink waits longer than in the yard: he is seen lying.
static func on_street(p_mode: Node, p_session: GauntletSession, person: bool) -> RunEnd:
	var own: bool = p_mode.scene_file_path == TestModeLaunch.WAVES
	if not person or not own or not LaunchArgs.on(STREET_FLAG):
		return null
	p_session.stage.death_beat.fade_in_s = ToldDown.FADE_IN_S
	var hud: GauntletHud = p_mode.get(&"hud")
	hud.rests = true
	var out: RunEnd = attach(p_mode, p_session, false)
	out.names_scrap = true
	return out


func _begin(_encounter: StringName, _wave: int) -> void:
	_from = session.stage.tick


## Each tick once the run is over.
func step() -> void:
	if _shown:
		return
	if _to < 0:
		_to = session.stage.tick
	var beat: DeathBeat = session.stage.death_beat
	var falling: bool = not session.stage.arena.rivet.alive()
	if falling and beat.dead_ticks < beat.beat_ticks - 1:
		session.world.loop().frame(SimClock.TICK_DT)
		return
	_shown = true
	_open_card()
	if bot:
		@warning_ignore("return_value_discarded")
		mode.get_tree().create_timer(BOT_READS_S).timeout.connect(mode.get_tree().quit)


## The run's result with what only the card says: how long he stood, from the first wave on, and
## the scrap.
func told(run: GauntletRun) -> Dictionary:
	var result: Dictionary = run.to_result()
	if _from >= 0:
		result["stood_s"] = (_to - _from) * SimClock.TICK_DT
	if names_scrap and run.purse != null:
		result["scrap"] = run.purse.earned
	return result


func _open_card() -> void:
	var run: GauntletRun = mode.get(&"run")
	var stack: MenuStack = MenuStack.new()
	mode.add_child(stack)
	mode.get_tree().paused = true
	var page: RunEndPage = RunEndPage.new(told(run))
	@warning_ignore_start("return_value_discarded")
	page.again_pressed.connect(TestModeLaunch.again.bind(mode, run.seed + 1))
	page.same_pressed.connect(TestModeLaunch.again.bind(mode, run.seed))
	page.back_pressed.connect(TestModeLaunch.back_to_menu.bind(mode.get_tree()))
	@warning_ignore_restore("return_value_discarded")
	stack.push(page)
