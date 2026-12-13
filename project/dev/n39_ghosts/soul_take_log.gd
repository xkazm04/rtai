class_name SoulTakeLog
extends ArenaHook
## Read-only: one line per soul press and per release, with the sim tick and what stood near
## the spot, so a take's cut is found without watching it and a run can be counted.

const NEAR_M: float = 8.0

var presses: Dictionary[StringName, int] = {}
var kills: Dictionary[StringName, int] = {}
var _start: int = -1
var _perfect: int = 0
var _paid: int = 0
var _answers: int = 0


func step(stage: ArenaStage, tick: int) -> void:
	var deploy: GhostDeploy = stage.pilot.ghosts.deploy
	if deploy.start_tick != _start:
		_start = deploy.start_tick
		if _start >= 0:
			presses[deploy.form] = presses.get(deploy.form, 0) + 1
			var row: Array = [deploy.form, _near(stage), _alive(stage), _cars(stage)]
			_log(tick, "press %s near=%d alive=%d %s" % row)
	_defence(stage.pilot.ghosts.answer, tick)
	var strike: GhostDeployStrike = deploy.strike
	if strike.release_tick == tick:
		var form: StringName = strike.release_form
		kills[form] = kills.get(form, 0) + strike.release_kills
		_log(
			tick,
			(
				(
					"release %s kills=%d stuns=%d near=%d alive=%d hp=%.0f chained=%d"
					+ " dread=%d bowled=%d line=%d pins=%d cars=%d"
				)
				% [
					form,
					strike.release_kills,
					strike.release_stuns,
					_near(stage),
					_alive(stage),
					stage.arena.rivet.hp,
					int(deploy.dump.kerf.chain.cut_at(tick)),
					deploy.dump.dread.routs,
					deploy.dump.bowl.hits,
					deploy.dump.circuit.hits,
					deploy.dump.pin.pins,
					deploy.dump.car_bomb.blasts
				]
			)
		)


## One line per perfect defence (paid or inside the gap) and one per soul answer.
func _defence(answer: SoulAnswer, tick: int) -> void:
	var perfect: int = answer.perfect_parries + answer.perfect_dodges
	if perfect != _perfect:
		_perfect = perfect
		var pays: int = int(answer.paid != _paid)
		_paid = answer.paid
		_tag(tick, "perfect %s paid=%d refunded=%d" % [answer.paid_kind, pays, answer.refunded])
	if answer.answers != _answers:
		_answers = answer.answers
		_tag(tick, "answer %s kills=%d" % [answer.answer_form, answer.answer_kills])


func _tag(tick: int, what: String) -> void:
	Log.info("soul-n39", "tick=%d frame=%d %s" % [tick, Engine.get_frames_drawn(), what])


func _near(stage: ArenaStage) -> int:
	var spot: Vector2 = stage.pilot.ghosts.deploy.spot
	var n: int = 0
	for foe: Fighter in stage.arena.hostiles:
		if foe.alive() and foe.pos.distance_to(spot) <= NEAR_M:
			n += 1
	return n


## The live car nearest Rivet: its distance, and the hostiles a car bomb there would reach
## (Dent's blast_radius_m). "car=-" on a stage without cars.
func _cars(stage: ArenaStage) -> String:
	if stage.vehicles == null:
		return "car=-"
	var rivet: Vector2 = stage.arena.rivet.pos
	var best: VehicleBody = null
	for car: VehicleBody in stage.cars():
		if car.state == VehicleBody.State.WRECK:
			continue
		if best == null or car.pos.distance_to(rivet) < best.pos.distance_to(rivet):
			best = car
	if best == null:
		return "car=none"
	var r: float = stage.pilot.ghosts.deploy.strike.attacks.num(DentStage.GHOST, &"blast_radius_m")
	var by: int = 0
	for foe: Fighter in stage.arena.hostiles:
		by += int(foe.alive() and foe.pos.distance_to(best.pos) <= r)
	return "car=%.1fm by_car=%d" % [best.pos.distance_to(rivet), by]


func _alive(stage: ArenaStage) -> int:
	return stage.arena.hostiles_alive()


func _log(tick: int, what: String) -> void:
	Log.info("soul-take", "tick=%d frame=%d %s" % [tick, Engine.get_frames_drawn(), what])
