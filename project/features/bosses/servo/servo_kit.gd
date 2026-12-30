class_name ServoKit
extends RefCounted
## Servo's wider kit (n37; --boss-brain only, servo.json `duel.kit`): rows whose tell places the
## blow or his body, set once on the tell's first tick so what is drawn is what lands (d8).
## REACH (the pad slam): the ring is set ahead of him where Rivet's motion takes him, he stays.
## VAULT: he crouches, then leaps to a point past Rivet along the fixed aim and lands turned round.
## BACK (the break-off): he flies straight back through the tell, and a blow chains out of it.

const REACH: StringName = &"reach"
const VAULT: StringName = &"vault"
const BACK: StringName = &"back"
## The call row that sends `spit_drones` dive drones while he keeps fighting.
const SPIT: StringName = &"rack_spit"
## The vault's tell: he crouches for this share of it, then flies the rest.
const VAULT_FROM: float = 0.55

var kinds: Dictionary[StringName, StringName] = {}
var metres: Dictionary[StringName, float] = {}
var near: Dictionary[StringName, float] = {}
var spit_drones: int = 0
## The row flies him this tick (ServoFlight).
var flying: bool = false
## Tells placed, by row (telemetry).
var placed: Dictionary[StringName, int] = {}
## The tick the tell that is placed began on.
var _of: int = -1


## From servo.json `duel` (no `kit`: an empty one, the fight as before).
static func from_row(duel: Dictionary) -> ServoKit:
	var k: ServoKit = ServoKit.new()
	var kit: Dictionary = BossAttack.opt_object(duel, "kit")
	k.spit_drones = roundi(BossAttack.opt(kit, "spit_drones", 0.0))
	var rows: Dictionary = BossAttack.opt_object(kit, "rows")
	for id: Variant in rows.keys():
		var row: Dictionary = BossAttack.opt_object(rows, str(id))
		k.kinds[StringName(str(id))] = StringName(str(row.get("kind", "")))
		k.metres[StringName(str(id))] = BossAttack.opt(row, "m", 0.0)
		k.near[StringName(str(id))] = BossAttack.opt(row, "near_m", 0.0)
	return k


## The dive drones row `id` sends: spit_drones for the rack spit, -1 (the phase's wave) else.
static func drones_of(duel: ServoDuel, id: StringName) -> int:
	return duel.kit.spit_drones if duel != null and id == SPIT else -1


func kind(id: StringName) -> StringName:
	return kinds.get(id, &"")


## Every tick (ServoDuel.step, before the fight's own state step).
func step(f: BossFight, target: Vector2) -> void:
	flying = false
	if f.attack == null or not kinds.has(f.attack.id):
		return
	var k: StringName = kinds[f.attack.id]
	if f.state == BossFight.State.WINDUP and f.locked:
		var began: int = f.now() - f.t
		if began != _of:
			_of = began
			f.origin = spot(f, target)
			placed[f.attack.id] = placed.get(f.attack.id, 0) + 1
		var flies: bool = k == BACK or (k == VAULT and f.t >= roundi(f.attack.windup * VAULT_FROM))
		flying = flies
		if flies:
			f.body.pos += (f.origin - f.body.pos) / float(maxi(f.attack.windup - f.t, 1))
	elif f.state == BossFight.State.ACTIVE and f.t == 1 and k == VAULT:
		f.body.facing = -f.aim  # he comes down turned round


## Where the tell of his current row is set: the ring's centre, or where he flies to.
func spot(f: BossFight, target: Vector2) -> Vector2:
	var id: StringName = f.attack.id
	var m: float = metres[id]
	var vel: Vector2 = f.brain.seen.vel if f.brain != null else Vector2.ZERO
	var left: float = float(f.attack.windup - f.t) * SimClock.TICK_DT
	match kinds[id]:
		REACH:
			var ahead: float = (target + vel * left - f.body.pos).dot(f.aim)
			return f.body.pos + f.aim * clampf(ahead, minf(near[id], m), m)
		VAULT:
			var past: float = (target - f.body.pos).dot(f.aim) + m
			return f.body.pos + f.aim * maxf(past, 0.0)
		BACK:
			return f.body.pos - f.aim * m
	return f.origin


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_of)
