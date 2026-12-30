class_name TorqueWay
extends RefCounted
## --torque-walls-n45: Torque's two leaps (the wall-kick, the spin's dart) are looked at before the
## tell. A kick starts at a solid he can run to and comes down on free floor he can reach in a
## straight line; a spin's dart stops short of what stands in it. With no such way the row is shut:
## the picker rolls among the others that tick. While the tell tracks, the landing follows Rivet
## over free spots only, and once planted nothing here moves it.

const FLAG: String = "--torque-walls-n45"
## A kick that comes down nearer than this to its wall is a step, not a leap.
const LEAP_LEAST_M: float = 2.0
const SHORTER: int = 8

var tuning: TorqueTuning
## The kick-off point and the landing found on tick `_seen` (INF: none).
var kick: Vector2 = Vector2.INF
var land: Vector2 = Vector2.INF
## Telemetry: the ticks a kick was asked for, those without a landing, those without a wall.
var asked: int = 0
var no_floor: int = 0
var no_wall: int = 0
## The switch. Off: every question is answered as without this class, and nothing is hashed.
var on: bool = LaunchArgs.on(FLAG)
var _shut: Dictionary[StringName, bool] = {}
var _seen: int = -1


func _init(p_tuning: TorqueTuning) -> void:
	tuning = p_tuning


## Between blows, before the picker: which of the leaps has a way from where he stands now.
func look(f: BossFight) -> void:
	_shut.clear()
	if _walls(f) == null:
		return
	var rivet: Vector2 = f.body.pos + f.brain.seen.rel
	if _due(f, TorqueMoves.SPIN):
		var short: Vector2 = f.brain.seen.rel.limit_length(tuning.spin_short_m)
		var spot: Vector2 = _dart(f, rivet - short, rivet)
		_shut[TorqueMoves.SPIN] = not _strikes(f, TorqueMoves.SPIN, spot, rivet)
	if _due(f, TorqueMoves.WALL_KICK) and f.t >= BossPicker.gap(f):
		_find(f, rivet)
		_shut[TorqueMoves.WALL_KICK] = kick == Vector2.INF
		asked += 1
		no_wall += 1 if kick == Vector2.INF else 0


func shut(id: StringName) -> bool:
	return _shut.get(id, false)


func open_rows(rows: Array[StringName]) -> Array[StringName]:
	return rows.filter(func(id: StringName) -> bool: return not shut(id))


## The kick's tell begins: its kick-off point. With no way after all the tell is dropped, and he
## does something else. Off: the nearest car of `lot`, or INF (a plain leap).
func begin_kick(f: BossFight, lot: TorqueLot) -> Vector2:
	if _walls(f) == null:
		return lot.car_point(f.body.pos, f.body.radius_m, tuning)
	if _seen != f.now():
		_find(f, f.origin)
	if kick != Vector2.INF:
		f.origin = land
	else:
		@warning_ignore("return_value_discarded")
		f.daze(0)
	return kick


## The kick's run-up: the tell's first share takes him `from` - `kick_at`; the fight's own hop
## takes him from there to the ring afterwards.
func run_up(f: BossFight, from: Vector2, kick_at: Vector2) -> void:
	if f.state != BossFight.State.WINDUP or f.attack.id != TorqueMoves.WALL_KICK:
		return
	var dart: int = _dart_ticks(f)
	if kick_at != Vector2.INF and f.t <= dart:
		f.body.pos = from.lerp(kick_at, float(f.t) / float(dart))


## A tracking tick of a leap's tell: the landing the fight's own aim asked for, on free floor.
func follow(f: BossFight, kick_at: Vector2) -> void:
	if _walls(f) == null:
		return
	var rivet: Vector2 = f.body.pos + f.brain.seen.rel
	if f.attack.id == TorqueMoves.SPIN:
		f.origin = _dart(f, f.origin, rivet)
	elif f.attack.id == TorqueMoves.WALL_KICK and kick_at != Vector2.INF:
		var spot: Vector2 = _landing(f, kick_at, TorqueGround.landings(f, f.origin))
		land = spot if spot != Vector2.INF else land  # he plants on the last free spot
		f.origin = land


