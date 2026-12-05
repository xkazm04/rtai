class_name BossBotStyle
extends RefCounted
## `--bot=boss --bot-style=<id>`: how the boss bot plays, so a boss's answers can be measured
## against each way of exploiting a fight (tools/bosses/numbers.mjs --styles=). kite: holds
## 14-20 m and shoots. orbit: circles at 7-10 m, shooting. turtle: guard up through every tell,
## shoots in the recoveries, never dodges. hug: stays inside 2.5 m behind the boss, shooting.
## duel: closes in and swings; blocks a blockable blow, parries a parryable one (--stance=on),
## dodges or rolls the rest. Reads only the sim, so a run replays.

const KITE: StringName = &"kite"
const ORBIT: StringName = &"orbit"
const TURTLE: StringName = &"turtle"
const HUG: StringName = &"hug"
const DUEL: StringName = &"duel"
const ALL: Array[StringName] = [KITE, ORBIT, TURTLE, HUG, DUEL]
## The band each style holds from the boss's centre (m); the default bot's is BossBot.HOLD_M.
const HOLD_M: Dictionary[StringName, float] = {KITE: 17.0, ORBIT: 8.5, TURTLE: 8.0}
## Hug and duel hold this far off the boss's skin.
const SKIN_M: float = 1.3
const KITE_FIRE_M: float = 24.0
const ORBIT_STRAFE: float = 1.0
## The duel bot swings when the boss's skin is this close, one press every SWING_EVERY ticks.
const SWING_M: float = 2.4
const SWING_EVERY: int = 8
## The guard goes up this many ticks before a parryable blow lands.
const PARRY_EARLY: int = 5

var id: StringName = &""


## The style `name` asks for, or null (the default bot).
static func named(name: String) -> BossBotStyle:
	if StringName(name) not in ALL:
		return null
	var s: BossBotStyle = BossBotStyle.new()
	s.id = StringName(name)
	return s


func hold_m(f: BossFight) -> float:
	return HOLD_M.get(id, f.body.radius_m + SKIN_M)


func fire_m() -> float:
	return KITE_FIRE_M if id == KITE else BossBot.FIRE_M


func strafe() -> float:
	return ORBIT_STRAFE if id == ORBIT else BossBot.STRAFE


## The duel bot fights with the blade; the turtle shoots only while the boss recovers.
func fires(f: BossFight) -> bool:
	if id == TURTLE:
		return f.state == BossFight.State.RECOVER or f.state == BossFight.State.DOWN
	return id != DUEL


## The bot stands up to this threat instead of dodging it (it guards or parries it).
func stands(f: BossFight, parry_on: bool) -> bool:
	if id == TURTLE:
		return true
	return id == DUEL and f.attack != null and (f.attack.blockable or parries(f, parry_on))


func parries(f: BossFight, parry_on: bool) -> bool:
	return id == DUEL and parry_on and f.attack != null and f.attack.parryable


## The guard's button is down this tick.
func guards(f: BossFight, parry_on: bool) -> bool:
	var threat: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	if id == TURTLE:
		return not fires(f)
	if id != DUEL or not threat or f.attack == null:
		return false
	if f.attack.blockable:
		return true
	var due: bool = f.state == BossFight.State.ACTIVE or f.tell_left() <= PARRY_EARLY
	return parries(f, parry_on) and due


## The melee press this tick (the duel bot in reach, between the boss's blows).
func swings(f: BossFight, me: Vector2, tick: int) -> bool:
	if id != DUEL or tick % SWING_EVERY != 0 or f.state == BossFight.State.DEFEATED:
		return false
	return me.distance_to(f.body.pos) - f.body.radius_m <= SWING_M


## The hug bot's move: to the spot behind the boss's back; every other style keeps `move`.
func steer(move: Vector2, f: BossFight, me: Vector2) -> Vector2:
	if id != HUG:
		return move
	var spot: Vector2 = f.body.pos - f.body.facing * (f.body.radius_m + SKIN_M)
	return (spot - me).limit_length(1.0)
