extends "res://dev/gauntlet/gauntlet.gd"
## n41 combined take. The bot uses only ordinary controls and the run's actual unlocks.
## Let an officer settle at a car, then call Dent down the street. No positions, target
## choices, damage, clocks or AI are overridden. Without --bot this is ordinary live play.


class StreetHand:
	extends GauntletTestPlayer

	const SETTLE: int = 36
	const WAIT: int = 570
	var _actions: PlayerActions
	var _street: GauntletStreet
	var _entered: int = -1
	var _sent: int = -1
	var _parked: Vector2 = Vector2.INF
	var _since: int = -1
	var _checked: bool = false

	func bind(r: GauntletRun, s: ArenaSession) -> void:
		super.bind(r, s)
		_actions = s.actions
		_street = (s as GauntletSession).street

	func sample(tick: int) -> TickInput:
		if _run.wave != 1:
			return super.sample(tick)
		if _entered < 0:
			_entered = tick
			Log.info("street", "block=%s tick=%d" % [_street.current().id, tick])
		if _sent >= 0:
			_check(tick)
			if tick > _sent + 50:
				return super.sample(tick)
			return _hand(0, false)
		var tactics: SquadTactics = _stage.arena.squad_ai.pit.tactics
		if tactics == null or tactics.n40 == null or tick > _entered + WAIT:
			return super.sample(tick)
		return _stage_throw(tick, _occupied(tactics.n40.cars))

	func _stage_throw(tick: int, car: Vector2) -> TickInput:
		if car != _parked:
			_parked = car
			_since = tick
		if car.is_finite() and not _nearest(car):
			var sign_x: int = 1 if car.x > _stage.arena.rivet.pos.x else -1
			return _hand(sign_x * TickInput.AXIS_MAX, false)
		if car.is_finite() and tick - _since >= SETTLE:
			_sent = tick
			Log.info("street", "press tick=%d, occupied=%s" % [tick, car])
			return _hand(0, true)
		var x: float = _stage.arena.rivet.pos.x - _street.current().start_x
		return _hand(TickInput.AXIS_MAX if x < 11.5 and not car.is_finite() else 0, false)

	func _occupied(cars: SquadCars) -> Vector2:
		for e: EnemyAgent in _stage.arena.squad_ai.pit.agents:
			if not cars.held.has(e.id) or e.pos.distance_to(cars.held[e.id]) > SquadCars.AT_M:
				continue
			var centre: Vector2 = cars.car_of[e.id].get_center()
			if centre.distance_to(_stage.arena.rivet.pos) <= SoulsN40.shipped().fling_seek_m:
				return centre
		return Vector2.INF

	func _nearest(at: Vector2) -> bool:
		var pos: Vector2 = _stage.arena.rivet.pos
		for car: VehicleBody in _stage.cars():
			if (
				car.state != VehicleBody.State.WRECK
				and pos.distance_to(car.pos) < pos.distance_to(at)
			):
				return false
		return true

	func _hand(x: int, press: bool) -> TickInput:
		var buttons: int = PlayerCommand.pack_aim(Vector2.RIGHT, _actions, 8.0)
		if press:
			buttons |= 1 << _actions.bit(&"ghost_deploy_1")
		return TickInput.new(buttons, x, 0)

	func _check(tick: int) -> void:
		if _checked or tick < _sent + 2:
			return
		_checked = true
		var fling: DentCarFling = _stage.pilot.ghosts.deploy.dump.fling
		var same: bool = fling.flings > 0 and fling.from.is_equal_approx(_parked)
		Log.info("street", "held car thrown=%s tick=%d from=%s" % [same, tick, fling.from])


func _bot() -> GauntletPilot:
	return StreetHand.new()
