class_name KronkGuardDrop
extends RefCounted
## n45 (`--kronk-scrap-n45`, render only): Rivet has worked Kronk's guard open. He stands braced,
## cold iron, and hits glance off; then Rivet gets out of his blow and the brace falls. Until now
## only his colour came back. Now his body gives way: the trunk is thrown back off Rivet and sinks
## with a hitch, in the drawings he has for a parried blow (KronkTrunk.is_broken: the listing trunk,
## the stumbling legs). A parry reels him already, and a brace that runs out because nobody hits
## him is no work of Rivet's: neither shows this.

const TICKS: int = 32
## Thrown back within this many ticks, and home over the rest.
const FAST: int = 4
const BACK_PX: float = 40.0
const SINK_PX: float = 30.0
## The hitch: he catches himself once on the way home.
const HITCH_PX: float = 9.0
const HITCH_RATE: float = 0.62


## Ticks since his guard fell in a window Rivet earned, or -1.
static func age(f: BossFight) -> int:
	if f == null or not KronkGiveWay.on() or f.brain == null or f.brain.defence == null:
		return -1
	if f.state != BossFight.State.RECOVER or BossDuelState.window_left(f) <= 0:
		return -1
	if BossDuelState.parried_age(f) >= 0:
		return -1
	var since: int = f.now() - f.brain.defence.released
	return since if since >= 0 and since < TICKS else -1


## 0..1: how far he is thrown.
static func thrown(since: int) -> float:
	if since < 0:
		return 0.0
	if since < FAST:
		return float(since + 1) / float(FAST)
	var left: float = 1.0 - float(since - FAST) / float(TICKS - FAST)
	return left * left


## On top of his carriage: x, y = the trunk's lean (px), z = how far it sinks (px).
static func lean(f: BossFight, from_rivet: Vector2) -> Vector3:
	var since: int = age(f)
	var k: float = thrown(since)
	if k <= 0.0:
		return Vector3.ZERO
	var hitch: float = sin(float(since) * HITCH_RATE) * HITCH_PX * k
	return Vector3(from_rivet.x * BACK_PX * k, from_rivet.y * BACK_PX * k, SINK_PX * k + hitch)
