class_name TorqueDuelTrial
extends RefCounted
## Torque in his second phase (the one with both leaps) on the gauntlet's first block, its road set
## with parked cars and planters, against the boss bot. Three rules, none about who wins:
##   - no step of his goes through a fixed object, a parked car or a prop (--torque-walls-n45);
##   - no solid stands there that nobody draws (--torque-walls-n45);
##   - he never stands still between blows for longer than IDLE ticks.

const TICKS: int = 6000
const IDLE: int = 2 * SimClock.TICK_RATE
const STILL_MPS: float = 0.5
const IN_M: float = 0.15
## Where the extra things stand on the block: staggered, with lanes between them.
const CARS: Array[Vector2] = [
	Vector2(8.0, -2.4), Vector2(14.0, 2.4), Vector2(20.0, -2.4), Vector2(26.0, 2.4)
]
const PLANTERS: Array[Vector2] = [Vector2(8.0, 2.6), Vector2(20.0, 2.6)]
const PLANTER_M: Vector2 = Vector2(3.0, 1.0)
## The staged leaps: a row of cars down the middle, the two of them across one from each other.
const ROW: Array[Vector2] = [Vector2(9.0, 0.0), Vector2(16.0, 0.0), Vector2(23.0, 0.0)]
const ASIDE: Vector2 = Vector2(0.4, 3.4)
const LEAP_TICKS: int = 130
const LOOK_TICKS: int = 20
const LEAPS: Array[StringName] = [&"wall_kick", &"spin_kick"]
## Fewer leaps than this and the fight showed nothing (6 to 23 a seed when it was written).
const FEWEST_LEAPS: int = 3

var faults: PackedStringArray = []
var _stage: ArenaStage
var _hook: BossHook
var _fight: BossFight
var _bus: EventBus
var _data: DataStore
var _hp: float
var _pos: Vector2
var _was_at: Vector2
var _unseen: int = 0
var _in: bool = false
var _through: PackedStringArray = []
var _still: int = 0
var _still_most: int = 0
var _still_at: String = ""


func play(seed_value: int) -> PackedStringArray:
	var told: int = _told_leaps(seed_value)
	var tries: Dictionary[StringName, int] = _duel(seed_value)
	var leaps: int = 0
	for id: StringName in LEAPS:
		leaps += tries.get(id, 0)
	_judge(seed_value, told, leaps)
	return faults


## The occasion made on purpose: on a block bare but for ROW, Rivet stands behind a car, Torque
## before it, and he is told to leap at him, each leap at each car. How many went through.
func _told_leaps(seed_value: int) -> int:
	var session: GauntletSession = _open(seed_value, ROW, true)
	_mount(session)
	for i: int in ROW.size() * LEAPS.size() * LEAP_TICKS:
		@warning_ignore("integer_division")
		var n: int = i / LEAP_TICKS
		var at: int = i % LEAP_TICKS
		if at <= LOOK_TICKS:  # he sees where he stands before he is told
			_stage.arena.rivet.pos = ROW[n % ROW.size()] + ASIDE
			_fight.body.pos = ROW[n % ROW.size()] - ASIDE
			_pos = _fight.body.pos
		if at == LOOK_TICKS:
			@warning_ignore("integer_division")
			var id: StringName = LEAPS[n / ROW.size()]
			_fight.cut_short()
			_fight.begin(_fight.spec.attacks[id], _stage.arena.rivet.pos)
		_step(session, i)
	_close(session)
	return _through.size()


func _duel(seed_value: int) -> Dictionary[StringName, int]:
	var session: GauntletSession = _open(seed_value, CARS, false)
	for at: Vector2 in PLANTERS:
		var prop: ArenaStation.Prop = ArenaStation.Prop.new()
		prop.kind = "cover_low"
		prop.at = Vector2(session.street.current().start_x, 0.0) + at
		prop.size = PLANTER_M
		session.street.current().station.props.append(prop)
	session.street.rebuild(_stage)
	_mount(session)
	session.world.loop().set_input(BossBot.new(_stage, session.actions))
	for i: int in TICKS:
		_step(session, i)
		_idle(i)
	var tries: Dictionary[StringName, int] = _hook.tries
	_unseen = _fight.moves.solids().size()
	_close(session)
	return tries


