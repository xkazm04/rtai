class_name WarStomp
extends RefCounted
## n45 war-stomp (render only, `--war-stomp-n45`): the war machine's stomp is told by its leg. It
## sinks for LOAD of its tell, swings one foot up and leans out over the other, holds it there
## straining, and drops it in the last FALL ticks. Before, it stood still for the first half of the
## tell while a ring grew on the floor and a violet star stood on its body. Which tick does what
## is the simulation's (`EnemyAgent.timer`); reach, damage and timing are not touched here.

const FLAG: String = "--war-stomp-n45"
const ID: StringName = &"stomp"
## The sheet's rows: standing, the foot up, the sole down.
const STAND_ROW: int = 3
const UP_ROW: int = 0
## Shares of the tell: the knees give; then the foot is on its way up until UP.
const LOAD: float = 0.08
const UP: float = 0.34
## The foot falls in this many ticks, and the body springs back in this many after the blow.
const FALL: int = 5
const SPRING: float = 14.0
## The lean over the standing foot (radians), and how tall it stands: sunk, up, struck.
const LEAN: float = 0.3
const CREEP: float = 0.05
const SUNK: float = 0.9
const TALL: float = 1.07
const STRUCK: float = 0.84
const STRAIN: float = 0.012
## The standing foot's middle in the cell, px from the cell's middle; the 55 degree sheets were
## drawn with the other foot up.
const FOOT_P70: float = 32.0
const FOOT_P55: float = -54.0

## Tests force it (-1 = read the launch flags).
static var forced: int = -1


## How the body stands: the sheet's row, the lean (over the standing foot is plus), its height.
class Pose:
	extends RefCounted
	var row: int = STAND_ROW
	var lean: float = 0.0
	var tall: float = 1.0
	## Lean to the right on the screen (radians): the cannon's brace and kick.
	var tilt: float = 0.0


static func on() -> bool:
	return forced == 1 if forced >= 0 else LaunchArgs.on(FLAG)


## Is this machine's blow, told or just struck, its foot (not its cannon)?
static func stomps(mind: SquadMind) -> bool:
	return (
		mind != null
		and mind.walker != null
		and mind.walker.attack != null
		and mind.walker.attack.melee
	)


## The tell with `left` of its `span` ticks to go.
static func tell(left: int, span: int) -> Pose:
	var p: Pose = Pose.new()
	var t: float = 1.0 - float(left) / float(maxi(span, 1))
	if t < LOAD:
		p.tall = lerpf(1.0, SUNK, t / LOAD)
		return p
	p.row = UP_ROW
	var up: float = clampf((t - LOAD) / (UP - LOAD), 0.0, 1.0)
	up = 1.0 - (1.0 - up) * (1.0 - up)
	var held: float = clampf((t - UP) / (1.0 - UP), 0.0, 1.0)
	p.lean = LEAN * up + CREEP * held + STRAIN * held * sin(float(left) * 2.1)
	p.tall = lerpf(SUNK, TALL, up)
	if left <= FALL:
		var down: float = 1.0 - float(left) / float(FALL + 1)
		p.lean *= 1.0 - down * down
		p.tall = lerpf(TALL, 0.96, down * down)
	return p


## `age` ticks after the blow: the whole weight is down in it, then the legs push it back up.
static func struck(age: int, row: int) -> Pose:
	var p: Pose = Pose.new()
	p.row = row
	var k: float = clampf(float(age) / SPRING, 0.0, 1.0)
	p.tall = lerpf(STRUCK, 1.0, 1.0 - (1.0 - k) * (1.0 - k))
	return p


## The pose of a machine in its stomp or behind its cannon, or null (`row` = the row the sheet's own
## rule gives).
static func pose_of(mind: SquadMind, tick: int, row: int) -> Pose:
	if not on() or mind.walker == null or mind.walker.attack == null:
		return null
	if not stomps(mind):
		return WarShell.pose(mind, tick, row)
	var e: EnemyAgent = mind.agent
	if e.state == EnemyAgent.State.WINDUP:
		return tell(e.timer, e.arch.alt_telegraph_ticks)
	return struck(tick - e.shot_tick, row)


## Lays the pose on the card about its standing foot; the shadow stays flat on the floor.
static func bend(card: Sprite2D, shadow: Node2D, p: Pose) -> void:
	card.rotation = 0.0
	shadow.transform = Transform2D.IDENTITY
	if p == null:
		return
	var foot: float = FOOT_P55 if ViewMode.shared().art == "p55" else FOOT_P70
	if card.flip_h:
		foot = -foot
	var level: Transform2D = card.transform
	var sole: Vector2 = level * Vector2(foot, 0.0)
	var wide: float = lerpf(1.0, 1.0 / p.tall, 0.6)
	card.scale *= Vector2(wide, p.tall)
	card.rotation = p.lean * signf(foot) + p.tilt
	card.position += sole - card.transform * Vector2(foot, 0.0)
	shadow.transform = card.transform.affine_inverse() * level
