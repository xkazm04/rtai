class_name BossBotStyle
extends RefCounted
## `--bot=boss --bot-style=<id>`: how the boss bot plays, so a boss's answers can be measured
## against each way of exploiting a fight (tools/bosses/numbers.mjs --styles=). kite: holds
## 14-20 m and shoots. orbit: circles at 7-10 m, shooting. turtle: guard up through every tell,
## shoots in the recoveries, never dodges. hug: stays inside 2.5 m behind the boss, shooting.
## duel: a duellist (BossBotDuel, once BossBot binds the stage): in the boss's face, swinging
## between his blows; a blow that will reach him is parried when it can be (--stance=on, most of
## the time), blocked when the guard can pay for it, else dodged or rolled by the bot's own
## dodge; an add in reach is fought first. Reads only the sim, so a run replays.

const KITE: StringName = &"kite"
const ORBIT: StringName = &"orbit"
const TURTLE: StringName = &"turtle"
const HUG: StringName = &"hug"
const DUEL: StringName = &"duel"
const PRESS: StringName = &"press"
const ALL: Array[StringName] = [KITE, ORBIT, TURTLE, HUG, DUEL, PRESS]
## The band each style holds from the boss's centre (m); the default bot's is BossBot.HOLD_M.
const HOLD_M: Dictionary[StringName, float] = {KITE: 17.0, ORBIT: 8.5, TURTLE: 8.0}
## Hug holds this far off the boss's skin.
const SKIN_M: float = 1.3
const KITE_FIRE_M: float = 24.0
const ORBIT_STRAFE: float = 1.0
## The unbound duel bot swings when the boss's skin is this close, every SWING_EVERY ticks.
const SWING_M: float = 2.4
const SWING_EVERY: int = 8
## The unbound duel bot's guard goes up this many ticks before a parryable blow lands.
const PARRY_EARLY: int = 5

var id: StringName = &""
## The duellist's read of the fight (BossBot.bind gives it the stage); null = the simple rules.
var duel: BossBotDuel = null


## The style `name` asks for, or null (the default bot). BossBot hands in the stage and the
## fight's hook once it has found them: the duel style reads the fight through them.
static func named(name: String, stage: ArenaStage = null, hook: BossHook = null) -> BossBotStyle:
	if StringName(name) not in ALL:
		return null
	var s: BossBotStyle = BossBotStyle.new()
	s.id = StringName(name)
	if s.id == DUEL and stage != null and hook != null:
		s.duel = BossBotDuel.of(stage, hook)
	return s


func hold_m(f: BossFight) -> float:
	if duel != null:
		return duel.hold_m(f)
	return HOLD_M.get(id, f.body.radius_m + SKIN_M)


func fire_m() -> float:
	return KITE_FIRE_M if id == KITE else BossBot.FIRE_M


func strafe() -> float:
	if duel != null:
		return BossBotDuel.STRAFE
	return ORBIT_STRAFE if id == ORBIT else BossBot.STRAFE


## The fire button is free this tick. The turtle shoots only while the boss recovers; the duel
## bot holds it to chain a drawn blade in reach, or shoots while it closes a long gap.
func fires(f: BossFight) -> bool:
	if id == TURTLE:
		return f.state == BossFight.State.RECOVER or f.state == BossFight.State.DOWN
	if duel != null:
		return duel.fires(f)
	return id != DUEL


## The bot stands up to this threat instead of dodging it (it guards or parries it).
func stands(f: BossFight, parry_on: bool) -> bool:
	if id == TURTLE:
		return true
	if duel != null:
		return duel.stands(f)
	return id == DUEL and f.attack != null and (f.attack.blockable or parries(f, parry_on))


func parries(f: BossFight, parry_on: bool) -> bool:
	return id == DUEL and parry_on and f.attack != null and f.attack.parryable


## The guard's button is down this tick.
func guards(f: BossFight, parry_on: bool) -> bool:
	var threat: bool = f.state == BossFight.State.WINDUP or f.state == BossFight.State.ACTIVE
	if id == TURTLE:
		return not fires(f)
	if duel != null:
		return duel.guards(f)
	if id != DUEL or not threat or f.attack == null:
		return false
	if f.attack.blockable:
		return true
	var due: bool = f.state == BossFight.State.ACTIVE or f.tell_left() <= PARRY_EARLY
	return parries(f, parry_on) and due


## The melee press this tick (the duel bot in reach, between the boss's blows). BossBot calls it
## first each tick: the duellist reads the fight here.
func swings(f: BossFight, me: Vector2, tick: int) -> bool:
	if duel != null:
		return duel.swings(f, tick)
	if id != DUEL or tick % SWING_EVERY != 0 or f.state == BossFight.State.DEFEATED:
		return false
	return me.distance_to(f.body.pos) - f.body.radius_m <= SWING_M


## The hug bot's move: to the spot behind the boss's back; the duellist turns on an add in
## reach; every other style keeps `move`.
func steer(move: Vector2, f: BossFight, me: Vector2) -> Vector2:
	if duel != null:
		return duel.steer(move, me)
	if id != HUG:
		return move
	var spot: Vector2 = f.body.pos - f.body.facing * (f.body.radius_m + SKIN_M)
	return (spot - me).limit_length(1.0)
