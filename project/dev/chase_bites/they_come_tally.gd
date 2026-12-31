class_name TheyComeTally
extends RefCounted
## The AFTER_S seconds after Rivet lost, left or was pulled out of his car, as n45 they-come counts
## them (dev, TheyComeProbe): when an officer is within NEAR_M, when the fight on foot opens, the
## longest time in which no officer and no hunting car within FAR_M comes nearer, the hunting cars
## that stand and why, the police cars that drive past him, police cars in each other and in walls,
## and what it costs him. It ends early when he goes down (he wakes elsewhere, the heat is off) or
## the wanted level is gone.

const AFTER_S: float = 40.0
const NEAR_M: float = 15.0
const FAR_M: float = 60.0
const NEARER_M: float = 0.02  ## a tick: 1.2 m/s, more than a stroll that happens to come his way
const PASS_M: float = 12.0
const PASS_MPS: float = 3.0
const STANDS_MPS: float = 0.3

var how: String = ""
var level: int = 0
var ticks: int = 0
var near_at: int = -1
var fight_at: int = -1
var end: String = "over"
var hp_lost: float = 0.0
var hits: int = 0
var pairs: int = 0
var pair_ticks: int = 0
var who: Array[Array] = []  ## from which tick, and the two cars (under 0: the street's)
var wall_ticks: int = 0
var walls: Dictionary[int, int] = {}  ## car id -> ticks (under 0: a street car's slot)
var idle: int = 0
var most_officers: int = 0
var ways: PackedStringArray = []
## Hunting car id -> {ticks it stood, how far off, why}; passers: slot -> the nearest it came.
var stood: Dictionary[int, Dictionary] = {}
var passers: Dictionary[int, float] = {}
var at_first: Array[Array] = []  ## the hunting cars as he got out: how far off, how fast
var _idle: int = 0
var _was: Dictionary[int, float] = {}
var _hp: float = 0.0
var _deaths: int = 0
var _in: Dictionary[Vector2i, bool] = {}


func begin(chase: CarChase, p_how: String) -> void:
	how = p_how
	var stage: RoamStage = chase.world._roam.stage
	_hp = stage.arena.rivet.hp
	_deaths = stage.deaths
	level = chase._heat.meter.level
	var pu: VehiclePursuit = chase.cars.night.pursuit
	for id: int in pu.cars:
		var b: VehicleBody = VehiclePursuit.body(chase.cars, id)
		if b != null:
			var off: float = b.pos.distance_to(stage.arena.rivet.pos)
			at_first.append([id, snappedf(off, 0.1), snappedf(b.speed(), 0.1)])


## One tick; false when it is over.
func see(chase: CarChase) -> bool:
	ticks += 1
	var stage: RoamStage = chase.world._roam.stage
	var him: Fighter = stage.arena.rivet
	if him.hp < _hp:
		hp_lost += _hp - him.hp
		hits += 1
	_hp = him.hp
	if stage.deaths > _deaths or not him.alive():
		end = "down"
		return false
	if chase._heat.meter.level < 1:
		end = "heat off"
		return false
	var at: Vector2 = him.pos
	var now: Dictionary[int, float] = _officers(chase, stage, at)
	most_officers = maxi(most_officers, now.size())
	if fight_at < 0 and stage.pocket.open:
		fight_at = ticks
	for id: int in now:
		if near_at < 0 and now[id] <= NEAR_M:
			near_at = ticks
	_hunters(chase, at, now)
	_note_idle(now)
	_cars(chase.cars, at)
	return ticks < roundi(AFTER_S * SimClock.TICK_RATE)


func to_dict() -> Dictionary:
	return {
		"how": how,
		"level": level,
		"end": end,
		"s": _s(ticks),
		"near_s": _s(near_at),
		"fight_s": _s(fight_at),
		"idle_s": _s(idle),
		"hp_lost": snappedf(hp_lost, 0.1),
		"hits": hits,
		"officers": most_officers,
		"at_first": at_first,
		"stood": stood.values(),
		"passers": passers.values(),
		"pairs": pairs,
		"who": who,
		"pair_s": _s(pair_ticks),
		"wall_s": _s(wall_ticks),
		"walls": walls,
	}


