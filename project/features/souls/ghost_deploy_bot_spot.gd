class_name GhostDeployBotSpot
extends RefCounted
## Score the cursor positions the input word can send. Equal scores keep the bearing nearest
## the gun aim, then the shortest reach. The worth probe accepts single-body opportunities.

## n39: what each body the cut would chain into is worth to the bot (KerfChain; 0 bodies off).
const CHAIN_SCORE: float = 600.0
## n39: an ordinary body is worth Kerf when the cut carries on through this many more.
const FILE_OF: int = 2

var _stage: ArenaStage
var _actions: PlayerActions
var _attacks: GhostAttacks
var _row: GhostAttacks.DeployRow
var _form: StringName
var _require_fit: bool
var _ahead: float
var _radius: float
var _nearby: Array[BotView.Hostile] = []


func _init(stage: ArenaStage, actions: PlayerActions) -> void:
	_stage = stage
	_actions = actions
	_attacks = stage.pilot.ghosts.deploy.strike.attacks


func best(
	form: StringName, gun: Vector2, seen: Array[BotView.Hostile], require_fit: bool
) -> Vector2:
	_form = form
	_require_fit = require_fit
	_row = _attacks.deploy[form]
	var stomp: bool = form == HaulerStage.GHOST and not _row.drops()
	_ahead = _attacks.num(form, &"press_ahead_m") if stomp else 0.0
	_radius = _stage.pilot.hauler.form.num(&"stomp_radius_m") if stomp else 0.0
	var rivet: Fighter = _stage.arena.rivet
	var margin: float = maxf(_row.radius_m, _row.ram_half_m) + _ahead + _radius + rivet.radius_m
	_nearby.clear()
	var machines: int = 0
	var special: bool = false
	for foe: BotView.Hostile in seen:
		if not foe.alive or rivet.pos.distance_to(foe.pos) > _row.range_m + margin:
			continue
		_nearby.append(foe)
		machines += int(foe.robot)
		special = special or _special(foe)
	if _nearby.is_empty():
		return Vector2.ZERO
	if form == KerfStage.GHOST:
		return _kerf()
	if require_fit and not _fits(_nearby.size(), machines, special):
		return Vector2.ZERO
	return _area(gun, _nearby.size() + (10 * machines if form == OhmStage.GHOST else 0))


func _area(gun: Vector2, maximum: int) -> Vector2:
	var cursor: Vector2 = Vector2.ZERO
	var high: int = 0
	var first: int = roundi(gun.angle() * _actions.aim_steps / TAU)
	var reaches: int = mini(
		PlayerCommand.REACH_MAX, ceili(_row.range_m / _actions.aim_reach_step_m)
	)
	var from: Vector2 = _stage.arena.rivet.pos
	for i: int in _actions.aim_steps:
		var offset: int = ceili(i * 0.5) * (1 if i % 2 == 1 else -1)
		var face: Vector2 = Vector2.from_angle((first + offset) * TAU / _actions.aim_steps)
		for step: int in range(1, reaches + 1):
			var dist: float = minf(_row.range_m, step * _actions.aim_reach_step_m)
			var spot: Vector2 = from + face * dist
			var score: int = _score(face, spot)
			if score > high and GhostDeploySpot.clear(_stage, from, spot):
				high = score
				cursor = face * dist
				if high == maximum:
					return cursor
	return cursor


func _score(face: Vector2, spot: Vector2) -> int:
	var r: Fighter = _stage.arena.rivet
	var side: Vector2 = r.pos + face.orthogonal() * r.radius_m
	var bodies: int = 0
	var machines: int = 0
	var special: bool = false
	for foe: BotView.Hostile in _nearby:
		match _form:
			OhmStage.GHOST:
				if spot.distance_to(foe.pos) > _row.radius_m and not _on_circuit(spot, foe.pos):
					continue
			HaulerStage.GHOST:
				if _row.drops():
					# n31: the dump is a full circle on the spot (or on Rivet, drop_at rivet).
					var at: Vector2 = r.pos if _row.drop_at == &"rivet" else spot
					if at.distance_to(foe.pos) > _row.radius_m:
						continue
					bodies += _pin_worth(at, foe)
				elif (
					(foe.pos - spot).dot(face) < 0.0
					or (spot + face * _ahead).distance_to(foe.pos) > _radius
				):
					continue
			DentStage.GHOST:
				var near: Vector2 = Geometry2D.get_closest_point_to_segment(foe.pos, side, spot)
				if near.distance_to(foe.pos) > _row.ram_half_m:
					continue
		bodies += 1
		machines += int(foe.robot)
		special = special or _special(foe)
	bodies += _car_worth(side, spot)
	if _require_fit and not _fits(bodies, machines, special):
		return 0
	return bodies + (10 * machines if _form == OhmStage.GHOST else 0)