func _step(session: GauntletSession, tick: int) -> void:
	var rivet: Fighter = _stage.arena.rivet
	rivet.hp = rivet.max_hp  # neither falls: the watch is over his feet
	_fight.body.hp = _hp
	session.step()
	_cross(tick)
	_was_at = _pos
	_pos = _fight.body.pos


func _open(seed_value: int, cars: Array[Vector2], bare: bool) -> GauntletSession:
	_bus = EventBus.new()
	_data = DataStore.new()
	var run: GauntletRun = GauntletRun.new()
	run.seed = seed_value
	var s: GauntletSession = GauntletSession.open_street(_bus, _data, run, InputSource.new())
	_stage = s.stage
	if bare:
		s.street.current().station.props.clear()
		_stage.vehicles.cars.clear()
	for at: Vector2 in cars:
		@warning_ignore("return_value_discarded")
		s.cars._park(s.street.current(), {"at": [at.x, at.y], "kind": "sedan"})
	s.street.rebuild(_stage)
	return s


func _mount(s: GauntletSession) -> void:
	_hook = GauntletBoss.new().mount(_stage, s.world.context().rng, &"torque")
	_fight = _hook.fight
	_fight.start(1)
	if MendWatch.broken("leaps"):  # the leaps unlooked at, on a street without his lot's cars
		(_fight.moves as TorqueMoves).way.on = false
	_hp = _fight.body.hp
	_pos = _fight.body.pos
	_in = false


func _close(s: GauntletSession) -> void:
	s.close()
	_bus.free()
	_data.free()


## His step of this tick against every solid one can see; one way through counts once.
func _cross(tick: int) -> void:
	var hit: String = ""
	for box: Rect2 in _stage.walls.boxes:
		var core: Rect2 = box.grow(-IN_M)
		if box in _fight.moves.solids() or not core.has_area():
			continue
		if ArenaWalls._crosses(core, _pos, _fight.body.pos):
			var what: String = "a parked car" if SquadCarBoxes.is_car(box) else "a prop"
			var how: String = String(_fight.attack.id) if _fight.attack != null else "his walk"
			hit = "%s at %s in %s, tick %d" % [what, box.get_center().snappedf(0.1), how, tick]
			break
	if hit != "" and not _in:
		@warning_ignore("return_value_discarded")
		_through.append(hit)
	_in = hit != ""


func _idle(tick: int) -> void:
	if MendWatch.broken("idle"):
		_fight.dazed = 2
	var at: Vector2 = _fight.body.pos
	var still: bool = at.distance_to(_was_at) < STILL_MPS * SimClock.TICK_DT
	_still = _still + 1 if still and _fight.state == BossFight.State.IDLE else 0
	if _still > _still_most:
		_still_most = _still
		_still_at = "at %s, tick %d" % [at.snappedf(0.1), tick]


func _judge(seed_value: int, told: int, leaps: int) -> void:
	var walls: int = _through.size() - told
	var said: Array = [seed_value, told, leaps, walls, _unseen, _still_most, _still_at]
	Log.info(
		"torque_duel",
		"seed %d: told: %d through; duel: %d leaps, %d through, %d undrawn, still for %d %s" % said
	)
	if not _through.is_empty():
		_fault("torque-walls: Torque went %d times through %s" % [_through.size(), _through[0]])
	if _unseen > 0:
		_fault("torque-walls: %d solid cars stand on the street that nobody draws" % _unseen)
	if _still_most > IDLE:
		_fault("idle: Torque stood still for %d ticks %s" % [_still_most, _still_at])
	if leaps < FEWEST_LEAPS and not MendWatch.broken("idle"):
		_fault("nothing seen: Torque leapt only %d times" % leaps)


func _fault(what: String) -> void:
	@warning_ignore("return_value_discarded")
	faults.append(what)
