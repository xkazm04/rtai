class_name KronkMagnet
extends RefCounted
## The magnet as a thing Rivet works on (docs/bosses/kronk.md "The magnet"). While a slam has it
## in the ground it is an arena body at the slam's ring for stuck_ticks: every weapon hits it.
## What it takes is passed on to Kronk's own hp and stance (hp_k: a dodged slam 10 m from him is
## still an opening), and it adds up: after jam_hp the magnet is jammed for jam_ticks, and the
## rows that need it (the slams, the pull, the hurl) are off until it clears. He must come in
## and fight with the claw, the sweep and his feet. KronkHook moves the body in and out of the
## arena's hostiles and lands the passed-on damage; this class keeps the state (the hash).

const ID: int = 9590
## The body never dies: its hp only measures what a hit took.
const HP: float = 1000000.0

var tuning: KronkTuning
var body: Fighter
var stuck: bool = false
## Damage taken toward the next jam.
var jam: float = 0.0
## The tick the jam clears (-1 = never jammed).
var jammed_until: int = -1
var jams: int = 0
var hits: int = 0
## All the damage it has taken (telemetry).
var taken: float = 0.0
## The tick of the last hit on it (views: sparks), -1 before the first.
var hit_tick: int = -1
## It has stepped under --boss-brain (KronkMoves hashes it only then).
var used: bool = false


func _init(p_tuning: KronkTuning = KronkTuning.shipped()) -> void:
	tuning = p_tuning
	body = Fighter.make(Fighter.Kind.GUARD, ID, Vector2.ZERO, HP)
	body.radius_m = tuning.magnet_radius_m
	body.brain_owned = true
	body.machine = true  # steel: sparks, never red


## Every tick: the magnet is in the ground through a reach attack's active window and the first
## stuck_ticks of its recovery, at the ring.
func step(f: BossFight) -> void:
	if f.brain == null:  # the duel only: without --boss-brain the fight is the base's
		return
	used = true
	var a: BossAttack = f.attack
	var slam: bool = a != null and a.id in tuning.reach_attacks
	var down: bool = f.state == BossFight.State.ACTIVE
	down = down or (f.state == BossFight.State.RECOVER and f.t < tuning.magnet_stuck_ticks)
	stuck = slam and down
	if stuck:
		body.pos = f.origin
	if jammed(f.now()):
		for id: StringName in tuning.magnet_rows:
			var ready: int = f.ready_at.get(id, 0)
			f.ready_at[id] = maxi(ready, jammed_until)


func jammed(now: int) -> bool:
	return now < jammed_until


## KronkHook: a hit took `amount` from the stuck magnet at tick `now`. Returns the hp to pass on
## to Kronk.
func take(amount: float, now: int) -> float:
	body.hp = HP
	if amount <= 0.0:
		return 0.0
	hits += 1
	taken += amount
	hit_tick = now
	jam += amount
	if jam >= tuning.magnet_jam_hp:
		jam = 0.0
		jams += 1
		jammed_until = now + tuning.magnet_jam_ticks
	return amount * tuning.magnet_hp_k


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(jam)
	out.put_32(jammed_until)
	out.put_32(hits)
