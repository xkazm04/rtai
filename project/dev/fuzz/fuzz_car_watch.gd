class_name FuzzCarWatch
extends RefCounted
## Bodies against the cars one can see, for the hunt's row (`cars` in hunt.jsonl). It asks the drawn
## hulls (the service's cars), never the walls, so it judges a street whose walls are wrong too:
## who went through a hull, who hung at one, and how long a car's box stood where no car is drawn.
## A car Dent holds is in the air or under him and is left out. Reads only, after the rules.

const IN_M: float = 0.15
const TOUCH_M: float = 0.12
const HANG_TICKS: int = 60
const HANG_M: float = 0.2
const EMPTY_M: float = 0.3
const INTO: float = 0.4


class Seen:
	var pos: Vector2
	var tick: int = -1
	## The car whose hull he is in (-1 = none) and the row of it.
	var car: int = -1
	var row: Dictionary = {}
	var anchor: Vector2
	var held_since: int = -1
	var hang: Dictionary = {}


var crossed: Array[Dictionary] = []
var hung: Array[Dictionary] = []
var vaults: int = 0
var empty_ticks: int = 0
var loose_ticks: int = 0
var _play: WavePlay
var _bodies: Dictionary[int, Seen] = {}
var _solid: Array[VehicleBody] = []
## car id -> the tick Dent last held it.
var _down: Dictionary[int, int] = {}


func _init(play: WavePlay) -> void:
	_play = play


func step() -> void:
	var stage: ArenaStage = _play.session.stage
	if stage.vehicles == null:
		return
	_standing(stage)
	var bodies: Array[Fighter] = [stage.arena.rivet]
	bodies.append_array(stage.arena.hostiles)
	for f: Fighter in bodies:
		if f.alive():
			_body(stage, f)
	_empty_boxes(stage)


func to_dict() -> Dictionary:
	return {
		"crossed": crossed,
		"hung": hung,
		"vaults": vaults,
		"empty_box_ticks": empty_ticks,
		"loose_car_ticks": loose_ticks,
	}


## The cars on the ground this tick.
func _standing(stage: ArenaStage) -> void:
	var ghosts: GhostPilot = stage.pilot.ghosts
	_solid.clear()
	for b: VehicleBody in stage.vehicles.cars:
		if b == ghosts.dent.car or b == ghosts.deploy.dump.fling.car:
			_down[b.id] = _play.session.tick() - 1
			continue
		_solid.append(b)
		loose_ticks += int(not _boxed(stage, b))


static func _boxed(stage: ArenaStage, b: VehicleBody) -> bool:
	for box: Rect2 in stage.walls.boxes:
		if SquadCarBoxes.is_car(box) and box.get_center().distance_to(b.pos) < EMPTY_M:
			return true
	return false


func _body(stage: ArenaStage, f: Fighter) -> void:
	var tick: int = _play.session.tick() - 1
	var s: Seen = _bodies.get(f.id)
	if s == null or s.tick != tick - 1:
		s = Seen.new()
		s.pos = f.pos
		s.anchor = f.pos
		_bodies[f.id] = s
	var into: VehicleBody = _through(s.pos, f.pos)
	var over: bool = f == stage.arena.rivet and stage.pilot.motion.vault.owns_move
	if into == null:
		s.car = -1
	elif into.id == s.car:
		s.row["ticks"] += 1
	else:
		s.car = into.id
		s.row = _row(stage, f, into, tick)
		if over:
			vaults += 1
		else:
			crossed.append(s.row)
	_hang(stage, f, s, tick)
	s.pos = f.pos
	s.tick = tick


func _through(from: Vector2, to: Vector2) -> VehicleBody:
	for b: VehicleBody in _solid:
		var inv: Transform2D = _frame(b).affine_inverse()
		var core: Rect2 = Rect2(-VehicleCover.HALF, VehicleCover.HALF * 2.0).grow(-IN_M)
		if ArenaWalls._crosses(core, inv * from, inv * to):
			return b
	return null


