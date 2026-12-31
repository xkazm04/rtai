class_name SurvivalLook
extends Node
## n45 survival-look on the entry (--survival-look-n45): the camera that stops at the yard's edge,
## the mouse that aims from where Rivet then stands, and an end one can read: his fall plays, a
## card says what brought him down, and one key plays again. A run started straight from the play
## page has all of it, and Esc, as one from the test menu does.

## A bot has no hand for the card: its run closes this long after the card is up.
const BOT_READS_S: float = 3.0

var session: SurvivalYard
var view: CollectCallView
var mode: Node
var bot: bool = false
var _camera: SurvivalCamera
var _shown: bool = false


## null with the switch off.
static func attach(
	p_mode: Node, p_session: SurvivalYard, p_view: CollectCallView, p_bot: bool
) -> SurvivalLook:
	var camera: SurvivalCamera = SurvivalCamera.shipped()
	if camera == null:
		return null
	var out: SurvivalLook = SurvivalLook.new()
	out._camera = camera
	out.mode = p_mode
	out.session = p_session
	out.view = p_view
	out.bot = p_bot
	out.process_priority = -1  # before the view places its camera
	p_mode.add_child(out)
	if not p_bot and not TestModeLaunch.handed(p_mode.scene_file_path):
		p_mode.add_child.call_deferred(TestModePause.make(p_mode))
	return out


func _process(_delta: float) -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	view.focus = _camera.centre(_rivet(), session.interior, size, view.px_per_m, _k())


## Rivet on the screen (px): LiveInput's aim origin.
func origin_px() -> Vector2:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var eye: Vector2 = view.focus if view.focus.is_finite() else _rivet()
	return SurvivalCamera.on_screen(_rivet(), eye, size, view.px_per_m, _k())


## Each tick once the run is over: the world goes on while he falls, then the card.
func end_step() -> void:
	if _shown:
		return
	var beat: DeathBeat = session.stage.death_beat
	var falling: bool = not session.stage.arena.rivet.alive()
	if falling and beat.dead_ticks < beat.beat_ticks - 1:
		session.world.loop().frame(SimClock.TICK_DT)
		return
	_shown = true
	_open_card()
	if bot:
		@warning_ignore("return_value_discarded")
		get_tree().create_timer(BOT_READS_S).timeout.connect(get_tree().quit)


func _open_card() -> void:
	var run: GauntletRun = mode.get(&"run")
	var stack: MenuStack = MenuStack.new()
	mode.add_child(stack)
	get_tree().paused = true
	var page: SurvivalEndPage = SurvivalEndPage.new(run.to_result())
	@warning_ignore_start("return_value_discarded")
	page.again_pressed.connect(_again.bind(run.seed + 1))
	page.same_pressed.connect(_again.bind(run.seed))
	page.back_pressed.connect(TestModeLaunch.back_to_menu.bind(get_tree()))
	@warning_ignore_restore("return_value_discarded")
	stack.push(page)


## The yard once more, as it was opened (its view, its controls), with `seed_value`.
func _again(seed_value: int) -> void:
	TestModeLaunch.flags = with_seed(TestModeLaunch.flags, seed_value)
	TestModeLaunch.scene = mode.scene_file_path
	TestModeLaunch.restart(mode)


static func with_seed(flags: PackedStringArray, seed_value: int) -> PackedStringArray:
	var out: PackedStringArray = []
	for flag: String in flags:
		if not flag.begins_with("--seed="):
			@warning_ignore("return_value_discarded")
			out.append(flag)
	@warning_ignore("return_value_discarded")
	out.append("--seed=%d" % seed_value)
	return out


func _rivet() -> Vector2:
	return session.stage.arena.rivet.pos


func _k() -> float:
	return ViewMode.shared().ground_k()