## n39: the bodies the car on Dent's lane would take when the ram sets it off (DentCarBomb).
func _car_worth(from: Vector2, spot: Vector2) -> int:
	if _form != DentStage.GHOST or not SoulsN39.on() or _stage.vehicles == null:
		return 0
	var reach: float = SoulsN39.shipped().car_reach_m
	var car: VehicleBody = DentCarBomb.pick(_stage.cars(), from, spot, reach)
	var worth: int = 0
	for foe: BotView.Hostile in _nearby if car != null else ([] as Array[BotView.Hostile]):
		worth += int(foe.pos.distance_to(car.pos) <= _attacks.num(_form, &"blast_radius_m"))
	return worth


## n39: a body on the line from Ohm at `spot` through Rivet is struck too (OhmCircuit).
func _on_circuit(spot: Vector2, at: Vector2) -> bool:
	if not SoulsN39.on():
		return false
	var from: Vector2 = _stage.arena.rivet.pos
	var far: Vector2 = OhmCircuit.far_end(spot, from)
	var near: Vector2 = Geometry2D.get_closest_point_to_segment(at, far, spot)
	return near.distance_to(at) <= SoulsN39.shipped().circuit_half_m


## n39: a body the dump will not kill is worth two more when he lands on it (TonnagePin).
func _pin_worth(at: Vector2, foe: BotView.Hostile) -> int:
	if not SoulsN39.on() or foe.hp <= _row.dump_damage:
		return 0
	return 2 * int(at.distance_to(foe.pos) <= _attacks.num(HaulerStage.GHOST, &"crush_m"))


func _special(foe: BotView.Hostile) -> bool:
	return (
		(_form == OhmStage.GHOST and foe.archetype == &"sentry_turret")
		or (_form == OhmStage.GHOST and SoulsN39.on() and NewFoes.is_kind(foe.archetype))
		or (_form == HaulerStage.GHOST and foe.archetype == &"war_machine")
	)


func _fits(bodies: int, machines: int, special: bool) -> bool:
	match _form:
		OhmStage.GHOST:
			return special or machines >= 2
		HaulerStage.GHOST:
			return special or bodies >= 3
	return bodies >= 2


func _kerf() -> Vector2:
	var eligible: Dictionary[int, bool] = {}
	for foe: BotView.Hostile in _nearby:
		if not _require_fit or foe.tier >= 3 or foe.archetype in [&"shield_robot", &"war_machine"]:
			eligible[foe.id] = true
	var best_cursor: Vector2 = Vector2.ZERO
	var high: float = 0.0
	var from: Vector2 = _stage.arena.rivet.pos
	var files: bool = _stage.pilot.ghosts.deploy.dump.kerf.chain.enabled
	for foe: BotView.Hostile in _nearby:
		var cursor: Vector2 = foe.pos - from
		if (not eligible.has(foe.id) and not files) or cursor.length() > _row.range_m:
			continue
		var word: TickInput = TickInput.new(
			PlayerCommand.pack_aim(cursor, _actions, cursor.length())
		)
		var c: PlayerCommand = PlayerCommand.decode(word, 0, _actions)
		var at: Vector2 = from + c.aim * minf(_row.range_m, c.aim_m)
		var victim: Fighter = GhostDeploySpot.kerf_target(_stage, at, c.aim, _attacks)
		if victim == null:
			continue
		var extra: int = _chain(from, victim)
		if not eligible.has(victim.id) and extra < FILE_OF:
			continue
		var damage: float = _attacks.num(
			_form, &"robot_damage" if victim.machine else &"human_damage"
		)
		var score: float = minf(victim.hp, damage) + (1000.0 if victim.hp <= damage else 0.0)
		score += CHAIN_SCORE * extra
		if score > high:
			best_cursor = cursor
			high = score
	return best_cursor


## n39: how many more bodies a cut on `victim` would carry on through (0 with the flag off).
func _chain(from: Vector2, victim: Fighter) -> int:
	var deploy: GhostDeploy = _stage.pilot.ghosts.deploy
	return deploy.dump.kerf.chain.plan(deploy, from, victim).size()
