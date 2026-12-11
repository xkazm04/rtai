class_name KrumpShield
extends RefCounted
## The suit's medal shield (krump.json `shield`): a round of Rivet's that meets it never reaches
## him; it flies back toward where Rivet is heading, as a small enemy round (a roll passes it, the
## raised guard deflects it). The shield is up in every state but an attack's recovery (the punish
## window), a stance break and a transition, and only in the suit; it covers the front arc, so
## his back is always open. Shooting from range is answered by Rivet's own rounds; the blade and
## the punish windows are the way in. It sends back ONE round per `return_every_s`; the rounds
## that meet it in between ring off it and are gone (n37: a kiter's whole burst came back, 3 hp
## a round, and the shooting bots died of their own magazine six times a fight). Stepped by
## KrumpHook after the boss hook each tick.

## The weapon id a returned round carries; one Rivet's guard sent back is not turned again.
const ROUND: StringName = &"krump_medal"

var table: KrumpTable
## Rounds turned back so far, and the last one (views flash the medal there).
var reflected: int = 0
var last_tick: int = -1000000
var last_at: Vector2 = Vector2.ZERO
## Rounds that rang off it and were gone, and the tick the next one is sent back.
var swallowed: int = 0
var _next: int = 0


func _init(p_table: KrumpTable = KrumpTable.shipped()) -> void:
	table = p_table


## The shield is raised now.
static func up(f: BossFight, ejected: bool) -> bool:
	if ejected:
		return false
	return (
		f.state
		not in [
			BossFight.State.RECOVER,
			BossFight.State.DOWN,
			BossFight.State.TRANSITION,
			BossFight.State.DEFEATED,
		]
	)


## Turns back every round of Rivet's that would meet the raised shield in its next tick of
## flight. `vel` is Rivet's velocity (m/s; the return leads it). Returns how many it turned.
func step(arena: CombatArena, f: BossFight, ejected: bool, vel: Vector2) -> int:
	if not up(f, ejected):
		return 0
	var n: int = 0
	for s: Shot in arena.shots:
		if not s.from_rivet or s.weapon == ROUND:
			continue
		var at: Vector2 = meets(f.body, s)
		if at == Vector2.INF:
			continue
		if f.now() < _next and f.brain != null:  # n37: one round a beat, the duel only
			_swallow(s, at)
			continue
		_next = f.now() + table.shield_every
		_turn(arena, f, s, at, vel)
		n += 1
	if n > 0:
		reflected += n
		last_tick = f.now()
	return n


## Where `s` meets the shield within its next tick of flight, or INF (a miss, or his back).
func meets(body: Fighter, s: Shot) -> Vector2:
	var r: float = body.radius_m + table.shield_reach_m
	var at: Vector2 = s.pos
	if s.pos.distance_to(body.pos) > r:
		var to: Vector2 = s.pos + s.vel * SimClock.TICK_DT
		var k: float = Geometry2D.segment_intersects_circle(s.pos, to, body.pos, r)
		if k < 0.0:
			return Vector2.INF
		at = s.pos.lerp(to, k)
	var from: Vector2 = -s.vel.normalized() if s.vel.length() > 0.01 else at - body.pos
	return at if body.facing.dot(from.normalized()) >= table.shield_dot else Vector2.INF


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(reflected)
	out.put_32(swallowed)
	out.put_32(_next)


## The round stops on the medal: no damage, no flight left (the arena drops it next tick).
func _swallow(s: Shot, at: Vector2) -> void:
	s.pos = at
	s.vel = Vector2.ZERO
	s.from_rivet = false
	s.weapon = ROUND
	s.spec = null
	s.damage = 0.0
	s.left_m = 0.0
	swallowed += 1
	last_at = at


func _turn(arena: CombatArena, f: BossFight, s: Shot, at: Vector2, vel: Vector2) -> void:
	var r: Fighter = arena.rivet
	var flight: float = at.distance_to(r.pos) / table.shield_mps
	var aim: Vector2 = r.pos + vel * flight * table.shield_lead_k - at
	s.pos = at
	s.origin = at
	s.vel = (aim.normalized() if aim.length() > 0.01 else -f.body.facing) * table.shield_mps
	s.from_rivet = false
	s.shooter_id = f.body.id
	s.weapon = ROUND
	s.spec = null
	s.size = Shot.SMALL
	s.charged = false
	s.damage = table.shield_damage
	s.left_m = table.shield_range_m
	s.trail = PackedVector2Array()
	last_at = at
