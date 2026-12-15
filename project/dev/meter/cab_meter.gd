class_name CabMeter
extends WorldSystem
## One attempt on the westbound route. Read the actual seat, wreck and fight state after
## RoamStage. The phones are drop points only. No job router, economy or profile calls.

enum Result { LIVE, BANKED, SALVAGED, EXPIRED, DOWN, ABANDONED }

var origin: Vector2
var first: Vector2
var second: Vector2
var first_points: int
var second_points: int
var gate_m: float
var traffic: int
var drop_m: float
var bank_ticks: int
var salvage_ticks: int
var left: int
var cab: VehicleBody
var stage: RoamStage
var result: Result = Result.LIVE
var fare: int = 0
var score: int = 0
var reached: bool = false
var doubled: bool = false
var loose: bool = false
var depositing: int = 0
var drive: int = 0
var walk: int = 0
var decide: int = 0


func _init() -> void:
	var t: DataTable = DataTable.open("res://data/tables/meter.json", "gtai.meter/1")
	origin = t.vec(t.raw, "origin")
	first = t.vec(t.raw, "first")
	second = t.vec(t.raw, "second")
	first_points = t.integer(t.raw, "first_points")
	second_points = t.integer(t.raw, "second_points")
	gate_m = t.num(t.raw, "gate_m")
	traffic = t.integer(t.raw, "traffic")
	drop_m = t.num(t.raw, "drop_m")
	bank_ticks = t.integer(t.raw, "bank_ticks")
	salvage_ticks = t.integer(t.raw, "salvage_ticks")
	left = t.integer(t.raw, "deadline_ticks")
	assert(t.ok(), str(t.errors()))


func setup(_ctx: WorldContext) -> void:
	assert(stage != null and cab != null)


func stop() -> Vector2:
	return second if doubled else first


func target() -> Vector2:
	if not loose and not reached and stage.service.driving == null:
		return cab.pos
	return stop()


func step(_tick: int, _input: TickInput) -> void:
	var r: Fighter = stage.arena.rivet
	advance(stage.service.driving, r.pos, r.alive() and stage.deaths == 0)


func advance(seat: VehicleBody, at: Vector2, alive: bool) -> void:
	if result != Result.LIVE:
		return
	if not alive:
		result = Result.DOWN
		return
	if seat != null and seat != cab:
		result = Result.ABANDONED
		return
	if not loose and cab.state == VehicleBody.State.WRECK:
		loose = true
		left = mini(left, salvage_ticks)
	if seat == cab:
		_ride()
		depositing = 0
	else:
		walk += 1
		var near: bool = at.distance_to(stop()) <= drop_m
		depositing = depositing + 1 if near and (reached or loose) and fare > 0 else 0
		if depositing >= bank_ticks:
			result = Result.SALVAGED if loose else Result.BANKED
			score = fare
	left -= 1
	if left <= 0 and result == Result.LIVE:
		result = Result.EXPIRED


func _ride() -> void:
	if loose:
		return
	if reached and not doubled and cab.pos.x < first.x - gate_m:
		doubled = true
		reached = false
	var distance: float = cab.pos.distance_to(stop())
	if distance <= gate_m:
		reached = true
	if reached and not doubled and distance <= gate_m:
		decide += 1
	else:
		drive += 1
	# Progress is high-water distance closed on this leg. Circling never farms points.
	var start: float = first.x if doubled else origin.x
	var progress: float = 1.0 - (distance - gate_m) / (start - stop().x - gate_m)
	var low: int = first_points if doubled else 0
	var high: int = second_points if doubled else first_points
	fare = maxi(fare, floori(lerpf(low, high, clampf(progress, 0.0, 1.0))))


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(cab.id)
	out.put_8(result)
	out.put_8(int(reached))
	out.put_8(int(doubled))
	out.put_8(int(loose))
	for value: int in [left, fare, score, depositing, drive, walk, decide]:
		out.put_32(value)
