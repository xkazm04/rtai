class_name KingCars
extends ArenaHook
## n45 (--king-cars-n45): King's throne-car meets a parked car like a car. Before, it drove into one
## and stood in it. Now the lighter car is knocked out of his way by the rules every rammed car has
## (VehicleDamage's impulse, the turn of an off-centre hit, the slide on its tyres). It stops at the
## planters and at the edge of the floor; where it can go no further he stops at it. It is dented as
## by any ram but never wrecked by him: Dent seizes these cars. It hurts nobody.
## Added after BossHook, so it sees where he drove this tick. Off: it does not exist.

const FLAG: String = "--king-cars-n45"
## The throne-car's weight: near three sedans, so a ram throws one ahead of him.
const MASS_KG: float = 4000.0
## He never drives this far in a tick: a longer step is a placement, not a blow.
const STEP_M: float = 1.0
const SKIN_M: float = 0.005
const BOUNCE: float = VehicleContacts.WALL_E
## Off him for this long, a car he meets again takes a new blow; sooner, he is only pushing it.
const APART_TICKS: int = 12

var boss: BossHook = null
var _ram: VehicleBody = null
## His car's frame when the last tick ended; no frame yet (or he is on foot): _seen is false.
var _was: Transform2D = Transform2D()
var _seen: bool = false
## Car id -> the last tick he touched it.
var _touched: Dictionary[int, int] = {}
## Telemetry: blows that moved a car, and the ticks a car that could not move stopped him.
var _hits: int = 0
var _stops: int = 0


## For King with the switch on: his cars' hook at the end of the stage's hooks.
static func enrol(stage: ArenaStage, hook: BossHook) -> void:
	if not LaunchArgs.on(FLAG) or not hook.fight.moves is KingMoves:
		return
	var cars: KingCars = KingCars.new()
	cars.boss = hook
	stage.hooks.append(cars)


func _init() -> void:
	var p: VehicleProfile = VehicleProfile.new()
	p.mass = MASS_KG
	_ram = VehicleBody.new(0, p, Vector2.ZERO, Vector2.RIGHT)


func step(stage: ArenaStage, _tick: int) -> void:
	var f: BossFight = boss.fight
	if stage.vehicles == null or f == null:
		return
	var riding: bool = (f.moves as KingMoves).car_at == Vector2.INF
	var ghosts: GhostPilot = stage.pilot.ghosts if stage.pilot != null else null
	for b: VehicleBody in stage.vehicles.cars:
		if not boss.bounds.has_point(b.pos) or _dents(ghosts, b):
			continue
		if b.speed() > 0.0:
			_settle(stage.walls, b)
		if riding and f.state != BossFight.State.DEFEATED:
			_meet(stage, f, b)
	_was = frame(f)
	_seen = riding


## His car as it stands: the way it points, not the way he looks or aims.
static func frame(f: BossFight) -> Transform2D:
	var km: KingMoves = f.moves as KingMoves
	var nose: Vector2 = km.drive.heading if km.drive.on() else f.body.facing
	if km.stall_facing != Vector2.INF:
		nose = km.stall_facing
	return KingHull.pose(f.body.pos, nose)


## Dent holds it, throws it or rides it: his powers have their own rules for it.
static func _dents(ghosts: GhostPilot, b: VehicleBody) -> bool:
	if ghosts != null and (b == ghosts.dent.car or b == ghosts.deploy.dump.fling.car):
		return true
	return not VehicleCover.covers(b)


func _meet(stage: ArenaStage, f: BossFight, b: VehicleBody) -> void:
	var king: Transform2D = frame(f)
	var way: Vector2 = KingHull.out_of(king, KingHull.CAR, _pose(b), KingHull.PARKED)
	if way == Vector2.ZERO:
		return
	var fresh: bool = f.now() - _touched.get(b.id, -APART_TICKS) >= APART_TICKS
	_touched[b.id] = f.now()
	_strike(stage.vehicles.rules if fresh else null, king, b, way.normalized())
	b.pos += way + way.normalized() * SKIN_M
	_settle(stage.walls, b)
	way = KingHull.out_of(_pose(b), KingHull.PARKED, king, KingHull.CAR)
	if way == Vector2.ZERO:
		return
	_stops += 1  # it is against a planter or the kerb: now he is the one who stops
	b.vel = Vector2.ZERO
	b.spin = 0.0
	f.body.pos += way
	(f.moves as KingMoves).drive.halt()


## The blow along `n` (from him to the car) at the point of his hull that touched it: his speed
## there, so the end of a turning car strikes too. `rules` null: he pushes it, no blow. It gets his
## speed; nothing turns or dents it.
func _strike(rules: VehicleDamage, king: Transform2D, b: VehicleBody, n: Vector2) -> void:
	var near: Vector2 = king.affine_inverse() * b.pos
	near = near.clamp(-KingHull.CAR, KingHull.CAR)
	var at: Vector2 = king * near
	var moved: Vector2 = at - _was * near if _seen else Vector2.ZERO
	_ram.vel = moved / SimClock.TICK_DT if moved.length() < STEP_M else Vector2.ZERO
	if rules == null:
		b.vel += n * maxf((_ram.vel - b.vel).dot(n), 0.0)
		return
	var dv: float = rules.collide(_ram, b.vel, b.profile.mass, n, b).y
	if dv <= 0.0:
		return
	_hits += 1
	var lever: float = (at - b.pos).dot(b.head)
	b.kick(clampf(lever, -KingHull.PARKED.x, KingHull.PARKED.x), -n, dv)
	if b.hp_lost + rules.damage_for(dv, true) < rules.hp:
		@warning_ignore("return_value_discarded")
		rules.hurt(b, dv, true)


## A pushed car out of the planters and back inside the floor's edge, with a car's bounce.
func _settle(walls: ArenaWalls, b: VehicleBody) -> void:
	for box: Rect2 in walls.boxes:
		if box.get_center().distance_squared_to(b.pos) < 64.0:
			_out(b, KingHull.out_of_box(box, _pose(b), KingHull.PARKED))
	var reach: Vector2 = KingHull.PARKED.x * b.head.abs()
	reach += KingHull.PARKED.y * b.head.orthogonal().abs()
	var inner: Rect2 = Rect2(boss.bounds.position + reach, boss.bounds.size - reach * 2.0)
	_out(b, b.pos.clamp(inner.position, inner.end) - b.pos)


static func _out(b: VehicleBody, way: Vector2) -> void:
	if way == Vector2.ZERO:
		return
	b.pos += way
	var n: Vector2 = way.normalized()
	b.vel -= n * minf(b.vel.dot(n), 0.0) * (1.0 + BOUNCE)


static func _pose(b: VehicleBody) -> Transform2D:
	return KingHull.pose(b.pos, b.head)


func telemetry() -> Dictionary:
	return {"king_car_hits": _hits, "king_car_stops": _stops}


func write_state(out: StreamPeerBuffer) -> void:
	for v: Vector2 in [_was.x, _was.origin] as Array[Vector2]:
		out.put_float(v.x)
		out.put_float(v.y)
	out.put_32(_hits)
	out.put_32(_stops)
	for id: int in _touched:
		out.put_32(id)
		out.put_32(_touched[id])
