extends Node
## A numbered street start with real wave spawns, no staged positions and two
## standard cards. The pilot crosses the contact and turns to face it. The
## second press is on a fixed tick after Ohm, even on a miss or with Relay off.
## Progress starts at wave one with the expert pilot. It can die before the handoff.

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
	var bot: GauntletPilot
	var progress: bool = false
	var call_tick: int = -1
	var press: int = -1
	var spot: Vector2
	var tape: Array = []

	func sample(tick: int) -> TickInput:
		if bot != null:
			var cmd: TickInput = bot.sample(tick)
			tape.append([tick, cmd.buttons, cmd.move_x, cmd.move_y])
			return cmd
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
			var flank: Vector2 = Vector2(0, -5.1) if progress else Vector2(0.2, -5.2)
			travel = ((spot + flank - r) * 1.75).limit_length()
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
		var distance: float = 6.0 if progress else 8.0
		for foe: Fighter in arena.hostiles:
			if not foe.alive() or foe.pos.x < r.x + 1.0 or absf(foe.pos.y) >= 4.0:
				continue
			var d: float = r.distance_to(foe.pos)
			if d <= distance:
				call_tick = tick
				press = tick + (167 if progress else 148)
				spot = foe.pos + Vector2(1.75 if progress else -0.75, 0)
				distance = d


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	var mode: String = args.text("--case", "wave")
	var progress: bool = mode in ["progress", "progress-short"]
	var value: int = args.text("--seed", "13" if progress else "19").to_int()
	_open(value, mode in ["short", "progress-short"], progress)
	if DisplayServer.get_name() != "headless":
		_view()


func _open(value: int, short: bool, progress: bool = false) -> void:
	run.seed = value
	run.controls = &"wheel"
	if progress:
		run.profile = &"expert"
		picker = GauntletTestPlayer.new()
		wheel.progress = true
		wheel.bot = picker
	session = GauntletSession.open_street(Events, Data, run, wheel)
	add_child(session.world)
	session.world.set_process(false)
	if not progress:
		run.wave = WAVE - 1
	picker.configure(&"expert", &"greedy", run.seed)
	picker.bind(run, session)
	waves = GauntletWaves.attach(session, run, picker, WAVE)
	var cards: Array[StringName] = [&"ohm", &"kerf"]
	if progress:
		cards = [&"tonnage", &"dent", &"ohm", &"kerf"]
	@warning_ignore("return_value_discarded")
	RunLoadout.apply(session.bonuses, run, cards)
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
	if wheel.bot != null and run.wave >= WAVE and _clear():
		wheel.bot = null
		Log.info("relay", "pilot handoff=%d" % session.stage.tick)
	if wheel.call_tick > 0 and session.stage.tick == wheel.call_tick + 18:
		wheel.spot = session.pilot.ghosts.deploy.dump.circuit.last_from


func _clear() -> bool:
	var ghost: GhostDeploy = session.pilot.ghosts.deploy
	var forms: GhostForms = session.pilot.ghosts.forms
	if (
		not forms.settled()
		or forms.current() != GhostForms.BASE
		or GhostNumberKeys.in_car(session.stage)
		or ghost.phase != GhostDeploy.Phase.IDLE
		or ghost.cooldowns.has(&"ohm")
		or ghost.cooldowns.has(&"kerf")
	):
		return false
	for foe: Fighter in wheel.arena.hostiles:
		if foe.alive() and session.pilot.ghosts.deploy.strike.is_boss(session.stage, foe):
			return false
	return true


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
		Log.info("relay", "path=%s hash=%s" % [chain.path, session.world.loop().state_hash()])
	var limit: int = 20000 if wheel.progress else 1100
	if tick >= limit or (wheel.press > 0 and tick > wheel.press + 76) or waves.done:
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
