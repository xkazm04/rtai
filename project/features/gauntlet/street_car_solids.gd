class_name StreetCarSolids
extends WorldSystem
## --street-wrecks-n45: a car on the gauntlet street is solid where it is drawn, for everybody. A
## parked car is a low box at the kerb (GauntletCars). Dent takes that box away with the car, and
## where the car then lies nothing was solid: car combat, which would write it, is off in the
## shipped game. Here, every tick after the cars:
##   - a box whose car was pushed off, taken or cleared away goes (no wall where no car is drawn);
##   - a car off its kerb is an oriented box in the walls (`walls.moving`): it stops steps, leaps
##     that look before they go, and rounds, both ways;
##   - once it lies still it is in the squad's route map, the resting ground of bodies and Rivet's
##     vault test too.
## A car Dent holds is in the air or under him, and is not solid. Registered only with the flag on.

const FLAG: String = "--street-wrecks-n45"
## A car that lands on a man swells to its full size over these ticks: he is pushed out, not thrown.
const SWELL_TICKS: int = 18
const AT_KERB_M: float = 0.05
const STRAIGHT: float = 0.999
const STILL_MPS: float = 0.05
const PIECES: int = 5

var cars: GauntletCars = null
var combat: ArenaCarCombat = null
var slip: StreetCarSlip = StreetCarSlip.new()
## Car id -> ticks it has lain off its kerb.
var _loose: Dictionary[int, int] = {}
## The still cars in the route map (id -> where), and the map they are in.
var _laid: Dictionary[int, Transform2D] = {}
var _map: GuardRouteMap = null


static func on() -> bool:
	return LaunchArgs.on(FLAG)


func setup(_ctx: WorldContext) -> void:
	pass


func step(_tick: int, _input: TickInput) -> void:
	if cars.drop_empty():
		cars.street.rebuild(cars.stage)
	_solids()
	_routes()
	var down: Array[VehicleBody] = []
	down.assign(cars.service.cars.filter(func(b: VehicleBody) -> bool: return not _held(b)))
	slip.step(cars.stage.arena, down)


## The hulls off their kerb, into the walls' moving list (with car combat on: every car on the
## ground, because it reads its hits off that list).
func _solids() -> void:
	var walls: ArenaWalls = cars.stage.walls
	var ages: Dictionary[int, int] = {}
	walls.moving.clear()
	if combat == null:
		walls.struck.clear()
	for b: VehicleBody in cars.service.cars:
		if _held(b):
			continue
		var kerb: bool = cars.at_kerb(b)
		var age: int = _loose.get(b.id, 0 if _on_somebody(b) else SWELL_TICKS)
		if not kerb:
			ages[b.id] = mini(age + 1, SWELL_TICKS)
		if not kerb or combat != null:
			var k: float = 1.0 if kerb else float(ages[b.id]) / SWELL_TICKS
			walls.moving.add(b.pos, b.head, VehicleCover.HALF * k, b.id)
	_loose = ages


func _on_somebody(b: VehicleBody) -> bool:
	var into: Transform2D = Transform2D(b.head, b.head.orthogonal(), b.pos).affine_inverse()
	var arena: CombatArena = cars.stage.arena
	for f: Fighter in arena.hostiles + ([arena.rivet] as Array[Fighter]):
		var at: Vector2 = into * f.pos
		var near: Vector2 = at.clamp(-VehicleCover.HALF, VehicleCover.HALF)
		if f.alive() and at.distance_to(near) < f.radius_m:
			return true
	return false


## Dent has it: the form he steers, or the drop's throw. One he has let go of lies on the street.
func _held(b: VehicleBody) -> bool:
	var ghosts: GhostPilot = cars.stage.pilot.ghosts
	return b == ghosts.dent.car or b == ghosts.deploy.dump.fling.car


## Whoever plans a way or a resting place sees the still cars. A car that joins them is added to
## the map in force; one that left needs the street's lists built again. The street also builds a
## new map of its own whenever a block or a kerb box goes: then all of them are put in again.
func _routes() -> void:
	var still: Dictionary[int, Transform2D] = {}
	for b: VehicleBody in cars.service.cars:
		var age: int = _loose.get(b.id, 0)
		if age >= SWELL_TICKS and b.vel.length() < STILL_MPS:
			still[b.id] = Transform2D(b.head, b.head.orthogonal(), b.pos)
	for id: int in _laid:
		if still.get(id, Transform2D()) != _laid[id]:
			cars.street.rebuild(cars.stage)
			break
	var arena: CombatArena = cars.stage.arena
	var renewed: bool = arena.guard_map != _map
	_map = arena.guard_map
	var fresh: Array[Rect2] = []
	for id: int in still:
		if renewed or not _laid.has(id):
			fresh.append_array(pieces(still[id]))
	_laid = still
	if not renewed and fresh.is_empty():
		return
	for box: Rect2 in fresh:
		_map._add_box(box)
	_map._slab_queries.clear()
	_map._paths.clear()
	cars.street.rest.add_solids(fresh)
	_vault(renewed, fresh)


## Rivet's vault keeps its own list of the street's props, read once: it is read again with every
## new map. The still wrecks are in it as they lie (VaultHulls): he goes over one as he goes over a
## parked car, so a ring of them with Torque in its mouth does not hold him.
func _vault(renewed: bool, fresh: Array[Rect2]) -> void:
	var stage: ArenaStage = cars.stage
	var probe: VaultProbe = stage.pilot.motion.vault.probe
	if renewed:
		probe.stations(stage.stations, stage.plan.base)
	for box: Rect2 in fresh:
		probe.boxes[box] = ""
	probe.hulls = VaultHulls.new()
	for id: int in _laid:
		probe.hulls.lay(_laid[id], pieces(_laid[id]))


## A hull as upright boxes that never reach out of it: one when it lies along the street or across
## it, else a row of squares down its length.
static func pieces(frame: Transform2D) -> Array[Rect2]:
	var half: Vector2 = VehicleCover.HALF
	var x: Vector2 = frame.x.abs()
	if maxf(x.x, x.y) > STRAIGHT:
		var size: Vector2 = half if x.x > x.y else Vector2(half.y, half.x)
		return [Rect2(frame.origin - size, size * 2.0)]
	var side: float = half.y / (x.x + x.y)
	var run: float = half.x - half.y
	var out: Array[Rect2] = []
	for i: int in PIECES:
		var at: Vector2 = frame * Vector2(lerpf(-run, run, float(i) / (PIECES - 1)), 0.0)
		out.append(Rect2(at - Vector2.ONE * side, Vector2.ONE * side * 2.0))
	return out


func write_state(out: StreamPeerBuffer) -> void:
	for id: int in _loose:
		out.put_32(id)
		out.put_32(_loose[id])
	slip.write_state(out)
