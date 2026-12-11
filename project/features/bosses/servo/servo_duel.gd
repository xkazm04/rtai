class_name ServoDuel
extends RefCounted
## Servo under `--boss-brain` (docs/bosses/servo.md section 8, servo.json `duel`): he stops running
## away. The row's phases are swapped for the rotor blows (swipe, backhand, spin, hop, the led dash;
## the swarm rows stay as his answer to range and cover), his hp and stance are the duel's (the
## blade chains of --duel-kit bite four times as fast as the single swing he was tuned for), and a
## blade chain that has just bitten him is answered at once with the spin (the shove), gap or not.
## A swipe lunges: he slides along its fixed aim through the tell, so backing off is no dodge. The
## spin outlasts a roll: BossFight holds any blow met by i-frames, so it lands as the roll ends.
## ServoMoves makes one only with the flag on: with it off none of this is read and the fight is
## today's.

## What an attack id asks of the swarm (ServoMoves.active_step, ServoDraw.tells).
const WAVE: StringName = &"wave"
const DIVES: StringName = &"dives"
const CARPET: StringName = &"carpet"
const CALLS: Dictionary[StringName, StringName] = {
	&"scan_drop": WAVE,
	&"swarm_call": WAVE,
	&"kamikaze": DIVES,
	&"dive_call": DIVES,
	ServoKit.SPIT: DIVES,
	&"package_carpet": CARPET,
	&"carpet_call": CARPET,
}

var hp: float = 0.0
var phases: Array[Array] = []
var stance: Dictionary = {}
var shove_attack: StringName = &""
var shove_hp: float = 0.0
var shove_within_m: float = 0.0
## The share of the shove level kept each tick (from half_life_s).
var shove_keep: float = 0.0
## Row id -> the most metres he slides through its tell, and how short of Rivet he stops.
var lunge: Dictionary[StringName, float] = {}
var lunge_standoff_m: float = 0.0
## Inside this he stands his ground between attacks (no strafe).
var stand_m: float = 0.0
## Degrees a second he pivots in the air on top of his standing turn (0 = none).
var air_turn_dps: float = 0.0
## n37: the rows whose tell places the blow or his body (the slam, the vault, the break-off).
var kit: ServoKit = ServoKit.new()
## n37: between blows close in he steps on planted feet instead of standing (servo.json footwork).
var footwork: ServoFootwork = ServoFootwork.new()
## n37: a parried pad's rotor chokes and the rows it leads wait (servo.json stutter).
var stutter: ServoStutter = ServoStutter.new()
var errors: Array[String] = []
## Spins started by the shove (telemetry).
var shoves: int = 0
var _heat: float = 0.0
var _hp_seen: float = -1.0
## The tick the attack whose lunge is set began on.
var _lunge_of: int = -1


## The duel applied to `f`, or null with --boss-brain off (ServoMoves.bind).
static func enrol(f: BossFight) -> ServoDuel:
	if not LaunchArgs.on(BossBrain.FLAG):
		return null
	var d: ServoDuel = shipped()
	d.apply(f)
	return d


static func shipped() -> ServoDuel:
	return from_table(DataTable.open(ServoTuning.TABLE, ServoTuning.SCHEMA))


static func from_table(t: DataTable) -> ServoDuel:
	var d: ServoDuel = ServoDuel.new()
	var row: Dictionary = t.object(t.raw, "duel")
	d.hp = t.num(row, "hp")
	for list: Variant in t.array(row, "phases"):
		var ids: Array[StringName] = []
		for id: Variant in list if list is Array else []:
			ids.append(StringName(str(id)))
		d.phases.append(ids)
	d.stance = t.object(row, "stance").duplicate()
	var shove: Dictionary = t.object(row, "shove")
	d.shove_attack = StringName(t.text(shove, "attack"))
	d.shove_hp = t.num(shove, "hp")
	d.shove_within_m = t.num(shove, "within_m")
	d.shove_keep = pow(0.5, SimClock.TICK_DT / maxf(t.num(shove, "half_life_s"), 0.01))
	d.stand_m = t.num(row, "stand_m")
	d.air_turn_dps = BossAttack.opt(row, "air_turn_dps", 0.0)
	d.kit = ServoKit.from_row(row)
	d.footwork = ServoFootwork.from_row(row)
	d.stutter = ServoStutter.from_row(row)
	var slide: Dictionary = t.object(row, "lunge")
	d.lunge_standoff_m = t.num(slide, "standoff_m")
	var rows: Dictionary = t.object(slide, "rows")
	for id: Variant in rows.keys():
		d.lunge[StringName(str(id))] = t.num(rows, str(id))
	d.errors = t.errors()
	return d


