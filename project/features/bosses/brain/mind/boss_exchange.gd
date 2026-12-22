class_name BossExchange
extends RefCounted
## One blow, from its tell to the end of its strike, and how Rivet met it (BossMind). Judged once,
## when the strike is over: nothing here is read while the blow can still be changed.

## A guard raised this few ticks before the blow met it is a try at the parry; one held longer
## is a block.
const PARRY_TRY: int = 30
## A walk out of the blow this far round the boss counts as leaving to that side (m).
const STEP_M: float = 0.8
## Rivet this close to the zone (m) had to answer it.
const NEAR_M: float = 0.9
## ParryTiming's window and the roll's last invulnerable tick: a press older than this when the
## blow falls was made for a blow that did not come.
const PARRY_LASTS: int = 8
const ROLL_LASTS: int = 14

var row: BossAttack
var began: int = 0
## The tick the strike began, -1 while he tells.
var struck: int = -1
## The tick the blow met Rivet or his guard, -1 = it met nothing.
var met_at: int = -1
var raised: int = -1
var rolled: int = -1
## Rivet could have been hit had he stood still.
var threat: bool = false
var parried: bool = false
var blocked: bool = false
var landed: bool = false
var _was_up: bool = false
var _roll_side: StringName = BossMemory.AWAY
var _from: Vector2 = Vector2.ZERO
var _to: Vector2 = Vector2.ZERO
var _blocks: int = 0


static func open(f: BossFight) -> BossExchange:
	var x: BossExchange = BossExchange.new()
	x.row = f.attack
	x.began = f.now()
	x._from = f.brain.seen.rel
	x._to = x._from
	x._blocks = f.brain.blocked
	x._was_up = f.brain.seen.guarding
	x.raised = x.began if x._was_up else -1
	return x


## Every tick of the tell and the strike.
func watch(f: BossFight, target: Vector2, target_r: float) -> void:
	var s: BossRead = f.brain.seen
	if s.guarding and not _was_up:
		raised = f.now()
	_was_up = s.guarding
	_to = target - f.body.pos
	if s.rolled and rolled < 0:
		rolled = f.now()
		_roll_side = side_of(_to, s.roll_dir, 0.5)
	if f.state == BossFight.State.ACTIVE and struck < 0:
		struck = f.now() - 1  # the window opened at the end of the last tick
	if f.locked or struck >= 0:
		threat = threat or BossZone.hits(row, f.origin, f.aim, target, target_r + NEAR_M)


## The strike is over (its window closed, or a parry cut it): what became of it.
func close(f: BossFight) -> void:
	var d: BossDefence = f.brain.defence
	parried = d != null and struck >= 0 and d.turned >= struck
	blocked = not parried and f.brain.blocked > _blocks
	landed = f.landed and not parried and not blocked
	met_at = f.now() if f.landed else -1


## He met it at all: a blow at nobody teaches nothing.
func counts() -> bool:
	return struck >= 0 and (threat or landed or parried or blocked)


## Ticks the tell stood still beyond its own length (a held beat, whoever held it).
func held() -> int:
	return maxi(struck - began - row.windup, 0) if struck >= 0 else 0


func answer() -> StringName:
	if parried:
		return BossMemory.PARRY
	if raised >= 0 and raised > rolled:
		var at: int = met_at if met_at >= 0 else struck
		return BossMemory.PARRY if at - raised <= PARRY_TRY + held() else BossMemory.BLOCK
	if rolled >= 0:
		return BossMemory.ROLL
	return BossMemory.TOOK if landed else BossMemory.STEP


## The side he left it to (a roll's own direction, else his walk round the boss).
func side() -> StringName:
	return _roll_side if rolled >= 0 else side_of(_from, _to - _from, STEP_M)


## On a held blow: did he press for the blow that did not come? &"" = he pressed nothing.
func beat() -> StringName:
	if held() <= 0:
		return &""
	var roll: bool = rolled >= 0 and rolled > raised
	var pressed: int = rolled if roll else raised
	if pressed < 0 or pressed <= began:
		return &""
	var late: int = ROLL_LASTS if roll else PARRY_LASTS
	return BossMemory.COUNT if struck - pressed >= late else BossMemory.RELEASE


## The side of `move` seen along `rel` (boss to Rivet), or AWAY when less than `least` of it goes
## across.
static func side_of(rel: Vector2, move: Vector2, least: float) -> StringName:
	if rel.length() < 0.01:
		return BossMemory.AWAY
	var across: float = rel.normalized().orthogonal().dot(move)
	if absf(across) < least:
		return BossMemory.AWAY
	return BossMemory.RIGHT if across > 0.0 else BossMemory.LEFT
