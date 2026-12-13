extends Node
## n39 ghosts, round 2 (dev only): one staged soul drop in the gauntlet street for a filmed
## take, one sim tick a frame (run it under --write-movie). --case=ohm: a knot ahead of Rivet
## and three men at his back on the same axis (the circuit runs through him). --case=tonnage:
## a knot of cops with a winch in the middle, aimed onto the winch (the pin). Every body
## thinks for itself (the press comes before the knot has moved far), so what a pin stops is
## on film. --case=dent (run it with --street-cars=on): a sedan beside his ram lane with three
## men behind it and two in the lane (the car bomb). The lane's flag decides what happens: film
## it off and on.

const KNOWN_FLAGS: PackedStringArray = ["--case", "--ppm", "--ticks"]
const PRESS_TICK: int = 50
const RIVET: Vector2 = Vector2(13.0, 0.0)
const AHEAD: Dictionary[String, float] = {"ohm": 7.0, "tonnage": 5.5, "dent": 8.0}
const FORM: Dictionary[String, StringName] = {"ohm": &"ohm", "tonnage": &"tonnage", "dent": &"dent"}
const CAR: Vector2 = Vector2(5.0, 2.1)
const BEHIND_CAR: Array[Vector2] = [Vector2(3.9, 4.2), Vector2(5.1, 4.4), Vector2(6.3, 4.1)]
const IN_LANE: Array[Vector2] = [Vector2(4.2, 0.3), Vector2(6.6, -0.4)]
const KNOT: Array[Vector2] = [
	Vector2(1.4, 0.6),
	Vector2(-1.2, 1.5),
	Vector2(0.4, -1.8),
	Vector2(2.6, -0.9),
	Vector2(-2.4, -1.1)
]
const BACK: Array[Vector2] = [Vector2(-4.6, 0.3), Vector2(-5.8, -0.4), Vector2(-6.9, 0.2)]

var bus: EventBus = EventBus.new()
var data: DataStore = DataStore.new()
var session: GauntletSession
var street: GauntletView
var input: Pad = Pad.new()
var _ticks: int = 300


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	input.case = args.text("--case", "ohm")
	_ticks = args.text("--ticks", "300").to_int()
	var run: GauntletRun = GauntletRun.new()
	run.seed = 24
	session = GauntletSession.open_street(bus, data, run, input)
	if session == null or not FORM.has(input.case):
		Log.error("soul-stage", "use --case=ohm|tonnage|dent")
		get_tree().quit(2)
		return
	add_child(session.world)
	session.world.set_process(false)
	session.stage.arena.rivet.pos = RIVET
	input.bind(session.stage)
	session.pilot.ghosts.forms.apply_locks([FORM[input.case]])
	session.pilot.ghosts.transform_unlocked = false
	street = GauntletView.new(session.street)
	street.px_per_m = args.text("--ppm", "32").to_int()
	street.focus = RIVET + Vector2(1.5, -0.6)
	street.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(street)
	var rigs: ArenaRigs = ArenaRigs.new()
	add_child(rigs)
	if not rigs.attach(session.stage, street, session.world.context()):
		Log.error("soul-stage", "no rigs")


func _process(_delta: float) -> void:
	if session == null:
		return
	session.step()
	var dump: TonnageDump = session.pilot.ghosts.deploy.dump
	if session.stage.tick == PRESS_TICK + 60:
		var text: String = "tick=%d frame=%d landed %s line=%d pins=%d cars=%d kills=%d hp=%.0f"
		var row: Array = [session.stage.tick, Engine.get_frames_drawn(), input.case]
		row += [dump.circuit.hits, dump.pin.pins, dump.car_bomb.blasts, session.stage.arena.kills]
		Log.info("soul-stage", text % (row + [session.stage.arena.rivet.hp]))
	if session.stage.tick >= _ticks:
		var hp: float = session.stage.arena.rivet.hp
		Log.info("soul-stage", "end kills=%d hp=%.0f" % [session.stage.arena.kills, hp])
		set_process(false)
		get_tree().quit()


func _exit_tree() -> void:
	if session != null:
		input.stage = null
		session.close()
		session = null
	if is_instance_valid(bus):
		bus.free()
	if is_instance_valid(data):
		data.free()


## Selects the case's soul and presses it once at PRESS_TICK, aimed at the spot ahead.
class Pad:
	extends InputSource

	var stage: ArenaStage
	var case: String = "ohm"
	var spot: Vector2

	func bind(source: ArenaStage) -> void:
		stage = source
		spot = RIVET + Vector2(AHEAD[case], 0.0)
		if case == "dent":
			for off: Vector2 in BEHIND_CAR + IN_LANE:
				_cop(RIVET + off)
			if stage.vehicles != null:
				@warning_ignore("return_value_discarded")
				stage.vehicles.spawn_parked(&"sedan", RIVET + CAR, Vector2.RIGHT)
			return
		for off: Vector2 in KNOT:
			_cop(spot + off)
		if case == "ohm":
			for off: Vector2 in BACK:
				_cop(RIVET + off)
		else:
			var winch: Fighter = stage.arena.squad_ai.spawn_member(stage.arena, spot, &"winch")
			winch.pos = spot

	func sample(tick: int) -> TickInput:
		var actions: PlayerActions = stage.pilot.actions
		var bits: int = 0
		if stage.pilot.ghosts.forms.selected != FORM[case] and tick % 2 == 0:
			bits |= 1 << actions.bit(&"power_gearbox")
		if tick == PRESS_TICK:
			bits |= 1 << actions.bit(&"ghost_deploy")
		var aim: Vector2 = spot - stage.arena.rivet.pos
		bits |= PlayerCommand.pack_aim(aim.normalized(), actions, aim.length())
		return TickInput.new(bits, 0, 0)

	func _cop(at: Vector2) -> void:
		var foe: Fighter = stage.arena.squad_ai.spawn_member(stage.arena, at, &"patrol_cop")
		foe.pos = at
