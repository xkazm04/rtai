class_name ArenaCarCombat
extends WorldSystem
## Cars in a fight (w07 VC-02): a WorldSystem registered right after a stage's VehicleService. Every
## tick it rewrites the arena walls' moving boxes from the service's cars (VehicleCover: one box on
## each drawn hull, turned with the car), so the next tick's cull (ArenaDodges) stops rounds at a
## car both ways and blasts see a car as cover_low; the boxes trail a moving car by one tick
## (accepted). cover_boxes() is what the AI adds to its cover (04). VC-03: the rounds a car stopped
## (walls.struck), this tick's blasts and the fire patches hurt the cars (ArenaCarHits) and
## car_damaged tells the view (the shape of CombatArena.damaged). Off (the flag absent) it is never
## registered and the moving list stays empty.

## View only: a car took `amount` car hp from `weapon` at `at` (06 may show it in CombatOverlays).
signal car_damaged(car_id: int, amount: float, weapon: StringName, at: Vector2)

## A dev bench (the range) forces car combat on without the flag (the DamageResist.mode pattern).
static var forced: bool = false

var service: VehicleService = null
var walls: ArenaWalls = null
var arena: CombatArena = null
var hits: ArenaCarHits = ArenaCarHits.new()


## Car combat on: the flag (TODO(w07 VC-02): --car-combat once the flag registry lands) or forced.
static func on() -> bool:
	return forced


## Registers car combat over `svc`'s cars in `fight` (after svc); null when off or no walls.
static func attach(world: World, fight: CombatArena, svc: VehicleService) -> ArenaCarCombat:
	if not on() or fight == null or fight.walls == null:
		return null
	var sys: ArenaCarCombat = ArenaCarCombat.new()
	sys.service = svc
	sys.walls = fight.walls
	sys.arena = fight
	world.add_system(sys)
	return sys


func setup(_ctx: WorldContext) -> void:
	pass


func step(_tick: int, _input: TickInput) -> void:
	if arena != null:
		hits.apply(self)
	walls.struck.clear()
	refresh()


## The cars' boxes into the walls' moving list; the car Rivet sits in does not push bodies.
func refresh() -> void:
	walls.moving.clear()
	for b: VehicleBody in VehicleCover.of(service.cars):
		walls.moving.add(b.pos, b.head, VehicleCover.HALF, b.id)
	walls.moving.pass_owner = service.driving.id if service.driving != null else -1


## The car boxes the AI may take cover behind this tick (world-axis bounds).
func cover_boxes() -> Array[Rect2]:
	return walls.moving.bounds()
