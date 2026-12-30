class_name FoeApart
extends RefCounted
## n45 (--riot-mill-n45, sim): two foes of a different size do not stand in one another. The kinds
## that walk by their own step (war machine, rocket trooper, the pair on its run) pushed off nobody,
## and everybody else took the war machine for no wider than a man. Now all of them keep the ground
## solid_bodies.json gives each kind; the smaller one makes way, and anybody does for a man who
## stands (a planted gunner). A part of the walk he wants, so his
## legs go with it. Lives on EnemyPit, null = off.

const GAIN: float = 6.0
## The bigger one of two who walk gives this much.
const BIG_K: float = 0.35
const STANDS_MPS: float = 0.1
## Shoulders may touch: they keep this share of both sizes.
const SHARE: float = 0.9
const PROBE_M: float = 0.3

var map: GuardRouteMap


func _init(routes: GuardRouteMap) -> void:
	map = routes


static func shipped(routes: GuardRouteMap) -> FoeApart:
	return FoeApart.new(routes) if LaunchArgs.on(FoeSigWallMarch.FLAG) else null


## How wide `e` stands, from his middle.
static func size(e: EnemyAgent) -> float:
	var r: SolidRules = SolidRules.shared()
	return r.kinds.get(e.arch.id, r.robot_m if e.arch.body == &"robot" else r.person_m)


## `want` with a step out of whoever he stands in.
func out_of(e: EnemyAgent, want: Vector2, pit: EnemyPit) -> Vector2:
	var push: Vector2 = Vector2.ZERO
	var own: float = size(e)
	for o: EnemyAgent in pit.agents:
		if o.id == e.id or not o.alive() or o.pos.distance_squared_to(e.pos) > 4.0:
			continue
		var other: float = size(o)
		var by: Vector2 = EnemyMotor.repel(
			e.pos, o.pos, (own + other) * SHARE, 1.0 if e.id > o.id else -1.0
		)
		var gives: float = 0.5 if is_equal_approx(own, other) else BIG_K
		push += by * (1.0 if other > own or o.vel.length() < STANDS_MPS else gives)
	if push == Vector2.ZERO:
		return want
	var dir: Vector2 = push.normalized()
	for way: Vector2 in [dir, dir.orthogonal(), -dir.orthogonal()]:
		var to: Vector2 = e.pos + way * PROBE_M
		if pit.bounds.has_point(to) and map.clear_line(e.pos, to):
			return want - way * minf(want.dot(way), 0.0) + way * push.length() * GAIN
	return want
