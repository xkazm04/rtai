class_name ContactRoute
extends RefCounted
## Scripted motor inputs in local metres. Cuts between the three obstacle setups are explicit.
## Every turn and easing interval in a shot goes through the shipped movement and cover rules.

const LEG: int = 156
const REVERSE: int = LEG * 8
const WALL: int = REVERSE + 240
const DOOR: int = WALL + 144
const CAR: int = DOOR + 180
const END: int = CAR + 444
const SPEED: float = 1.6

var shot: String
var local_tick: int
var start: Vector2
var bearing: Vector2
var desired: Vector2
var solids: Array[Rect2] = []
var car: bool
var cut: bool


func at(tick: int) -> void:
	solids.clear()
	car = false
	start = Vector2.ZERO
	local_tick = tick % LEG
	if tick < REVERSE:
		shot = "heading_%d" % floori(float(tick) / LEG)
		bearing = Vector2.RIGHT.rotated(floorf(float(tick) / LEG) * PI / 4.0)
		desired = bearing * SPEED if local_tick >= 24 and local_tick < 132 else Vector2.ZERO
	elif tick < WALL:
		shot = "reverse"
		local_tick = tick - REVERSE
		var forward: bool = local_tick < 66 or local_tick >= 164
		bearing = Vector2(1, -1).normalized() * (1 if forward else -1)
		desired = bearing * SPEED if local_tick < 222 else Vector2.ZERO
	else:
		_obstacle(tick)
	cut = tick in [0, WALL, DOOR, CAR]


func _obstacle(tick: int) -> void:
	if tick < DOOR:
		local_tick = tick - WALL
		shot = "wall"
		start = Vector2(-1.7, 1)
		solids.append(Rect2(0, -2.6, 0.5, 5.2))
		bearing = Vector2(1, -0.65).normalized()
		desired = bearing * SPEED if local_tick < 126 else Vector2.ZERO
	elif tick < CAR:
		local_tick = tick - DOOR
		shot = "door"
		start = Vector2(-2, 0)
		solids.append(Rect2(0, -2.5, 0.4, 2.3))
		solids.append(Rect2(0, 0.2, 0.4, 2.3))
		bearing = Vector2.RIGHT if local_tick < 118 else Vector2.LEFT
		desired = bearing * SPEED
	else:
		local_tick = tick - CAR
		shot = "parked"
		car = true
		start = Vector2(-3.2, -0.5)
		solids.append(Rect2(-2.4, -1.0, 4.8, 2.0))
		bearing = Vector2.DOWN if local_tick < 104 else Vector2.RIGHT
		if local_tick >= 344:
			bearing = Vector2.UP
		desired = bearing * SPEED if local_tick < 418 else Vector2.ZERO


func drive(mind: SquadMind, body: Fighter, mark: Vector2, pit: EnemyPit) -> void:
	var actor: EnemyAgent = mind.agent
	if cut:
		actor.pos = mark + (start if actor.arch.speed_mps > 0 else Vector2.ZERO)
		actor.vel = Vector2.ZERO
	pit.cover.clear()
	for box: Rect2 in solids:
		pit.cover.append(Rect2(mark + box.position, box.size))
	actor.goal = actor.pos + desired
	EnemyMotor.steer(actor, desired, actor.pos + bearing * 10, pit)
	body.pos = actor.pos
	body.facing = actor.facing


static func station(index: int) -> Vector2:
	if index == 12:
		return Vector2(15.1, 0.0)
	return Vector2(-10.5 + 6.5 * (index % 4), -5.8 + 5.8 * floorf(float(index) / 4.0))
