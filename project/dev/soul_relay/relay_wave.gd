extends Node
## A numbered street start with real wave spawns, no staged positions and two
## standard cards. The pilot crosses the contact and turns to face it. The
## second press is on a fixed tick after Ohm, even on a miss or with Relay off.

const KNOWN_FLAGS: PackedStringArray = ["--seed", "--case"]
const WAVE: int = 6

var run: GauntletRun = GauntletRun.new()
var session: GauntletSession
var picker: GauntletPilot = GauntletPilot.new()
var waves: GauntletWaves
var wheel: Wheel = Wheel.new()


class Wheel:
	extends InputSource
	var actions: PlayerActions
	var arena: CombatArena
	var short: bool
	var call_tick: int = -1
	var press: int = -1
	var spot: Vector2
	var tape: Array = []

	func sample(tick: int) -> TickInput:
		var r: Vector2 = arena.rivet.pos
		if call_tick < 0:
			_opening(r, tick)
		var aim: Vector2 = Vector2.RIGHT * 4
		var travel: Vector2 = Vector2.RIGHT
		var charging: bool = call_tick >= 0 and tick < call_tick + 19
		if charging:
			aim = spot - r
		elif call_tick >= 0:
			aim = spot - r
			travel = ((spot + Vector2(0.2, -5.2) - r) * 1.75).limit_length()
			if tick > call_tick + 100:
				travel = Vector2.ZERO
		var loss: float = 1.8 if short and call_tick >= 0 and not charging else 0.0
		var bits: int = PlayerCommand.pack_aim(aim, actions, maxf(0.1, aim.length() - loss))
		if tick == call_tick:
			bits |= 1 << actions.bit(&"ghost_deploy_4")
		if tick == press:
			bits |= 1 << actions.bit(&"ghost_deploy_3")
		if call_tick < 0 or (not charging and travel.length() > 0.6):
			bits |= 1 << actions.bit(&"sprint")
		var axis: Vector2 = travel * TickInput.AXIS_MAX
		tape.append([tick, bits, roundi(axis.x), roundi(axis.y)])
		return TickInput.new(bits, roundi(axis.x), roundi(axis.y))

	func _opening(r: Vector2, tick: int) -> void:
		var distance: float = 8.0
		for foe: Fighter in arena.hostiles:
			if not foe.alive() or foe.pos.x < r.x + 1.0 or absf(foe.pos.y) >= 4.0:
				continue
			var d: float = r.distance_to(foe.pos)
			if d <= distance:
				call_tick = tick
				press = tick + 148
				spot = foe.pos + Vector2(-0.75, 0)
				distance = d


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	_open(args.text("--seed", "19").to_int(), args.text("--case", "wave") == "short")
	if DisplayServer.get_name() != "headless":
		_view()


func _open(value: int, short: bool) -> void:
	run.seed = value
	run.controls = &"wheel"
	session = GauntletSession.open_street(Events, Data, run, wheel)
	add_child(session.world)
	session.world.set_process(false)
	run.wave = WAVE - 1
	picker.configure(&"expert", &"greedy", run.seed)
	picker.bind(run, session)
	waves = GauntletWaves.attach(session, run, picker, WAVE)
	@warning_ignore("return_value_discarded")
	RunLoadout.apply(session.bonuses, run, [&"ohm", &"kerf"])
	wheel.actions = session.actions
	wheel.arena = session.stage.arena
	wheel.short = short


func _view() -> void:
	ViewMode.select("tilt70")
	var street: GauntletView = GauntletView.new(session.street)
	street.px_per_m = 32
	street.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(street)
	street.hud_view.visible = false
	var hud: GauntletHud = GauntletHud.new()
	hud.session = session
	hud.run = run
	hud.waves = waves
	add_child(hud)
	var rigs: ArenaRigs = ArenaRigs.new()
	add_child(rigs)
	if not rigs.attach(session.stage, street, session.world.context()):
		get_tree().quit(2)
	if rigs.ghost_view != null:
		street.style_ghost_meter(rigs.ghost_view.hud)


func _step() -> void:
	session.step()
	if wheel.call_tick > 0 and session.stage.tick == wheel.call_tick + 18:
		wheel.spot = session.pilot.ghosts.deploy.dump.circuit.last_from


func _process(_delta: float) -> void:
	_step()
	var tick: int = session.stage.tick
	if wheel.press > 0 and tick == wheel.press + 27:
		var chain: KerfChain = session.pilot.ghosts.deploy.dump.kerf.chain
		Log.info(
			"relay",
			(
				"ohm=%d kerf=%d bend=%d cuts=%s"
				% [wheel.call_tick, wheel.press, chain.bent_index, chain.cut_ticks]
			)
		)
		Log.info("relay", "hash=%s" % session.world.loop().state_hash())
	if tick >= 1100 or (wheel.press > 0 and tick > wheel.press + 76) or waves.done:
		Log.info("relay", "controls=%s" % JSON.stringify(wheel.tape).sha256_text())
		set_process(false)
		get_tree().quit()


func _exit_tree() -> void:
	if session != null:
		_close()


func _close() -> void:
	session.pilot.ghosts.deploy.dump.stage_now = null
	session.close()
	session = null
