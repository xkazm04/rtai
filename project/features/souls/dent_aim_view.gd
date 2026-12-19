class_name DentAimView
extends Node2D
## n39 ghosts, round 2: what Dent's presses will do, shown before he presses. Hands free (the
## form settled, no car held): teal corner brackets on the car the seize would take
## (DentStage.pick_on_line on the live aim) and a thin dashed reach to it; nothing when no car
## is on the line (the press would miss). A car held: the lane it drives in the next
## lane_ticks (the link's own turn and speed stepped ahead toward the aim point), its two edges
## car_reach_m apart ending in a chevron, with a small bracket on every body the lane crosses.
## The one-press drop: through its wind-up, brackets on the car the ram will set off (DentCarBomb).
## View only; a child of GhostDeployView.

const TEAL: Color = HaulerLook.TEAL
const INK: Color = Color(0.09, 0.08, 0.07)
const DASH_M: float = 0.5
const CAR_HALF: Vector2 = Vector2(2.5, 1.15)

## The deploy view this draws under (its stage is the one drawn).
var host: GhostDeployView
var _car: VehicleBody = null
var _lane: PackedVector2Array = PackedVector2Array()
var _marked: Array[Fighter] = []


func _process(_delta: float) -> void:
	var ghosts: GhostPilot = host.stage.pilot.ghosts
	var arena: CombatArena = host.stage.arena
	var dent: DentStage = ghosts.dent
	_car = null
	_lane = PackedVector2Array()
	_marked.clear()
	var on: bool = dent != null and host.stage.vehicles != null and arena.rivet.alive()
	if on and ghosts.settled_in(DentStage.GHOST):
		if dent.car == null:
			_car = seizable(arena.rivet, host.stage.cars(), dent)
		elif dent.link.linked():
			_lane = lane(dent.link, dent.link.order(), dent.fuse.tuning.fuse_lane_ticks)
			_marked = crossed(arena.hostiles, _lane, dent.num(&"car_reach_m"))
	var ghost: GhostDeploy = ghosts.deploy
	var ram: bool = ghost.phase == GhostDeploy.Phase.ACTIVE and ghost.form == DentStage.GHOST
	if host.stage.vehicles != null and ram and ghost.dump.pending():
		_car = ram_target(ghost, host.stage.cars())
	visible = _car != null or _lane.size() >= 2
	queue_redraw()


## During the drop use exactly the same body for the tether, brackets and driver.
static func ram_target(ghost: GhostDeploy, cars: Array[VehicleBody]) -> VehicleBody:
	if ghost.dump.fling.car != null:
		return ghost.dump.fling.car
	if not ghost.dump.dread.enabled:
		return null
	var reach: float = ghost.dump.dread.tuning.car_reach_m
	return DentCarBomb.pick(cars, ghost.origin, ghost.spot, reach)


## The car a seize pressed now would take (null = the press would miss).
static func seizable(rivet: Fighter, cars: Array[VehicleBody], dent: DentStage) -> VehicleBody:
	var reticle: Vector2 = rivet.pos + rivet.facing.normalized() * dent.num(&"aim_m")
	var live: Array[VehicleBody] = []
	var spots: PackedVector2Array = PackedVector2Array()
	for b: VehicleBody in cars:
		if b.state != VehicleBody.State.WRECK:
			live.append(b)
			@warning_ignore("return_value_discarded")
			spots.push_back(b.pos)
	var i: int = dent.pick_on_line(rivet.pos, reticle, spots)
	return live[i] if i >= 0 else null


## Where the linked car will be over the next `ticks` if the aim point stays at `reticle`
## (GearboxLink.step's own rule, stepped ahead; walls are not looked at).
static func lane(link: GearboxLink, reticle: Vector2, ticks: int) -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array([link.pos])
	var pos: Vector2 = link.pos
	var heading: float = link.heading
	var speed: float = link.speed
	var dt: float = SimClock.TICK_DT
	var top: float = link.num(&"drive_mps")
	var max_turn: float = deg_to_rad(link.num(&"turn_dps")) * dt
	for i: int in ticks:
		var to: Vector2 = reticle - pos
		if to.length() > 0.5:
			heading += clampf(angle_difference(heading, to.angle()), -max_turn, max_turn)
		speed = move_toward(speed, top, top * dt)
		pos += Vector2.from_angle(heading) * speed * dt
		if i % 3 == 2 or i == ticks - 1:
			@warning_ignore("return_value_discarded")
			out.append(pos)
	return out


