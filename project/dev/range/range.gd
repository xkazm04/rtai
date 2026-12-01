extends Node
## n36 shooting range (dev only): every enemy kind as a standing target dummy (RangeDummies) in
## the survival yard without its cover (RangeYard), Rivet free to walk with every shipped weapon on
## his wheel (scroll / Tab cycles them), a readout per dummy (RangeLabels) and of the last hit
## (RangeHud). B turns the aimed dummy around (front <-> rear), N turns them all; Esc goes back to
## the test menu when it opened the range. `--demo` drives Rivet by script (RangeDemo, the take);
## headless it steps the demo once through and quits (0 when every leg landed a hit).

const KNOWN_FLAGS: PackedStringArray = ["--seed", "--controls", "--pick-view", "--ppm", "--demo"]
const KEYS: String = "res://dev/range/range_keys.json"
const StreetEntry = preload("res://dev/gauntlet/gauntlet.gd")

@export var camera_ppm: float = 32.0

var run: GauntletRun = GauntletRun.new()
var session: RangeYard
var dummies: RangeDummies = RangeDummies.new()
var demo: RangeDemo
var view: CollectCallView
var hud: RangeHud


func _ready() -> void:
	TranslationServer.add_translation(RangeHud.ENGLISH)
	var args: ArenaArgs = TestModeLaunch.attach(self)
	var problem: String = StreetEntry.invalid_flag(args, KNOWN_FLAGS)
	if not problem.is_empty():
		Log.error("range", "invalid argument %s" % problem)
		get_tree().quit(2)
		return
	run.seed = args.text("--seed", "1").to_int()
	run.controls = StringName(args.text("--controls", "wheel"))
	camera_ppm = args.number("--ppm", camera_ppm)
	session = RangeYard.open_range(Events, Data, run)
	if session == null:
		get_tree().quit(1)
		return
	PlayerSettings.shared().apply()  # the rebinds the menu's settings card saved
	session.stage.hooks.append(dummies)
	dummies.setup(session.stage, session.world.context())
	@warning_ignore("return_value_discarded")
	arm(session)
	if args.has("--demo"):
		demo = RangeDemo.new(session, dummies)
		session.world.loop().set_input(demo)
	if DisplayServer.get_name() == "headless":
		_simulate()
	else:
		_open_view(args)


## Every shipped gun and blade on the wheel; the pistol in the claw.
static func arm(yard: GauntletSession) -> int:
	var ids: Array[StringName] = WeaponTable.shipped().playable()
	ids.append_array(MeleeTable.weapon_ids())
	var granted: int = 0
	for id: StringName in ids:
		granted += int(yard.bonuses.apply({"kind": "weapon", "ref": id}))
	var carry: RivetCarry = yard.pilot.carry
	if carry != null and carry.slot_of(&"pistol") >= 0:
		carry.select(carry.slot_of(&"pistol"), yard.stage.arena, &"pistol")
	return granted


func _simulate() -> void:
	var ticks: int = RangeDemo.length() if demo != null else 600
	for i: int in ticks:
		session.step()
	var struck: int = 0
	for post: RangePost in dummies.posts:
		struck += int(post.last_damage != RangePost.NONE)
		var read: String = " / ".join(RangeRead.lines(post))
		Log.info("range", "%s hp %.2f: %s" % [post.kind, post.fighter.hp, read])
	Log.info(
		"range", "headless: %d ticks, %d of %d posts struck" % [ticks, struck, dummies.posts.size()]
	)
	get_tree().quit(0 if demo == null or struck >= 6 else 1)


func _open_view(args: ArenaArgs) -> void:
	if args.has("--pick-view"):
		ViewMode.select("tilt70")
		get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	@warning_ignore("return_value_discarded")
	ArenaKeys.install(KEYS)
	add_child(session.world)
	FightFrames.attach(self, args, session.world)  # PF-03: --frames, --spans, --perf-hud
	session.world.set_process(false)
	view = CollectCallView.new()
	view.stage_view.free()
	view.stage_view = _floor()
	view.px_per_m = camera_ppm
	view.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(view)
	@warning_ignore("return_value_discarded")
	StageAudio.attach(self, session.stage, null, Events, run.seed)
	view.hud_view.hide()
	if session.kills_hook != null:
		session.kills_hook.attach_view(view)
	var cast: ArenaRigs = ArenaRigs.new()
	add_child(cast)
	@warning_ignore("return_value_discarded")
	cast.attach(session.stage, view, session.world.context())
	@warning_ignore("return_value_discarded")
	CombatOverlays.attach(view, session.stage, cast)  # n36 hudfx: bars, numbers, hit tone
	hud = RangeHud.new()
	hud.session = session
	hud.dummies = dummies
	hud.labels.floor_view = view.stage_view
	add_child(hud)
	session.live.viewport = get_viewport()
	session.live.origin_px = func() -> Vector2: return get_viewport().get_visible_rect().size * 0.5
	session.live.px_per_m = func() -> float: return view.px_per_m


func _floor() -> ArenaFloorView:
	var floor_view: ArenaFloorView = ArenaFloorView.new()
	floor_view.floor_texture = preload("res://features/city/art/d5/ground/dock_yard.png")
	floor_view.floor_repeat_m = session.interior.size.x * 0.5
	floor_view.jointed_walls = true
	return floor_view


func _physics_process(_delta: float) -> void:
	if session != null and view != null:
		session.world.loop().frame(SimClock.TICK_DT)


func _input(event: InputEvent) -> void:
	if session == null or view == null:
		return
	if InputMap.has_action(&"range_turn") and event.is_action_pressed(&"range_turn"):
		@warning_ignore("return_value_discarded")
		dummies.toggle_aimed()
	elif InputMap.has_action(&"range_turn_all") and event.is_action_pressed(&"range_turn_all"):
		dummies.toggle_all()
	else:
		session.live.note_event(event)


func _exit_tree() -> void:
	if session != null:
		session.close()
		session = null
