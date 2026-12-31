class_name DentReadyCarView
extends Node2D
## n40 souls: which car Dent's next press would take, shown before the press. While Dent is the
## soul Rivet owns, ready (no cooldown, nothing deployed) and Rivet stands on foot: thin teal
## corner brackets on the car his drop would blow (the car on the lane along Rivet's facing, as
## n39; else the curb car DentCarFling would throw). Nothing when no car is in reach: the press
## is the plain ram. Fainter than the wind-up's brackets (DentAimView), which take over on the
## press. View only; a child of GhostDeployView.

const TEAL: Color = HaulerLook.TEAL
const INK: Color = Color(0.09, 0.08, 0.07)
const HALF: Vector2 = Vector2(2.5, 1.15)

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _car: VehicleBody = null
var _driver: DentCabView


func _ready() -> void:
	if LaunchArgs.on(DentCabView.FLAG):
		_driver = DentCabView.new()
		add_child(_driver)
		if WhoNearer.on():  # n45: he is painted with his car
			DentCabSeat.attach(_driver, host.get_parent())


func _process(_delta: float) -> void:
	_car = null
	var ghosts: GhostPilot = host.stage.pilot.ghosts
	if ready_for(ghosts) and host.stage.vehicles != null and host.stage.arena.rivet.alive():
		_car = next_car(ghosts)
	if _driver != null:
		var target: VehicleBody = _car
		var drop: GhostDeploy = ghosts.deploy
		if drop.phase == GhostDeploy.Phase.ACTIVE and drop.form == DentStage.GHOST:
			if host.stage.vehicles != null and drop.dump.pending() and drop.dump.fling.enabled:
				target = DentAimView.ram_target(drop, host.stage.cars())
		_driver.follow(target, drop, host.stage.tick, host.reduced_motion)
	visible = _car != null or (_driver != null and _driver.visible)
	if visible:
		queue_redraw()


## GhostDeployWarm's turn: the driver drawn once on a puppet car at Rivet's feet, at a trace of
## alpha, heading `head` (down: the bent card; up: the rear view with its own arms). False while his
## sheet is still on its way. The next frame's _process puts him away.
func warm(head: Vector2) -> bool:
	if _driver == null or _driver.visible:  # none, or he sits in a real car already
		return true
	if not _driver.ready_to_show():
		return false
	var at: Vector2 = host.stage.arena.rivet.pos
	var car: VehicleBody = VehicleBody.new(0, VehicleProfile.new(), at, head)
	_driver.follow(car, host.stage.pilot.ghosts.deploy, host.stage.tick, true)
	_driver.modulate.a = GhostDeployWarm.TRACE
	show()
	return true


## Dent is Rivet's and his drop would deploy on a press now (his number key works whichever
## soul is selected).
static func ready_for(ghosts: GhostPilot) -> bool:
	var deploy: GhostDeploy = ghosts.deploy
	var forms: GhostForms = ghosts.forms
	if not deploy.dump.fling.enabled or forms.table.form(DentStage.GHOST) == null:
		return false
	if not forms.locks.allows(forms.table, DentStage.GHOST):
		return false  # not his yet
	if deploy.phase != GhostDeploy.Phase.IDLE or deploy.cooldowns.has(DentStage.GHOST):
		return false
	return forms.settled() and forms.current() == GhostForms.BASE


## The car a press along Rivet's facing would blow or throw (null = none).
func next_car(ghosts: GhostPilot) -> VehicleBody:
	var rivet: Fighter = host.stage.arena.rivet
	var row: GhostAttacks.DeployRow = ghosts.deploy.strike.attacks.deploy.get(DentStage.GHOST)
	if row == null:
		return null
	var end: Vector2 = GhostDeploySpot.clip(
		host.stage, rivet.pos, rivet.pos + rivet.facing.normalized() * row.range_m
	)
	var cars: Array[VehicleBody] = host.stage.cars()
	var on_lane: VehicleBody = DentCarBomb.pick(
		cars, rivet.pos, end, SoulsN39.shipped().car_reach_m
	)
	if on_lane != null:
		return on_lane
	var walls: ArenaWalls = host.stage.arena.walls
	var cells: StageCells = host.stage.cells
	var sight: Callable = func(a: Vector2, b: Vector2) -> bool:
		return DentCarFling.clear(walls, cells, a, b)
	var seek: float = ghosts.deploy.dump.fling.tuning.fling_seek_m
	return DentCarFling.seek(cars, rivet.pos, end, seek, sight)


func _draw() -> void:
	if _car == null:
		return
	var ppm: float = SimConst.PX_PER_M
	var c: Vector2 = _car.pos * ppm
	var half: Vector2 = HALF * ppm
	var arm: float = minf(half.x, half.y) * 0.45
	var turn: float = _car.head.angle()
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var corner: Vector2 = Vector2(half.x * sx, half.y * sy)
			for leg: Vector2 in [Vector2(-arm * sx, 0.0), Vector2(0.0, -arm * sy)]:
				var a: Vector2 = c + corner.rotated(turn)
				var b: Vector2 = c + (corner + leg).rotated(turn)
				draw_line(a, b, Color(INK, 0.35), 4.0, true)
				draw_line(a, b, Color(TEAL, 0.55), 1.5, true)
