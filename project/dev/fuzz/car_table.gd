extends Node
## n45 street-wrecks: one car in the middle of the street in every state it can be in, and
## everybody sent across it in turn. Prints one line a pair: did he go through the drawn hull, and
## was there a wall where no car is drawn. Run it with --street-wrecks-n45 off and on.
## --case=<state> takes one state only.

const KNOWN_FLAGS: PackedStringArray = ["--case"]
const CAR: Vector2 = Vector2(15.0, 0.0)
const TICKS: int = 150
const STATES: Array[StringName] = [
	&"parked",
	&"pushed",
	&"burning",
	&"wrecked",
	&"thrown_wreck",
	&"let_go",
	&"cleared",
	&"in_dents_hands"
]
const WHO: Array[StringName] = [
	&"rivet_walk",
	&"rivet_dodge",
	&"officer",
	&"pouncer",
	&"torque_walk",
	&"torque_leap",
	&"round_out",
	&"round_in"
]

var _bus: EventBus = EventBus.new()
var _data: DataStore = DataStore.new()


func _ready() -> void:
	_all.call_deferred()


func _all() -> void:
	var only: String = ArenaArgs.parse().text("--case")
	for state: StringName in STATES:
		if only != "" and only != state:
			continue
		var said: Array[String] = []
		for who: StringName in WHO:
			said.append("%s=%s" % [who, _run(state, who)])
		Log.info("wrecks", "%s: %s" % [state, " ".join(PackedStringArray(said))])
	_bus.free()
	_data.free()
	get_tree().quit()


func _run(state: StringName, who: StringName) -> String:
	var pad: Pad = Pad.new()
	var run: GauntletRun = GauntletRun.new()
	run.seed = 3
	var play: WavePlay = WavePlay.new()
	play.session = GauntletSession.open_street(_bus, _data, run, pad)
	var stage: ArenaStage = play.session.stage
	pad.stage = stage
	stage.arena.rivet.hp = 1.0e6
	stage.arena.rivet.max_hp = 1.0e6
	stage.arena.rivet.pos = CAR + Vector2(0.0, 4.0)
	var car: VehicleBody = _car(play.session, state)
	for i: int in 25:
		play.session.step()
	var watch: FuzzCarWatch = FuzzCarWatch.new(play)
	var actor: Actor = Actor.new(play.session, who, car)
	pad.who = who
	for i: int in TICKS:
		actor.before(i)
		play.session.step()
		actor.after()
		watch.step()
	var out: String = actor.verdict(watch)
	stage.pilot.ghosts.deploy.dump.fling.car = null
	pad.stage = null
	play.session.close()
	return out


## The one car of the block, on CAR, in `state`. It is parked the game's way first.
func _car(s: GauntletSession, state: StringName) -> VehicleBody:
	var seg: GauntletSegment = s.street.current()
	for b: VehicleBody in s.stage.vehicles.cars.duplicate():
		if seg.bounds.has_point(b.pos):
			s.stage.vehicles.cars.erase(b)
	seg.station.props.clear()
	var home: Vector2 = CAR
	if state in [&"pushed", &"thrown_wreck", &"let_go"]:
		home = CAR + Vector2(9.0, 0.0)
	var car: VehicleBody = s.cars._park(seg, {"at": [home.x, home.y], "kind": "sedan"})
	s.street.rebuild(s.stage)
	var hp: float = s.stage.vehicles.rules.hp
	match state:
		&"pushed":
			car.pos = CAR
			car.head = Vector2.from_angle(0.12)
		&"burning":
			car.hp_lost = hp * 0.8
			car.state = s.stage.vehicles.rules.state_for(car.hp_lost, false)
		&"wrecked":
			car.state = VehicleBody.State.WRECK
		&"thrown_wreck", &"let_go":
			DentCurbGap.seized(s.stage, car.pos)
			car.soul_hijacked = true
			car.pos = CAR
			car.head = Vector2.from_angle(0.6)
			if state == &"thrown_wreck":
				car.state = VehicleBody.State.WRECK
		&"cleared":
			s.stage.vehicles.cars.erase(car)
		&"in_dents_hands":
			DentCurbGap.seized(s.stage, car.pos)
			car.soul_hijacked = true
			s.stage.pilot.ghosts.deploy.dump.fling.car = car
	return car


class Actor:
	var s: GauntletSession
	var who: StringName
	var car: VehicleBody
	var foe: Fighter
	var hook: BossHook
	var shot: Shot
	var through: bool = false

	func _init(p_s: GauntletSession, p_who: StringName, p_car: VehicleBody) -> void:
		s = p_s
		who = p_who
		car = p_car
		var arena: CombatArena = s.stage.arena
		var north: Vector2 = CAR - Vector2(0.0, 3.6)
		if who == &"officer" or who == &"pouncer":
			var kind: StringName = &"riot_cop" if who == &"officer" else &"pouncer"
			foe = arena.squad_ai.spawn_member(arena, north, kind)
			foe.pos = north
		elif who in [&"torque_walk", &"torque_leap"]:
			hook = GauntletBoss.new().mount(s.stage, s.world.context().rng, &"torque")
			foe = hook.fight.body
			foe.pos = north
			foe.hp = 1.0e6

	func before(i: int) -> void:
		var arena: CombatArena = s.stage.arena
		if who == &"torque_leap" and i % 60 == 10:
			hook.fight.begin(hook.fight.spec.attacks[&"spin_kick"], arena.rivet.pos)
		if who in [&"round_out", &"round_in"] and i == 5:
			shot = Shot.new()
			shot.weapon = &"pistol"
			shot.from_rivet = who == &"round_out"
			var up: float = -1.0 if shot.from_rivet else 1.0
			shot.pos = CAR + Vector2(0.4, -2.5 * up)
			shot.origin = shot.pos
			shot.vel = Vector2(0.0, 30.0 * up)
			arena.shots.append(shot)

	func after() -> void:
		if shot != null and shot in s.stage.arena.shots:
			through = through or (shot.pos.y - CAR.y) * signf(shot.vel.y) > 1.2

	func verdict(watch: FuzzCarWatch) -> String:
		var out: String = "solid"
		if shot != null:
			out = "THROUGH" if through else "solid"
		for row: Dictionary in watch.crossed:
			if (row["who"] == "rivet") == (foe == null):
				out = "THROUGH(%s,%d)" % [row["doing"], row["ticks"]]
				break
		if watch.vaults > 0:
			out = "vault"
		var wall: String = "+EMPTY_WALL" if watch.empty_ticks > 0 else ""
		return out + wall


class Pad:
	extends InputSource
	var stage: ArenaStage
	var who: StringName

	func sample(tick: int) -> TickInput:
		if who not in [&"rivet_walk", &"rivet_dodge"]:
			return TickInput.new(0, 0, 0)
		var bits: int = 0
		if who == &"rivet_dodge" and tick % 40 == 38:
			bits = 1 << stage.pilot.actions.bit(&"roll")
		return TickInput.new(bits, 0, -TickInput.AXIS_MAX)
