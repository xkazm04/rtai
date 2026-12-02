extends Node
## wk 04 AI-12: a headless crowd-memory probe (the before for AI-13 --crowd-fear). The arena's city
## fight as scenario_city_scare runs it (ArenaSession on_city, CROWD people, the range bot) for
## FIGHT_S, then the bot stops and the street runs AFTER_S more. Bangs are read as CityScare reads
## them: every new round's muzzle (arena.shots). Written (gtai.crowd-fear/1, no wall clock):
## - near_after: live pedestrians within NEAR_M of where the fight ended, AFTER_S later;
## - flights: flee spells that ended; reentries: of those, how many walked back within BANG_M of a
##   bang of the REENTRY_S before the flight ended, within REENTRY_S after it ended.
## Usage: godot --headless --path project res://dev/sim/crowd_fear_probe.tscn -- --out=<abs .json>
##   [--seed=1]

const KNOWN_FLAGS: PackedStringArray = ["--out", "--seed"]
const SCHEMA: String = "gtai.crowd-fear/1"
const CROWD: int = 420
const FIGHT_S: int = 20
const AFTER_S: int = 10
const NEAR_M: float = 20.0
const BANG_M: float = 9.0
const REENTRY_S: int = 10

var _out: String = ""
var _seed: int = 1
var _bangs: Array[Vector3] = []  # x, y, tick
var _mode: Dictionary[int, int] = {}
var _watch: Dictionary[int, Array] = {}  # slot -> [ended tick, bang points]
var _flights: int = 0
var _reentries: int = 0
var _seen_shots: Dictionary[Shot, bool] = {}


func _ready() -> void:
	var a: ArenaArgs = ArenaArgs.parse()
	for flag: String in a.values:
		if not KNOWN_FLAGS.has(flag):
			printerr("crowd_fear_probe: unknown argument %s" % flag)
			get_tree().quit(2)
			return
	_out = a.text("--out")
	_seed = int(a.number("--seed", 1.0))
	if not _out.is_absolute_path():
		printerr("crowd_fear_probe: needs --out=<abs .json>")
		get_tree().quit(2)
		return
	_run.call_deferred()


func _run() -> void:
	var s: ArenaSession = ArenaSession.open(Events, Data, _seed, null, true)
	s.city.spawner.targets = CityTargets.street(CROWD, 0, 0)
	s.world.loop().set_input(ArenaRangeBot.new(s.stage, s.actions))
	var centre: Vector2 = Vector2.ZERO
	while s.tick() < (FIGHT_S + AFTER_S) * SimClock.TICK_RATE:
		if s.tick() == FIGHT_S * SimClock.TICK_RATE:
			centre = s.stage.arena.rivet.pos
			s.world.loop().set_input(InputSource.new())
		s.step()
		_bangs_of(s.stage.arena, s.tick())
		_peds(s.city.sim.snapshot(), s.tick())
	var out: Dictionary = {
		"schema": SCHEMA,
		"seed": _seed,
		"bangs": _bangs.size(),
		"near_after": _near(s.city.sim.snapshot(), centre),
		"flights": _flights,
		"reentries": _reentries,
	}
	s.world.free()
	var f: FileAccess = FileAccess.open(_out, FileAccess.WRITE)
	var ok: bool = f != null and f.store_string(JSON.stringify(out, " ", false) + "\n")
	get_tree().quit(0 if ok else 1)


func _bangs_of(arena: CombatArena, tick: int) -> void:
	var now: Dictionary[Shot, bool] = {}
	for shot: Shot in arena.shots:
		now[shot] = true
		if not _seen_shots.has(shot):
			var at: Vector2 = shot.origin if shot.origin != Vector2.ZERO else shot.pos
			_bangs.append(Vector3(at.x, at.y, tick))
	_seen_shots = now


func _peds(snap: PackedFloat64Array, tick: int) -> void:
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[k + 1]) != SimConst.K_PED:
			continue
		var slot: int = int(snap[k])
		var mode: int = int(snap[k + 2])
		var p: Vector2 = Vector2(snap[k + 4], snap[k + 5])
		if _mode.get(slot, -1) == SimConst.M_FLEE and mode == SimConst.M_WALK:
			_flights += 1
			_watch[slot] = [tick, _recent(tick)]
		_mode[slot] = mode
		if _watch.has(slot):
			_check(slot, p, tick)


func _recent(tick: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for b: Vector3 in _bangs:
		if tick - int(b.z) <= REENTRY_S * SimClock.TICK_RATE:
			@warning_ignore("return_value_discarded")
			out.append(Vector2(b.x, b.y))
	return out


func _check(slot: int, p: Vector2, tick: int) -> void:
	var w: Array = _watch[slot]
	var ended: int = w[0]
	if tick - ended > REENTRY_S * SimClock.TICK_RATE:
		@warning_ignore("return_value_discarded")
		_watch.erase(slot)
		return
	var points: PackedVector2Array = w[1]
	for b: Vector2 in points:
		if p.distance_to(b) < BANG_M:
			_reentries += 1
			@warning_ignore("return_value_discarded")
			_watch.erase(slot)
			return


func _near(snap: PackedFloat64Array, centre: Vector2) -> int:
	var n: int = 0
	for k: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[k] >= SimConst.SNAP_PROJ_BASE:
			break
		var live_ped: bool = (
			int(snap[k + 1]) == SimConst.K_PED and int(snap[k + 2]) != SimConst.M_DEAD
		)
		if live_ped and Vector2(snap[k + 4], snap[k + 5]).distance_to(centre) < NEAR_M:
			n += 1
	return n