## The live exposed hostiles whose body the lane (half-width `reach` m) crosses.
static func crossed(
	hostiles: Array[Fighter], path: PackedVector2Array, reach: float
) -> Array[Fighter]:
	var out: Array[Fighter] = []
	for h: Fighter in hostiles:
		if not h.alive() or not h.exposed:
			continue
		for i: int in range(1, path.size()):
			var near: Vector2 = Geometry2D.get_closest_point_to_segment(h.pos, path[i - 1], path[i])
			if near.distance_to(h.pos) <= reach + h.radius_m:
				out.append(h)
				break
	return out


func _draw() -> void:
	var ppm: float = SimConst.PX_PER_M
	if _car != null:
		var hands: Vector2 = host.stage.arena.rivet.pos * ppm
		var at: Vector2 = _car.pos
		if _car.soul_hijacked and LaunchArgs.on(DentCabView.FLAG):
			at = DentCabView.body_at(
				_car, host.stage.pilot.ghosts.deploy.dump.fling, host.stage.tick
			)
		_dashed(hands, at * ppm, ppm)
		_brackets(at * ppm, _car.head.angle(), CAR_HALF * ppm, 3.0)
	if _lane.size() < 2:
		return
	var half: float = host.stage.pilot.ghosts.dent.num(&"car_reach_m") * 0.5 * ppm
	for side: float in [-1.0, 1.0]:
		var edge: PackedVector2Array = PackedVector2Array()
		for i: int in _lane.size():
			var j: int = mini(i + 1, _lane.size() - 1)
			var dir: Vector2 = _lane[maxi(j - 1, 0)].direction_to(_lane[j])
			@warning_ignore("return_value_discarded")
			edge.append(_lane[i] * ppm + dir.orthogonal() * half * side)
		draw_polyline(edge, Color(INK, 0.45), 5.0, true)
		draw_polyline(edge, Color(TEAL, 0.8), 2.0, true)
	var tip: Vector2 = _lane[_lane.size() - 1] * ppm
	var nose: Vector2 = _lane[_lane.size() - 2].direction_to(_lane[_lane.size() - 1])
	for side: float in [-1.0, 1.0]:
		var wing: Vector2 = tip - nose * half + nose.orthogonal() * half * side
		draw_line(wing, tip, Color(INK, 0.45), 5.0, true)
		draw_line(wing, tip, Color(TEAL, 0.9), 2.0, true)
	for h: Fighter in _marked:
		var r: float = (h.radius_m + 0.25) * ppm
		_brackets(h.pos * ppm, 0.0, Vector2(r, r), 2.0)


func _dashed(a: Vector2, b: Vector2, ppm: float) -> void:
	var n: int = maxi(1, int(a.distance_to(b) / (DASH_M * 2.0 * ppm)))
	for i: int in n:
		var from: Vector2 = a.lerp(b, float(i) / n)
		var to: Vector2 = a.lerp(b, (float(i) + 0.5) / n)
		draw_line(from, to, Color(TEAL, 0.6), 2.0, true)


## Four corner brackets of a box `half` px round `c`, turned by `turn`.
func _brackets(c: Vector2, turn: float, half: Vector2, width: float) -> void:
	var arm: float = minf(half.x, half.y) * 0.5
	for sx: float in [-1.0, 1.0]:
		for sy: float in [-1.0, 1.0]:
			var corner: Vector2 = Vector2(half.x * sx, half.y * sy)
			var along: Vector2 = Vector2(-arm * sx, 0.0)
			var across: Vector2 = Vector2(0.0, -arm * sy)
			for leg: Vector2 in [along, across]:
				var a: Vector2 = c + corner.rotated(turn)
				var b: Vector2 = c + (corner + leg).rotated(turn)
				draw_line(a, b, Color(INK, 0.6), width + 3.0, true)
				draw_line(a, b, TEAL, width, true)