## What `attack` asks of the swarm (WAVE, DIVES, CARPET), or &"" for a blow of his own body.
static func call_of(attack: StringName) -> StringName:
	return CALLS.get(attack, &"")


## Once, before the fight starts and before his stance is enrolled: the duel's hp, stance and
## per-phase attack lists replace the row's on this fight's own spec.
func apply(f: BossFight) -> void:
	if not errors.is_empty():
		Log.warn("bosses", "servo duel: %s" % ", ".join(errors))
		return
	f.spec.hp = hp
	f.body.max_hp = hp
	f.body.hp = hp
	f.spec.stance = stance
	for i: int in mini(phases.size(), f.spec.phases.size()):
		var ids: Array[StringName] = []
		ids.assign(phases[i])
		f.spec.phases[i].attacks = ids


## Every tick (ServoMoves.tick, before the fight's own state step): the lunge and the shove.
func step(f: BossFight, target: Vector2) -> void:
	_slide(f, target)
	kit.step(f, target)
	stutter.step(f)
	_shove(f, target)


## Between attacks with Rivet inside stand_m: he turns to face him and keeps his feet (n37: steps
## in his footwork's rhythm, or holds his ground without one). True when that was his move
## (ServoMoves.brain_step then skips the engine's walk and strafe).
func stands(f: BossFight, brain: BossBrain) -> bool:
	if brain.seen.dist > stand_m or brain.mover.lunging():
		return false
	if brain.seen.dist > 0.01:
		brain.mover.face(f, brain, brain.seen.rel / brain.seen.dist)
	@warning_ignore("return_value_discarded")
	footwork.step(f, brain.seen)
	return true


## n37: carried by his rotors in the gap-closing dash he banks round to face where he flies
## (air_turn_dps on top of the standing turn BossBrainMoves just made).
func pivot(f: BossFight, brain: BossBrain) -> void:
	if air_turn_dps <= 0.0 or not brain.mover.lunging() or brain.seen.dist <= 0.01:
		return
	f.body.facing = BossTurn.rotate(f.body.facing, brain.seen.rel / brain.seen.dist, air_turn_dps)


## A lunging row's tell: once it is locked, the zone's origin is set ahead along the fixed aim
## (to stand lunge_standoff_m short of where Rivet's motion takes him by the tell's end, at most
## the row's metres), and he slides there by the end of the tell. What is drawn is where it lands.
func _slide(f: BossFight, target: Vector2) -> void:
	if f.state != BossFight.State.WINDUP or not f.locked or not lunge.has(f.attack.id):
		return
	var began: int = f.now() - f.t
	if began != _lunge_of:
		_lunge_of = began
		var vel: Vector2 = f.brain.seen.vel if f.brain != null else Vector2.ZERO
		var left: float = float(f.attack.windup - f.t) * SimClock.TICK_DT
		var ahead: float = (target + vel * left - f.body.pos).dot(f.aim) - lunge_standoff_m
		f.origin = f.body.pos + f.aim * clampf(ahead, 0.0, lunge[f.attack.id])
	f.body.pos += (f.origin - f.body.pos) / float(maxi(f.attack.windup - f.t, 1))


## The hp Rivet took from him close in adds up and halves every half-life; past shove_hp, between
## attacks, he starts the shove attack at once.
func _shove(f: BossFight, target: Vector2) -> void:
	var lost: float = maxf(_hp_seen - f.body.hp, 0.0) if _hp_seen >= 0.0 else 0.0
	_hp_seen = f.body.hp
	var near: bool = f.body.pos.distance_to(target) <= shove_within_m
	_heat = _heat * shove_keep + (lost if near else 0.0)
	if _heat < shove_hp or not near or f.state != BossFight.State.IDLE or f.dazed > 0:
		return
	var a: BossAttack = f.spec.attacks.get(shove_attack)
	if a == null or not f.spec.phases[f.phase].attacks.has(a.id):
		return
	if f.now() < f.ready_at.get(a.id, 0):
		return
	_heat = 0.0
	shoves += 1
	f.begin(a, target)


## How far Rivet's motion carries the mark of a led swarm call (zero without a brain or a lead).
static func lead(f: BossFight) -> Vector2:
	if f.brain == null or f.attack == null:
		return Vector2.ZERO
	return f.brain.seen.vel * (f.attack.lead * SimClock.TICK_DT)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(_heat)
	out.put_32(shoves)
	out.put_32(_lunge_of)
	kit.write_state(out)
	footwork.write_state(out)
	stutter.write_state(out)
