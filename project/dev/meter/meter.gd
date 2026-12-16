extends World
## Scene-local free roam. Install the trial before World starts recording or verifying
## a replay, so the very first snapshot includes the cab and the fare.

const KNOWN_FLAGS: PackedStringArray = []

var _trip: CabMeter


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
		MeterHud.mount(self, _trip, _roam.view.city_view.markers)
	add_child(TripMonitor.new(self, _trip, mode != "", _roam.cast))


func _unhandled_input(event: InputEvent) -> void:
	if _trip == null or _trip.result == CabMeter.Result.LIVE:
		return
	if event.is_action_pressed(&"ui_accept"):
		get_tree().reload_current_scene.call_deferred()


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