## Before he plants: a kick whose run-up is no longer clear, or (on the last tracking tick) a spin
## whose ring can no longer reach Rivet. True = drop the tell.
func lost(f: BossFight) -> bool:
	if _walls(f) == null:
		return false
	if f.attack.id == TorqueMoves.WALL_KICK:  # a car came into the run-up (Dent let go of one)
		return kick != Vector2.INF and f.t < _dart_ticks(f) and not _open_run(f)
	if f.attack.id != TorqueMoves.SPIN or f.tell_left() != f.attack.lock:
		return false
	return not _strikes(f, TorqueMoves.SPIN, f.origin, f.body.pos + f.brain.seen.rel)


## The ticks a kick was asked for, those with no wall for it, those with no floor to land on.
func telemetry() -> Array[int]:
	return [asked, no_wall, no_floor]


func write_state(out: StreamPeerBuffer) -> void:
	if not on:
		return
	for p: Vector2 in [kick, land]:
		out.put_float(p.x)
		out.put_float(p.y)


## The shortest run-up to a solid with a clear leap from it to a landing beside `want`.
func _find(f: BossFight, want: Vector2) -> void:
	_seen = f.now()
	kick = Vector2.INF
	land = Vector2.INF
	var spots: Array[Vector2] = TorqueGround.landings(f, want)
	if spots.is_empty():
		no_floor += 1
		return
	for at: Vector2 in TorqueGround.kick_points(f, want, tuning):
		if not TorqueGround.clear(f, f.body.pos, at):
			continue
		var spot: Vector2 = _landing(f, at, spots)
		if spot != Vector2.INF:
			kick = at
			land = spot
			return


func _landing(f: BossFight, from: Vector2, spots: Array[Vector2]) -> Vector2:
	for at: Vector2 in spots:
		var m: float = from.distance_to(at)
		if m >= LEAP_LEAST_M and m <= f.spec.attacks[TorqueMoves.WALL_KICK].leap_m:
			if TorqueGround.clear(f, from, at):
				return at
	return Vector2.INF


## Where the spin's dart at `want` ends: there, on a free spot beside it that keeps `rivet` in the
## ring, or as far along the line as it is clear.
func _dart(f: BossFight, want: Vector2, rivet: Vector2) -> Vector2:
	var from: Vector2 = f.body.pos
	if TorqueGround.room(f, want) and TorqueGround.clear(f, from, want):
		return want
	var leap: float = f.spec.attacks[TorqueMoves.SPIN].leap_m
	for at: Vector2 in TorqueGround.landings(f, want):
		if from.distance_to(at) <= leap and _strikes(f, TorqueMoves.SPIN, at, rivet):
			if TorqueGround.clear(f, from, at):
				return at
	for i: int in range(SHORTER - 1, 0, -1):
		var at: Vector2 = from.lerp(want, float(i) / SHORTER)
		if TorqueGround.room(f, at) and TorqueGround.clear(f, from, at):
			return at
	return from


## The blow's ring about `at` holds a Rivet at `rivet`, and nothing solid stands between.
func _strikes(f: BossFight, id: StringName, at: Vector2, rivet: Vector2) -> bool:
	var reach: float = f.spec.attacks[id].radius_m + f.track.target_r
	return at.distance_to(rivet) <= reach and not _walls(f).blocks(at, rivet)


func _due(f: BossFight, id: StringName) -> bool:
	var a: BossAttack = f.spec.attacks.get(id)
	var has_row: bool = id in f.spec.phases[f.phase].attacks
	return has_row and a.fits(f.brain.seen.dist) and f.now() >= f.ready_at.get(id, 0)


func _open_run(f: BossFight) -> bool:
	return TorqueGround.clear(f, f.body.pos, kick)


func _dart_ticks(f: BossFight) -> int:
	return maxi(roundi(float(f.attack.windup) * tuning.kick_share), 1)


## The walls he knows of; null with the switch off.
func _walls(f: BossFight) -> ArenaWalls:
	return TorqueGround.walls_of(f) if on else null
