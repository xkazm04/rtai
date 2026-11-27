class_name SquadCoverHold
extends RefCounted
## n32 foes: a token-less ranged cop keeps the cover spot it took (squad.cover_hold "sticky", or
## --foe-cover=sticky) at every plan tick until an event names a reason to re-plan at once.
## "legacy" never takes a hold: the 12-tick re-pick of before, bit for bit.

const FLAG: String = "--foe-cover"
const KEEP: StringName = &""
const LOST: StringName = &"lost"
const NEAR: StringName = &"near"
const PANIC: StringName = &"panic"
const TOKEN: StringName = &"token"
const FAR: StringName = &"far"
## Sticky: a holder whose peek ended walks back to its hide only this close; farther, with a line,
## it strafes out its blind (n32 b3: those return walks were 86-92 % of the cover-walk ticks).
const RETURN_M: float = 3.0
## Sticky: a holder that does not walk back ends its blind this many ticks after the plan, as
## arriving at the hide does (n32 b5: a strafing cop otherwise sat out the whole BLIND_LIMIT).
const REST_TICKS: int = 12

var spot: Vector2 = Vector2.INF
## The box the spot hides behind and the faces searched when it was taken (the lost test).
var box: Rect2 = Rect2()
var boxes: Array[Rect2] = []
## The reason of the last re-plan and how many there were (read-only probes count them).
var last: StringName = KEEP
var events: int = 0


## The data value, unless the launch flag names one.
static func sticky(data: String) -> bool:
	var flag: String = LaunchArgs.value(FLAG)
	return (flag if flag != "" else data) == "sticky"


## KEEP while the hold stands, else the event that ends it.
static func reason(
	hold: SquadCoverHold, e: EnemyAgent, rivet: Vector2, panicked: bool
) -> StringName:
	if panicked:
		return PANIC
	if e.token:
		return TOKEN
	if FoeGait.urgent(false, e.pos.distance_to(rivet), e.arch):
		return NEAR
	if hold.spot.distance_to(rivet) > e.arch.attack_m:
		return FAR
	if not EnemySenses.covers(hold.spot, rivet, hold.box, hold.boxes):
		return LOST
	return KEEP


## Hold `at`, the spot best_cover chose from `faces` against `threat` for a body of `radius`.
func take(at: Vector2, threat: Vector2, radius: float, faces: Array[Rect2]) -> void:
	spot = at
	boxes = faces
	for r: Rect2 in faces:
		if EnemySenses.cover_spot(r, threat, radius) == at:
			box = r
			return


## Whether `e`, its peek over, walks back to `hide` (legacy, or no line: always).
static func walks_back(sticky_on: bool, e: EnemyAgent, hide: Vector2) -> bool:
	return not sticky_on or not e.sees or e.pos.distance_to(hide) <= RETURN_M


## The blind end `until` at a plan: sticky, a holder that does not walk back ends it REST_TICKS
## on, as arriving at its hide does (n32 b5); otherwise `until` as it was.
static func rest(pit: EnemyPit, e: EnemyAgent, hide: Vector2, until: int) -> int:
	if pit.tick >= until or walks_back(pit.roster.cover_sticky, e, hide):
		return until
	return mini(until, pit.tick + REST_TICKS)


func held() -> bool:
	return spot.is_finite()


func clear(why: StringName = KEEP) -> void:
	spot = Vector2.INF
	boxes = []
	if why != KEEP:
		last = why
		events += 1
