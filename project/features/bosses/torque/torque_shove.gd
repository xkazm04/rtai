class_name TorqueShove
extends RefCounted
## n40 duel (DuelN40): Torque's point-blank shove from his guard (torque.json `shove`; the n37
## call: "a point-blank shove from his guard if a gun-hugger should pay more"). A Rivet who stands
## at arm's length in front of the raised forearms and keeps firing into them took nothing from
## him in 150 s (the frame-perfect hugger dodges every told blow). Now, once the ward has turned
## `after` of his rounds inside `within_s` (the sparks off the steel are the warning) and Rivet
## stands within `reach_m` of his skin in front, both forearms drive out: a short told blow from
## the guard (`attack`, a row in the bosses.json keys) that throws Rivet `knock_m` out of point-
## blank. The guard takes it and a timed parry turns it like any quick blow; a step out of reach
## before the rounds pile up never meets it. Once per `cd_s`. Without the block he fights as ever.
## The tell is footwork too: through the tuck he rocks `back_m` back off Rivet (a boxer's push-off),
## so at point-blank the two bodies part and the tucked forearms show before they drive.

const ID: StringName = &"guard_shove"
const WHY: StringName = &"shove"

## The blow; null = the shove is off (no flag, or no block).
var attack: BossAttack = null
var count: int = 0
var after: int = 2
var within: int = 60
var reach_m: float = 1.6
var cd: int = 180
var back_m: float = 0.0
var _streak: int = 0
var _last: int = -1000000
var _seen: int = 0
var _ready: int = 0


## The shipped block under the flag, else an off shove.
static func from_flags() -> TorqueShove:
	var s: TorqueShove = TorqueShove.new()
	if DuelN40.on():
		var t: DataTable = DataTable.open(TorqueTuning.TABLE, TorqueTuning.SCHEMA)
		s.setup(t, t.object(t.raw, "shove"))
	return s


func setup(t: DataTable, row: Dictionary) -> void:
	if row.is_empty():
		return
	after = maxi(roundi(t.num(row, "after")), 1)
	within = BossAttack.ticks(t.num(row, "within_s"))
	reach_m = t.num(row, "reach_m")
	cd = BossAttack.ticks(t.num(row, "cd_s"))
	back_m = BossAttack.opt(row, "back_m", 0.0)
	attack = BossAttack.from_row(t, String(ID), t.object(row, "attack"))


func on() -> bool:
	return attack != null


## His idle step under the brain, before the breath and the picker: true = the shove's tell
## began this tick (the step is spent).
func step(f: BossFight, ward: TorqueWard, read: BossRead) -> bool:
	if attack == null:
		return false
	_count(f.now(), ward.turned)
	if f.now() < _ready or _streak < after or not ward.up:
		return false
	if read.dist - f.body.radius_m > reach_m:
		return false
	f.begin(attack, f.body.pos + read.rel)
	if f.brain != null:
		f.brain.why = WHY
		f.brain.picks[WHY] = (f.brain.picks[WHY] if f.brain.picks.has(WHY) else 0) + 1
		f.brain.chain_from = &""
	_ready = f.now() + cd
	_streak = 0
	count += 1
	return true


## Every tick (TorqueDuel.watch): through the shove's tell, before its aim locks, he rocks back.
func tell_step(f: BossFight) -> void:
	if attack == null or f.state != BossFight.State.WINDUP or f.attack != attack or f.locked:
		return
	if f.brain == null or f.brain.seen.dist < 0.01:
		return
	var span: int = maxi(attack.windup - attack.lock, 1)
	f.body.pos -= f.brain.seen.rel / f.brain.seen.dist * (back_m / float(span))


## Rounds the ward turned since the last look, as a streak that lapses after `within` ticks.
func _count(now: int, turned: int) -> void:
	if turned == _seen:
		return
	_streak = (_streak if now - _last <= within else 0) + (turned - _seen)
	_seen = turned
	_last = now


func write_state(out: StreamPeerBuffer) -> void:
	if attack == null:
		return
	out.put_32(count)
	out.put_32(_streak)
	out.put_32(_ready)
