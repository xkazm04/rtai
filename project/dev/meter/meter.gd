extends World
## Scene-local free roam. Install the trial before World starts recording or verifying
## a replay, so the very first snapshot includes the cab and the fare.

const KNOWN_FLAGS: PackedStringArray = []

var _trip: CabMeter
var _restarting: bool = false


func _ready() -> void:
	if TestModeLaunch.handed(scene_file_path):
		@warning_ignore("return_value_discarded")
		TestModeLaunch.attach(self)
	super._ready()


func _seed_from_args() -> int:
	if TestModeLaunch.handed(scene_file_path):
		return int(TestModeLaunch.args_for(scene_file_path).number("--seed", DEFAULT_SEED))
	return super._seed_from_args()


## A whole ride is one local event domain. Its parked cab, city and listeners
## go away together on retry. Ordinary roam keeps the caller's bus.
func start(events: EventBus, data: DataStore, master_seed: int) -> void:
	if LaunchArgs.on("--meter-n41"):
		events = EventBus.new()
		add_child(events)
	super.start(events, data, master_seed)


func _exit_tree() -> void:
	super._exit_tree()  # finish the replay before unhooking the closing stage
	if _trip == null:
		return
	var s: RoamStage = _roam.stage
	if _roam.view != null:
		_roam.view.city_view.rig.stop_listening()
	# References back to their owners keep even a headless trip alive.
	_roam.live.cursor_px = Callable()
	s.pilot.ghosts.deploy.dump.stage_now = null
	s.pocket.heat.also_seen = Callable()
	if HeatZoneCue._heat == s.pocket.heat:
		@warning_ignore("return_value_discarded")
		HeatZoneCue.track(null)
	TrialArenaClose.release(s.arena)


func _register_features(with_views: bool) -> void:
	if not LaunchArgs.on("--meter-n41"):
		super._register_features(with_views)
		return
	var before: String = RoamFight.override
	if not LaunchArgs.has(RoamFight.FLAG):
		RoamFight.override = "on"
	super._register_features(with_views)
	RoamFight.override = before
	if _roam == null:
		Log.error("meter", "The cab needs the roam stage. Remove --roam-fight=off.")
		get_tree().quit(2)
		return
	_trip = CabMeter.new()
	_trip.stage = _roam.stage
	_trip.stage.follow.spawner.targets.cars = _trip.traffic
	_trip.cab = vehicles.spawn_parked(&"taxi", _trip.origin, Vector2.LEFT, 3)
	vehicles.seat(_trip.cab)
	_trip.stage.arena.rivet.pos = _trip.origin
	add_system(_trip)
	var mode: String = LaunchArgs.value("--meter-take")
	if mode in ["salvage", "loss"]:
		@warning_ignore("return_value_discarded")
		vehicles.rules.hurt_hp(_trip.cab, vehicles.rules.d2_at)
		var van: Vector2 = Vector2(_trip.first.x + 7.0, _trip.origin.y)
		@warning_ignore("return_value_discarded")
		vehicles.spawn_parked(&"van", van, Vector2.LEFT, 4)
	if not with_views:  # World verifies the tape and owns its exit status.
		return
	if mode != "":
		loop().set_input(MeterPilot.new(_trip, mode))
	if _roam.view != null:
		process_priority = RigTickOrder.WORLD_FIRST
		vehicles.doors.view = false  # the stage already draws him at exit, including ejection
		_roam.view.hud_view.state.cash_visible = false
		MeterCurb.mount(_roam.view.city_view, _trip)
		MeterHud.mount(self, _trip, _roam.view.city_view.markers)
	add_child(TripMonitor.new(self, _trip, mode != "", _roam.cast))


func _unhandled_input(event: InputEvent) -> void:
	if _trip == null or _trip.result == CabMeter.Result.LIVE:
		return
	if event.is_action_pressed(&"ui_accept") and not _restarting:
		# Two devices can both confirm on the same frame, before the deferred call runs.
		_restarting = true
		_restart.call_deferred()


func _restart() -> void:
	if not is_inside_tree() or get_tree().current_scene == null:
		return
	var result: Error = get_tree().reload_current_scene()
	if result != OK:
		_restarting = false
		Log.error("meter", "Retry failed: %s" % error_string(result))


class TripMonitor:
	extends Node
	var world: World
	var trip: CabMeter
	var trace: bool
	var seen: int = -1
	var cast: ArenaRigs
	var carried: LooseMeter

	func _init(scene: World, meter: CabMeter, verbose: bool, actors: ArenaRigs) -> void:
		world = scene
		trip = meter
		trace = verbose
		cast = actors
		process_priority = 30  # after GhostFormView (20), before RigDepthSort (100)

	func _process(_delta: float) -> void:
		# GhostFormView restores Rivet after the seat feed. Keep him hidden in the cab.
		if cast != null and trip.stage.service.driving != null:
			ArenaCarSeat.show_rivet(cast.rigs, trip.stage.arena.rivet)
		if cast != null and trip.loose and carried == null:
			var rig: CutRig = cast.rigs.rig_for(trip.stage.arena.rivet.id)
			if rig != null:
				carried = LooseMeter.carry(rig, trip)
		var tick: int = world.context().clock.tick()
		if tick == seen:
			return
		seen = tick
		if trace and tick % 30 == 0:
			var row: Array = [tick, trip.stage.arena.rivet.pos, trip.cab.speed(), trip.cab.hp_lost]
			Log.info("meter", "tick %d, at %s, v %.2f, damage %.1f" % row)
		if trip.result != CabMeter.Result.LIVE:
			var row: Array = [
				CabMeter.Result.keys()[trip.result], trip.score, trip.drive, trip.decide, trip.walk
			]
			Log.info("meter", "%s score %d, drive %d, choice %d, foot %d ticks" % row)
			world.set_process(false)
			set_process(false)
			if DisplayServer.get_name() == "headless":
				get_tree().quit(0)
