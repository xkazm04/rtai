extends ArenaGame
## Run this scene without --boss. The regular boss station is empty until this entry installs Latch.


## A pursuit probe. Sprint out of the pit, then give the opponent time to close.
class Runner:
	extends InputSource

	var sprint: int

	func _init(actions: PlayerActions) -> void:
		sprint = 1 << actions.bit(&"sprint")

	func sample(tick: int) -> TickInput:
		if tick <= 240:
			return TickInput.new(sprint, 0, TickInput.AXIS_MAX)
		return TickInput.new(0, 0, 0)


func _ready() -> void:
	if not LaunchArgs.on(BossBrain.FLAG) or ArenaArgs.parse().has("--boss"):
		Log.error("spar", "Use spar with --boss-brain=on and omit --boss.")
		get_tree().quit(2)
		return
	super._ready()
	hud.hide()


func _dev_fight(args: ArenaArgs, on_city: bool) -> void:
	super._dev_fight(args, on_city)
	var spar: SparHook = SparHook.install(session, int(args.number("--phase", 1.0)) - 1)
	if spar == null:
		Log.error("spar", "Cannot start Latch in this session.")
		get_tree().quit(2)
		return
	if args.text("--bot") in ["sparpress", "sparroll"]:
		var roll: bool = args.text("--bot") == "sparroll"
		session.world.loop().set_input(SparPressure.new(session, spar, roll))
	elif args.text("--bot") == "sparrun":
		session.world.loop().set_input(Runner.new(session.actions))
