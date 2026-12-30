class_name BlockSteps
extends RefCounted
## n45 (--block-men-n45, sim): where an officer at a roadblock steps next, by order of BlockMen:
## out of the way of Rivet's car, or after it. Sums, products and a root; no state.

## Rivet's car: half its length, and the room an officer wants between its middle line and him.
const CAR_L: float = 2.3
const CLEAR_M: float = 1.7
const STEP_M: float = 0.3
const DANGER_MPS: float = 3.0
const DANGER_S: float = 0.9
## Past them, he is run after while he is this near; an officer runs a metre an order.
const AFTER_M: Vector2 = Vector2(7.0, 30.0)
const FIRE_M: float = 20.0
const STRIDE_M: float = 1.0
## A parked cruiser with a body's room round it.
const CRUISER: Vector2 = Vector2(2.8, 1.4)


## Where the man at who[0] leaps so that a car at who[1], driving at who[2] (m/s), does not run him
## over: on along who[3] when he is leaping already, else to its nearer side, or across its way when
## there is time; INF when it does not come at him or there is no room.
static func way_out(sim: CitySimBackend, snap: PackedFloat64Array, who: Array[Vector2]) -> Vector2:
	var v: float = who[2].length()
	if v < DANGER_MPS:
		return Vector2.INF
	var dir: Vector2 = who[2] / v
	var rel: Vector2 = who[0] - who[1]
	var along: float = rel.dot(dir)
	var across: float = rel.dot(dir.orthogonal())
	if along < -CAR_L or along > CAR_L + v * DANGER_S or absf(across) >= CLEAR_M:
		return Vector2.INF
	var near: float = 1.0 if across >= 0.0 else -1.0
	var on_along: float = who[3].dot(dir.orthogonal())
	near = signf(on_along) if on_along != 0.0 else near
	for side: float in [near, -near]:
		var far: float = absf(side * (CLEAR_M + STEP_M) - across)
		var to: Vector2 = who[1] + dir * along + dir.orthogonal() * side * (CLEAR_M + STEP_M)
		var time: bool = side == near or far / SimConst.CREW_OUT_V < (along - CAR_L) / v
		if time and _is_open(sim, snap, to):
			return to
	return Vector2.INF


## The next stride of the officer in record `r` (at who[0]) after a car at who[1] that drives off at
## who[2]; INF when it does not, when he aims or has a round ready (he stops for it), or the way is
## shut. The city's own order ends where the heat last saw Rivet, 10 m from the block.
static func after(
	sim: CitySimBackend, snap: PackedFloat64Array, r: int, who: Array[Vector2]
) -> Vector2:
	var to: Vector2 = who[1] - who[0]
	var d: float = to.length()
	var off: bool = who[2].length() >= DANGER_MPS and to.dot(who[2]) > 0.0
	if not off or d < AFTER_M.x or d > AFTER_M.y or int(snap[r + 2]) == SimConst.M_AIM:
		return Vector2.INF
	if not sim.sight(who[0].x, who[0].y, who[1].x, who[1].y):
		return Vector2.INF
	if d < FIRE_M and snap[r + 11] <= 0.0:
		return Vector2.INF
	var next: Vector2 = who[0] + to / d * STRIDE_M
	return next if _is_open(sim, snap, next) else Vector2.INF


## Ground a man can stand on, with no car on it.
static func _is_open(sim: CitySimBackend, snap: PackedFloat64Array, at: Vector2) -> bool:
	var cell: int = sim.cell_at(at.x, at.y)
	if cell == SimConst.C_VOID or cell >= SimConst.C_BUILD:
		return false
	for r: int in cars(snap):
		var rel: Vector2 = at - Vector2(snap[r + 4], snap[r + 5])
		var head: Vector2 = Vector2(snap[r + 6], snap[r + 7])
		if absf(rel.dot(head)) < CRUISER.x and absf(rel.dot(head.orthogonal())) < CRUISER.y:
			return false
	return true


## Where the cars' records start in the snapshot `snap`.
static func cars(snap: PackedFloat64Array) -> PackedInt32Array:
	var rows: PackedInt32Array = PackedInt32Array()
	for r: int in range(0, snap.size() - SimConst.SNAP_STRIDE + 1, SimConst.SNAP_STRIDE):
		if snap[r] >= SimConst.SNAP_PROJ_BASE:
			break
		if int(snap[r + 1]) in [SimConst.K_CAR, SimConst.K_PCAR]:
			@warning_ignore("return_value_discarded")
			rows.append(r)
	return rows
