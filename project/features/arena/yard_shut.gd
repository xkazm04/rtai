class_name YardShut
extends RefCounted
## n45 (`--yard-shut-n45`): nobody leaves the yard of a boss fight, and no hut traps anybody.
## - The edge of the floor holds Rivet as it always held the boss: walking, rolling, thrown.
## - The gaps in the yard's upper wall are shut: their `door` stands as the wall beside it (a
##   prop's `boss_kind` in the station files).
## - The hut in the pit is not there (`boss_kind` "none"). Its door is 2 m, Servo 3.2 m and Krump
##   3 m wide; a door of 4 m was tried and the fight then stayed in the hut's corner.
## - No boss gets through a high wall. Servo did: a lunge or a vault goes to a fixed spot, what
##   holds him up makes its last steps longer (1 to 3 m), and those carried his middle between the
##   two ends of a door he does not fit, or over the wall itself.
## Only the arena's own boss fights (`--boss`). The gauntlet's, the quests' and the city's floors
## have plans and stations of their own and never come here.

const FLAG: String = "--yard-shut-n45"
const GONE: String = "none"
## The longest step of Rivet's own in one tick. From further out he walks back in (EASE_M a tick):
## Dent's car set him down there.
const STEP_M: float = 1.5
const EASE_M: float = 0.3
## A body this deep in a wall is not through it: the push-out's own slack.
const SLACK_M: float = 0.02

var edge: Rect2 = Rect2()
## The yard's high walls alone.
var high: ArenaWalls = ArenaWalls.new()
## Ticks the edge held Rivet, and ticks a wall held the boss.
var held: int = 0
var stopped: int = 0
var _boss: BossHook = null
var _last: Vector2 = Vector2.ZERO


## The stations as this boss's fight needs them, before walls, views and hooks read them.
static func dress(stations: ArenaStations, plan: ArenaPlan, boss: String) -> ArenaStations:
	if boss == "" or not LaunchArgs.on(FLAG):
		return stations
	var spec: BossSpec = BossSpec.shipped(StringName(boss))
	if spec != null and plan.area(String(spec.arena.area)) != null:
		for s: ArenaStation in stations.in_area(String(spec.arena.area)):
			s.props = props_for(s.props)
	return stations


static func props_for(props: Array[ArenaStation.Prop]) -> Array[ArenaStation.Prop]:
	var out: Array[ArenaStation.Prop] = []
	for p: ArenaStation.Prop in props:
		if p.boss_kind == GONE:
			continue
		if p.boss_kind != "":
			p.kind = p.boss_kind
		out.append(p)
	return out


## After the stage's hooks are set up: the yard of the boss who fights here, or null.
static func enrol(stage: ArenaStage) -> YardShut:
	if not LaunchArgs.on(FLAG):
		return null
	for h: ArenaHook in stage.hooks:
		var b: BossHook = h as BossHook
		if b != null and b.fight != null and not b.embedded:
			return YardShut.new(b, stage.walls)
	return null


func _init(boss: BossHook, walls: ArenaWalls) -> void:
	_boss = boss
	edge = boss.bounds
	_last = boss.fight.body.pos
	for i: int in walls.kinds.size():
		if walls.kinds[i] == "wall_high":
			high.boxes.append(walls.boxes[i])


## Last in the stage's tick, after everything that can move a body.
static func close(stage: ArenaStage) -> void:
	if stage.yard != null:
		stage.yard.step(stage)


## `p` inside the yard, for a body of radius `r`.
func inside(p: Vector2, r: float) -> Vector2:
	var inner: Rect2 = edge.grow(-r)
	var to: Vector2 = p.clamp(inner.position, inner.end)
	return to if p.distance_to(to) <= STEP_M else p.move_toward(to, EASE_M)


func step(stage: ArenaStage) -> void:
	var r: Fighter = stage.arena.rivet
	if not _rides(stage):
		var to: Vector2 = inside(r.pos, r.radius_m)
		held += int(to != r.pos)
		r.pos = to
	var b: Fighter = _boss.fight.body
	var at: Vector2 = kept(_last, b.pos, b.radius_m)
	stopped += int(at != b.pos)
	b.pos = at
	_last = at


## Where a boss who went `from` - `to` this tick ends: on his own side of every high wall, and
## never between two of them where he does not fit.
func kept(from: Vector2, to: Vector2, r: float) -> Vector2:
	if fits(to, r) and not high.blocks(from, to):
		return to
	var at: Vector2 = BodySettle.walk(from, to, r, high)
	return at if fits(at, r) or not fits(from, r) else from


func fits(p: Vector2, r: float) -> bool:
	return high.push_out(p, r - SLACK_M) == p


## Dent steers his car from its roof: the car carries him, not his feet.
static func _rides(stage: ArenaStage) -> bool:
	var g: GhostPilot = stage.pilot.ghosts if stage.pilot != null else null
	return g != null and g.dent != null and g.dent.riding()
