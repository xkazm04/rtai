class_name ArenaCarCombat
extends WorldSystem
## Cars in a fight (w07 VC-02): a WorldSystem registered right after a stage's VehicleService. Every
## tick it rewrites the arena walls' moving boxes from the service's cars (VehicleCover: one box on
## each drawn hull, turned with the car), so the next tick's cull (ArenaDodges) stops rounds at a
## car both ways and blasts see a car as cover_low; the boxes trail a moving car by one tick
## (accepted). cover_boxes() is what the AI adds to its cover (04). VC-03: the rounds a car stopped
## (walls.struck), this tick's blasts and the fire patches hurt the cars (ArenaCarHits) and
## car_damaged tells the view (the shape of CombatArena.damaged). VC-04: a car hurt to D2 burns
## and blows fuse_s later, one wrecked outright blows at once (VehicleBlast, ArenaCarBlasts), and
## vehicle_wrecked goes out on the bus. Off (the flag absent) it is never registered and the
## moving list stays empty.

## View only: a car took `amount` car hp from `weapon` at `at` (06 may show it in CombatOverlays).
signal car_damaged(car_id: int, amount: float, weapon: StringName, at: Vector2)

## The arena meta key `of()` reads (06's CombatOverlays reach car combat through the arena).
const META: StringName = &"w07_car_combat"

## A dev bench (the range) forces car combat on without the flag (the DamageResist.mode pattern).
static var forced: bool = false

var service: VehicleService = null
var walls: ArenaWalls = null
var arena: CombatArena = null
var hits: ArenaCarHits = ArenaCarHits.new()
var rules: VehicleCombatRules = VehicleCombatRules.shipped()
var fuse: VehicleBlast = VehicleBlast.from_rules(rules)
var blaster: ArenaCarBlasts = ArenaCarBlasts.new(rules)
## car id -> the fighter id whose hit last hurt it (the blast's killer id).
var last_by: Dictionary[int, int] = {}
var _events: EventBus = null


## Car combat on: `--car-combat=on` (launch_flags.json, default off) or forced.
static func on() -> bool:
	return forced or LaunchArgs.value("--car-combat") == "on"


## Registers car combat over `svc`'s cars in `fight` (after svc); null when off or no walls.
static func attach(world: World, fight: CombatArena, svc: VehicleService) -> ArenaCarCombat:
	if not on() or fight == null or fight.walls == null:
		return null
	var sys: ArenaCarCombat = ArenaCarCombat.new()
	sys.service = svc
	sys.walls = fight.walls
	sys.arena = fight
	fight.set_meta(META, sys)
	svc.wrecks.ledger = sys.wreck_ledger()
	world.add_system(sys)
	return sys


## VC-05: wrecks linger as cover under the corpse rule (vehicle_combat.json `wrecks`).
func wreck_ledger() -> DecayLedger:
	var w: Dictionary = rules.wrecks
	return DecayLedger.make(
		rules.num(w, "linger_s", 90.0),
		rules.num(w, "fade_s", 2.0),
		int(rules.num(w, "cap", 6.0)),
		int(rules.num(w, "room", 2.0))
	)


func setup(ctx: WorldContext) -> void:
	_events = ctx.events


func step(_tick: int, _input: TickInput) -> void:
	var now: Array[VehicleBody] = hits.apply(self) if arena != null else ([] as Array[VehicleBody])
	walls.struck.clear()
	for id: int in fuse.tick():
		var b: VehicleBody = ArenaCarHits.car(self, id)
		if b != null:
			now.append(b)
	while not now.is_empty():
		var b: VehicleBody = now.pop_front()
		var by: int = last_by.get(b.id, 0)
		now.append_array(blaster.blow(self, b, by))
	for b: VehicleBody in service.cars:
		var left: int = fuse.fuses.get(b.id, -1)
		b.fire_t = (fuse.fuse_ticks - left) * SimClock.TICK_DT if left >= 0 else -1.0
	refresh()


## The burning cars (lit fuse) this tick, for the view's flame.
func burning(id: int) -> bool:
	return fuse.fuses.has(id)


## Rivet is sitting in a car (the seat, VC-07): a blast throws him out instead.
func seated_rivet() -> bool:
	return service.driving != null


func wrecked(b: VehicleBody, cause: StringName) -> void:
	if _events != null:
		_events.vehicle_wrecked.emit(b.id, cause)


func write_state(out: StreamPeerBuffer) -> void:
	fuse.write_state(out)


## The cars' boxes into the walls' moving list; the car Rivet sits in does not push bodies.
func refresh() -> void:
	walls.moving.clear()
	for b: VehicleBody in VehicleCover.of(service.cars):
		walls.moving.add(b.pos, b.head, VehicleCover.HALF, b.id)
	walls.moving.pass_owner = service.driving.id if service.driving != null else -1


## For 06: the car combat of `fight` (connect to car_damaged), or null when it has none.
static func of(fight: CombatArena) -> ArenaCarCombat:
	if fight == null or not fight.has_meta(META):
		return null
	var c: ArenaCarCombat = fight.get_meta(META)
	return c


## For 06: where a car's overlays sit, in world px (the hull's centre; the view maps it to screen).
static func screen_anchor(b: VehicleBody) -> Vector2:
	return b.pos * SimConst.PX_PER_M


## The car boxes the AI may take cover behind this tick (world-axis bounds).
func cover_boxes() -> Array[Rect2]:
	return walls.moving.bounds()
