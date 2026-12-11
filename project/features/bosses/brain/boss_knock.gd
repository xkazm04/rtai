class_name BossKnock
extends RefCounted
## --boss-brain, opt-in per attack row (bosses.json `knock_m`; absent = no knock, as before): a
## blow of the boss that costs Rivet health also throws him: `knock_m` metres, away from the
## ring's centre for a circle and along the aim for anything else, eased out over TICKS (the
## slide Rivet's own blade gives a foe). A blow the guard took throws him by the share of its
## damage that got through (never under SHARE_MIN); a parried or rolled blow costs nothing and
## throws nothing. A wall stops the slide. BossBrain steps it each tick; hashed with the brain.

const TICKS: int = 10
const SHARE_MIN: float = 0.3

## Metres Rivet still has to slide.
var left: Vector2 = Vector2.ZERO
var thrown: int = 0
var _hp: float = -1.0
var _landed: bool = false


## Once per tick, before the fight steps: sees last tick's blow land, then slides Rivet.
func step(f: BossFight, rivet: Fighter, walls: ArenaWalls) -> void:
	var a: BossAttack = f.attack
	var fresh: bool = f.landed and not _landed
	if fresh and a != null and a.knock_m > 0.0 and _hp >= 0.0 and rivet.hp < _hp and rivet.alive():
		left = way(f, a, rivet.pos) * a.knock_m * share(_hp - rivet.hp, a.damage)
		thrown += 1
	_landed = f.landed
	_hp = rivet.hp
	if left == Vector2.ZERO:
		return
	var d: Vector2 = left * minf(2.0 / float(TICKS), 1.0)
	if walls != null and walls.blocks(rivet.pos, rivet.pos + d):
		left = Vector2.ZERO
		return
	rivet.pos += d
	left = left - d if (left - d).length() >= 0.01 else Vector2.ZERO


## The way a blow throws somebody standing at `at`: out of a ring, down a lane or a cone.
static func way(f: BossFight, a: BossAttack, at: Vector2) -> Vector2:
	var out: Vector2 = at - f.origin if a.shape == BossAttack.Shape.CIRCLE else f.aim
	return out.normalized() if out.length() > 0.01 else f.aim


## How much of the throw a blow that cost `lost` of its `damage` keeps.
static func share(lost: float, damage: float) -> float:
	return clampf(lost / maxf(damage, 0.01), SHARE_MIN, 1.0)


## Nothing until a blow has thrown him: a boss with no `knock_m` row hashes as it always did.
func write_state(out: StreamPeerBuffer) -> void:
	if thrown > 0:
		out.put_float(left.x)
		out.put_float(left.y)