static func _s(t: int) -> float:
	return snappedf(t / 60.0, 0.1) if t >= 0 else -1.0


## Every living officer on foot, in the street or in the fight: how far off he is.
func _officers(chase: CarChase, stage: RoamStage, at: Vector2) -> Dictionary[int, float]:
	var out: Dictionary[int, float] = {}
	var snap: PackedFloat64Array = chase.city.sim.snapshot()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		var d: float = Vector2(snap[r + 4], snap[r + 5]).distance_to(at)
		if int(snap[r + 1]) == SimConst.K_COP and int(snap[r + 2]) != SimConst.M_DEAD:
			if d <= FAR_M:
				out[int(snap[r])] = d
		elif int(snap[r + 1]) == SimConst.K_PCAR and snap[r + 8] > PASS_MPS and d <= PASS_M:
			var slot: int = int(snap[r])
			var nearest: float = passers.get(slot, INF)
			passers[slot] = snappedf(minf(nearest, d), 0.1)
	for h: Fighter in stage.arena.hostiles:
		if h.alive():
			out[10000 + h.id] = h.pos.distance_to(at)
	return out


func _hunters(chase: CarChase, at: Vector2, now: Dictionary[int, float]) -> void:
	var pu: VehiclePursuit = chase.cars.night.pursuit
	for id: int in pu.cars:
		var b: VehicleBody = VehiclePursuit.body(chase.cars, id)
		if b == null:
			continue
		var d: float = b.pos.distance_to(at)
		now[-id] = d
		if b.speed() < STANDS_MPS:
			var row: Dictionary = stood.get_or_add(
				id, {"id": id, "stalled": 0, "far": 0, "near": 0}
			)
			row["off"] = snappedf(d, 0.1)
			var why: String = "far" if d > VehiclePursuitCrew.FOOT_M else "near"
			why = "stalled" if pu.stalled(id) else why
			row[why] += 1


## Nobody comes nearer, and nobody is there.
func _note_idle(now: Dictionary[int, float]) -> void:
	var comes: bool = false
	for id: int in now:
		var there: bool = id > 0 and now[id] <= NEAR_M
		var before: float = _was.get(id, -INF)
		var nearer: bool = before - now[id] >= NEARER_M
		comes = comes or there or (nearer and now[id] <= FAR_M)
	_was = now
	_idle = 0 if comes else _idle + 1
	idle = maxi(idle, _idle)


## Police cars in each other and in solid ground, as ChaseBitesTally counts them.
func _cars(svc: VehicleService, at: Vector2) -> void:
	var police: Array[VehicleBody] = []
	for b: VehicleBody in svc.cars:
		if b.art == VehiclePursuit.ART:
			police.append(b)
	var recs: PackedFloat64Array = svc.world.cars_near(at, FAR_M)
	for r: int in range(0, recs.size(), VehicleWorld.CAR_STRIDE):
		if recs[r + 1] > 0.5:
			var head: Vector2 = Vector2(recs[r + 4], recs[r + 5])
			var place: Vector2 = Vector2(recs[r + 2], recs[r + 3])
			police.append(VehicleBody.new(-1 - int(recs[r]), svc.profiles[&"sedan"], place, head))
	var now: Dictionary[Vector2i, bool] = {}
	for i: int in police.size():
		var a: VehicleBody = police[i]
		var side: Vector2 = Vector2(-a.head.y, a.head.x) * 0.5
		for q: Vector2 in [a.pos + a.head * 1.7, a.pos - a.head * 1.7, a.pos + side, a.pos - side]:
			if svc.world.solid(q.x, q.y):
				wall_ticks += 1
				var held: int = walls.get(a.id, 0)
				walls[a.id] = held + 1
				break
		for j: int in range(i + 1, police.size()):
			if CruiserLooseTally.inside(a, police[j]):
				now[Vector2i(a.id, police[j].id)] = true
	for key: Vector2i in now:
		pairs += 0 if _in.has(key) else 1
		if not _in.has(key):
			who.append([ticks, key.x, key.y])
	pair_ticks += now.size()
	_in = now
