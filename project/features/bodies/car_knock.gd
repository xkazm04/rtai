class_name CarKnock
extends RefCounted
## n44 (--impact-n44): a car that knocks Rivet down on foot costs him health, at the price
## bodies.json has had since n9 (car_hit: damage_per_mps x (speed - speed_mps / 2); RivetBody works
## it out, no code took it). The stage asks once a tick, before his hands act: the blow goes through
## CombatArena.damage (his hurt edge, the camera's kick, the plates of a ghost form), and while he
## lies his stick is dead. A raised guard or a roll does not stop a car: it has knocked him down.
## n45 (--shoot-standing-n45): his stick is his again when the lying ends, and the picture then
## still shows him down and kneeling while he gets up. His trigger waits that out: the gun's fire
## button is not seen until he is drawn on his feet, so one still held is a new press then (a semi
## gun fires too). He walks, rolls and swings as soon as before.

const WEAPON: StringName = &"traffic"
const KIND: StringName = &"ram"
## No fighter: Rivet is 0, the arena's hostiles count up from 1.
const DRIVER_ID: int = -8
const STANDS: String = "--shoot-standing-n45"
## The share of the sprawl under which a body is drawn on its feet (RigClips: rig.dead).
const UP: float = 0.05

## The ticks he is drawn getting up after the lying has ended (RigClips' rise).
static var rise_ticks: int = ceili(
	(RigClips.DOWN_SPRAWL - UP) * RigClips.DOWN_RISE_S * SimClock.TICK_RATE
)

static var _on: int = -1
static var _fire: int = 0
static var _blades: Array[StringName] = []


static func on() -> bool:
	if _on < 0:
		_on = 1 if LaunchArgs.on("--impact-n44") else 0
	return _on == 1


## Sets the toggle (tests; -1 = read the flag again).
static func set_on(value: int) -> void:
	_on = value


## The tick's input for a Rivet whose city body is `body` (null: no city), the car's price taken.
static func take(body: RivetBody, arena: CombatArena, input: TickInput) -> TickInput:
	if body == null or not on():
		return input
	var cost: float = body.knock_cost
	body.knock_cost = 0.0
	var rivet: Fighter = arena.rivet
	if cost > 0.0 and rivet.alive():
		var exposed: bool = rivet.exposed
		rivet.exposed = true
		arena.hit_dir = body.knock_heading
		arena.hit_at = rivet.pos
		arena.damage(rivet, cost, DRIVER_ID, WEAPON, KIND)
		rivet.exposed = exposed
		rivet.set_meta(WEAPON, not rivet.alive())
	if body.knocked() and body.on:
		body.hands_from = arena.tick + 1 + rise_ticks
		return TickInput.new()
	return _no_trigger(input) if rises(body, arena) and LaunchArgs.on(STANDS) else input


## He is getting up: the lying is over, and he is not drawn on his feet yet.
static func rises(body: RivetBody, arena: CombatArena) -> bool:
	if _blades.is_empty():
		_blades = MeleeTable.weapon_ids()
	var left: int = body.hands_from - arena.tick
	return left > 0 and left <= rise_ticks and arena.rivet.weapon not in _blades


## A bottle he was winding up when the car hit him does not leave his claw while he lies.
static func drops_throw(body: RivetBody) -> bool:
	return body != null and body.on and body.knocked() and on() and LaunchArgs.on(STANDS)


static func _no_trigger(input: TickInput) -> TickInput:
	if _fire == 0:
		_fire = 1 << PlayerActions.shipped().bit(&"fire")
	return TickInput.new(input.buttons & ~_fire, input.move_x, input.move_y)


## Whether the last life ended under a car (the notice says so); asks once.
static func ran_down(rivet: Fighter) -> bool:
	var how: bool = rivet.get_meta(WEAPON, false)
	rivet.set_meta(WEAPON, false)
	return how


## He wakes somewhere else: nothing of the knock goes with him.
static func stand(body: RivetBody) -> void:
	if body != null and on():
		body.knock_left = 0.0
		body.knock_vel = Vector2.ZERO
		body.knock_cost = 0.0
		body.hands_from = 0