static func _frame(b: VehicleBody) -> Transform2D:
	var x: Vector2 = b.head.normalized()
	return Transform2D(x, x.orthogonal(), b.pos)


func _row(stage: ArenaStage, f: Fighter, b: VehicleBody, tick: int) -> Dictionary:
	var state: String = "parked" if _boxed(stage, b) else "moved"
	if b.state == VehicleBody.State.WRECK:
		state += " wreck"
	return {
		"tick": tick,
		"who": "rivet" if f == stage.arena.rivet else FuzzBodyRules.kind_of(f),
		"doing": _doing(stage, f),
		"car": b.id,
		"state": state,
		"ticks": 1,
		"after": tick - _down[b.id] if _down.has(b.id) else -1,
		"at": [snappedf(f.pos.x, 0.01), snappedf(f.pos.y, 0.01)],
	}


func _doing(stage: ArenaStage, f: Fighter) -> String:
	if f == stage.arena.rivet:
		return str(PlayerMotion.Phase.keys()[stage.pilot.motion.phase]).to_lower()
	for h: ArenaHook in stage.hooks:
		var hook: BossHook = h as BossHook
		if hook != null and hook.fight != null and hook.fight.body == f:
			var fight: BossFight = hook.fight
			return String(fight.attack.id) if fight.attack != null else "walk"
	return "walk"


## He stands at a hull for a second and wants to be somewhere else.
func _hang(stage: ArenaStage, f: Fighter, s: Seen, tick: int) -> void:
	var at: VehicleBody = _touching(f)
	if at == null or not _pushes(stage, f, at) or f.pos.distance_to(s.anchor) > HANG_M:
		s.anchor = f.pos
		s.held_since = tick
		s.hang = {}
		return
	if tick - s.held_since > HANG_TICKS and s.hang.is_empty():
		s.hang = _row(stage, f, at, tick)
		hung.append(s.hang)
	elif not s.hang.is_empty():
		s.hang["ticks"] = tick - s.held_since


func _touching(f: Fighter) -> VehicleBody:
	for b: VehicleBody in _solid:
		var local: Vector2 = _frame(b).affine_inverse() * f.pos
		var off: float = local.distance_to(local.clamp(-VehicleCover.HALF, VehicleCover.HALF))
		if off < f.radius_m + TOUCH_M:
			return b
	return null


## He walks at the hull he stands at. One who walks along it, or at the kerb beside it, does not.
func _pushes(stage: ArenaStage, f: Fighter, b: VehicleBody) -> bool:
	var frame: Transform2D = _frame(b)
	var local: Vector2 = frame.affine_inverse() * f.pos
	var near: Vector2 = frame * local.clamp(-VehicleCover.HALF, VehicleCover.HALF)
	var to_hull: Vector2 = f.pos.direction_to(near)
	if f == stage.arena.rivet:
		return stage.intent.move_by.normalized().dot(to_hull) > INTO
	var mind: SquadMind = stage.arena.squad_ai.minds.get(f.id)
	if mind != null:
		var going: bool = (
			mind.agent.vel.length() > 0.5 and mind.stun_until <= stage.arena.squad_ai.pit.tick
		)
		return going and mind.agent.vel.normalized().dot(to_hull) > INTO
	return _doing(stage, f) == "walk" and f.pos.distance_to(stage.arena.rivet.pos) > 4.0


## Boxes of a car's size with no car drawn on them.
func _empty_boxes(stage: ArenaStage) -> void:
	for box: Rect2 in stage.walls.boxes:
		if SquadCarBoxes.is_car(box):
			var mid: Vector2 = box.get_center()
			var on_it: Callable = func(b: VehicleBody) -> bool:
				return b.pos.distance_to(mid) < EMPTY_M
			empty_ticks += int(not stage.vehicles.cars.any(on_it))
