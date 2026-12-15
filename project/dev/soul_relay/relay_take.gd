extends Node
## A controlled mark on the street. Only initial positions are staged. All further
## movement, deploys, hits and clocks are driven by player commands and the sim.

const KNOWN_FLAGS: PackedStringArray = ["--seed", "--case"]
const CORNER: Vector2 = Vector2(16, -1.65)
const CAST: int = 187
const FINISH: int = 288

var session: GauntletSession
var hand: Hand = Hand.new()
var street: GauntletView


class Hand:
	extends InputSource
	var actions: PlayerActions
	var arena: CombatArena
	var offset: float = 0.0
	var short: bool = false

	func sample(tick: int) -> TickInput:
		var r: Vector2 = arena.rivet.pos
		var aim: Vector2 = Vector2.UP if tick < 52 else (CORNER - r).rotated(offset)
		var reach: float = 4.8 if tick < 52 else aim.length() - (1.8 if short else 0.0)
		var bits: int = PlayerCommand.pack_aim(aim, actions, reach)
		if tick == 30:
			bits |= 1 << actions.bit(&"ghost_deploy_4")
		if tick == CAST:
			bits |= 1 << actions.bit(&"ghost_deploy_3")
		var move: Vector2 = Vector2.ZERO
		if tick >= 52 and tick < 153:
			var goal: Vector2 = CORNER + Vector2(-6, 0)
			move = ((goal - r) * 2.0).limit_length() * TickInput.AXIS_MAX
		return TickInput.new(bits, roundi(move.x), roundi(move.y))


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var scenario: String = args.text("--case", "aim")
	if scenario == "sweep":
		_sweep()
		set_process(false)
		get_tree().quit()
		return
	_open(args.text("--seed", "3").to_int(), scenario)
	if DisplayServer.get_name() != "headless":
		_view()


func _open(value: int, scenario: String) -> void:
	var run: GauntletRun = GauntletRun.new()
	run.seed = value
	hand = Hand.new()
	session = GauntletSession.open_street(Events, Data, run, hand)
	add_child(session.world)
	session.world.set_process(false)
	hand.actions = session.actions
	hand.arena = session.stage.arena
	hand.short = scenario == "short"
	if scenario == "random":
		var rng: RandomNumberGenerator = session.world.context().rng.stream(&"relay_test")
		hand.offset = deg_to_rad(rng.randf_range(-30.0, 30.0))
	@warning_ignore("return_value_discarded")
	RunLoadout.apply(session.bonuses, run, [&"ohm", &"kerf"])
	hand.arena.rivet.pos = CORNER + Vector2(0, 4.8)
	for off: Vector2 in [Vector2(-1.5, 0), Vector2(0, 2), Vector2(0, 3.4), Vector2(2.4, 0)]:
		var at: Vector2 = CORNER + off
		var foe: Fighter = hand.arena.squad_ai.spawn_member(hand.arena, at, &"sentry_turret")
		foe.pos = at


func _sweep() -> void:
	for value: int in range(1, 11):
		for case: String in ["aim", "random"]:
			_open(value, case)
			for _i: int in CAST + 30:
				session.step()
			var chain: KerfChain = session.pilot.ghosts.deploy.dump.kerf.chain
			var hp: float = 0.0
			for foe: Fighter in hand.arena.hostiles:
				hp += foe.hp
			Log.info(
				"relay",
				(
					"seed=%d case=%s angle=%.1f bend=%d cuts=%d hp=%.1f hash=%s"
					% [
						value,
						case,
						rad_to_deg(hand.offset),
						chain.bent_index,
						chain.cut_ticks.size(),
						hp,
						session.world.loop().state_hash()
					]
				)
			)
			_close()


func _view() -> void:
	ViewMode.select("tilt70")
	street = GauntletView.new(session.street)
	street.px_per_m = 32
	street.focus = CORNER
	street.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(street)
	street.hud_view.visible = false
	var rigs: ArenaRigs = ArenaRigs.new()
	add_child(rigs)
	if not rigs.attach(session.stage, street, session.world.context()):
		get_tree().quit(2)


func _process(_delta: float) -> void:
	session.step()
	var tick: int = session.stage.tick
	var chain: KerfChain = session.pilot.ghosts.deploy.dump.kerf.chain
	if tick in [52, 150, CAST + 1, CAST + 13, CAST + 30]:
		var states: Array[String] = []
		for foe: Fighter in hand.arena.hostiles:
			states.append("%s=%.1f" % [foe.pos, foe.hp])
		Log.info(
			"relay",
			(
				"%d rivet=%s left=%s pos=%s foes=%s"
				% [tick, hand.arena.rivet.pos, chain.relay.left, chain.relay.at, states]
			)
		)
	if tick == CAST + 30:
		Log.info(
			"relay",
			(
				"offset=%.3f bend=%d cuts=%s path=%s hash=%s"
				% [
					hand.offset,
					chain.bent_index,
					chain.cut_ticks,
					chain.path,
					session.world.loop().state_hash()
				]
			)
		)
	if tick >= FINISH:
		set_process(false)
		get_tree().quit()


func _exit_tree() -> void:
	if session != null:
		_close()


func _close() -> void:
	session.pilot.ghosts.deploy.dump.stage_now = null
	session.close()
	session = null
