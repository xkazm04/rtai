extends Node
## n41 squad film: two cops, one sedan, the loading bay. The marks and input
## are staged. All movement and pose changes after that belong to the game.

const KNOWN_FLAGS: PackedStringArray = ["--case", "--ppm", "--ticks"]
const RIVET: Vector2 = Vector2(15.0, 4.2)
const CAR: Vector2 = Vector2(15.0, -0.5)
const PRESS_TICK: int = 116

var bus: EventBus = EventBus.new()
var data: DataStore = DataStore.new()
var session: GauntletSession
var street: GauntletView
var input: Pad = Pad.new()
var rigs: ArenaRigs
var _ticks: int = 300
var _car: VehicleBody


func _ready() -> void:
	var args: ArenaArgs = ArenaArgs.parse()
	input.case = args.text("--case", "dent")
	_ticks = args.text("--ticks", "300").to_int()
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3
	session = GauntletSession.open_street(bus, data, run, input)
	if session == null or session.cars == null or input.case not in ["dent", "keep", "wreck"]:
		Log.error("car-break", "use --n40=on --case=dent|keep|wreck")
		get_tree().quit(2)
		return
	add_child(session.world)
	session.world.set_process(false)
	input.stage = session.stage
	session.pilot.ghosts.forms.apply_locks([&"dent"])
	session.pilot.ghosts.transform_unlocked = false
	_dress()
	street = GauntletView.new(session.street)
	street.px_per_m = args.text("--ppm", "42").to_int()
	street.focus = CAR
	street.bind(session.stage, CollectCallWorld.new(session.stage), null)
	add_child(street)
	rigs = ArenaRigs.new()
	add_child(rigs)
	if not rigs.attach(session.stage, street, session.world.context()):
		Log.error("car-break", "no rigs")
		get_tree().quit(2)


func _dress() -> void:
	var stage: ArenaStage = session.stage
	var seg: GauntletSegment = session.street.current()
	stage.arena.rivet.pos = RIVET
	for car: VehicleBody in stage.vehicles.cars.duplicate():
		if seg.bounds.has_point(car.pos):
			stage.vehicles.cars.erase(car)
	for p: ArenaStation.Prop in seg.station.props.duplicate():
		if p.size == GauntletCars.FOOT or p.at == Vector2(15, -4):
			seg.station.props.erase(p)
	# Use production parking so the combined night sees the same footprint and art.
	_car = session.cars._park(seg, {"at": [CAR.x, CAR.y], "kind": "sedan"})
	session.street.rebuild(stage)
	for x: float in [11.4, 18.6]:
		var at: Vector2 = Vector2(x, -2.1)
		var h: Fighter = stage.arena.squad_ai.spawn_member(stage.arena, at, &"patrol_cop")
		h.pos = at
	Log.info("car-break", "scene=%s case=%s" % [seg.id, input.case])


func _process(_delta: float) -> void:
	if session == null:
		return
	if session.stage.tick == PRESS_TICK and input.case == "wreck":
		_car.state = VehicleBody.State.WRECK
	session.step()
	var tick: int = session.stage.tick
	if tick in [90, PRESS_TICK, PRESS_TICK + 5, PRESS_TICK + 14, PRESS_TICK + 30, _ticks]:
		_log_poses(tick)
		var pit: EnemyPit = session.stage.arena.squad_ai.pit
		if pit.tactics != null and pit.tactics.n40 != null:
			var live: SquadN40 = pit.tactics.n40
			Log.info("car-break", "tick=%d held=%s %s" % [tick, live.cars.held, live.counts()])
	if tick >= _ticks:
		set_process(false)
		get_tree().quit()


func _log_poses(tick: int) -> void:
	var poses: Array[String] = []
	for h: Fighter in session.stage.arena.hostiles:
		var host: CutRig = rigs.rigs.rig_for(h.id)
		var source: Sprite2D = host.head_card if host != null else rigs.wave_cards.card_for(h.id)
		var cell: StringName = SquadCarPose.CELL
		var view: String = "default"
		if source != null and source.has_meta(cell):
			var card: Sprite2D = source.get_meta(cell)
			if card.is_visible_in_tree():
				view = "%s %s" % [card.texture.resource_path.get_file(), card.frame_coords]
		var tell: int = RangedTell.left(h, session.stage.arena)
		poses.append("%d %s %s tell=%d" % [h.id, h.pos, view, tell])
	Log.info("car-break", "tick=%d after previous pose %s" % [tick, poses])


func _exit_tree() -> void:
	if session != null:
		input.stage = null
		# This isolated fixture owns its arena. Drop the render callbacks that
		# close over the arena and the lamp relay that closes over itself.
		var arena: CombatArena = session.stage.arena
		var hooks: Array[Signal] = [
			arena.kill_landed, arena.struck, arena.wounded, ClawGraze.of(arena).grazed
		]
		if arena.duel != null and arena.duel.stance != null:
			hooks.append(arena.duel.stance.tally.parried)
		for hook: Signal in hooks:
			for entry: Dictionary in hook.get_connections():
				var callback: Callable = entry.callable
				hook.disconnect(callback)
		if is_instance_valid(street) and street._lamps != null:
			session.street.window_changed.disconnect(street._lamps.refresh)
			street._lamps.refresh = Callable()
		session.pilot.ghosts.deploy.dump.stage_now = null
		for key: StringName in [ArenaCarCombat.META, ImpactFx.CAM_KEY]:
			if arena.has_meta(key):
				arena.remove_meta(key)
		session.close()
		session = null
	if is_instance_valid(bus):
		bus.free()
	if is_instance_valid(data):
		data.free()


class Pad:
	extends InputSource
	var stage: ArenaStage
	var case: String

	func sample(tick: int) -> TickInput:
		var actions: PlayerActions = stage.pilot.actions
		var bits: int = 0
		if stage.pilot.ghosts.forms.selected != &"dent" and tick % 2 == 0:
			bits |= 1 << actions.bit(&"power_gearbox")
		if tick == PRESS_TICK and case == "dent":
			bits |= 1 << actions.bit(&"ghost_deploy")
		bits |= PlayerCommand.pack_aim(Vector2.RIGHT, actions, 8.0)
		return TickInput.new(bits, 0, 0)
