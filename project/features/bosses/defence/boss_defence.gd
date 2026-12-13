class_name BossDefence
extends RefCounted
## One guard per main duel. Only real contact can earn a riposte. The next swing still has to
## face and reach the boss (BossFinish). A bruise to poise counts once per tick, even for pellets.

const FLAG: String = "--defence-pays"
const NEVER: int = -1000000

var row: BossDefenceTable.Row
## n39 unify: what the boss answers himself under --duel-stack (null: this layer owns it all).
var own: BossDefenceOwn = null
var braced: bool = false
var earned: int = NEVER
var glanced: int = NEVER
var raised: int = NEVER
var released: int = NEVER
var struck: int = NEVER
## The tick of Rivet's last timed parry of his blow, perfect or not (BossDuelState.parried_age).
var turned: int = NEVER
var riposte: bool = false
var perfect_parries: int = 0
var perfect_dodges: int = 0
var ripostes: int = 0
var braces: int = 0
var deflections: int = 0
var _id: int
var _contacts: int = 0
var _last: int = NEVER
var _touch: bool = false
var _pending: bool = false
var _roll_age: int = -1
var _dodge: bool = false
var _fresh: bool = false
var _cut: bool = false
var _aimed: bool = false


## A boss-only arena may not have asked for the global stance experiment. Give it the same
## guard timing and finishers locally. No effect on ordinary encounters or brain-off runs.
static func enrol(arena: CombatArena, f: BossFight) -> void:
	if f.brain == null or not LaunchArgs.on(BossBrain.FLAG) or not LaunchArgs.on(FLAG):
		return
	var cfg: BossDefenceTable.Row = BossDefenceTable.shipped().rows.get(f.spec.id)
	if cfg == null:
		return
	if arena.duel == null:
		arena.duel = Duel.make(true, false)
	elif arena.duel.stance == null:
		arena.duel.stance = StanceBook.new()
	f.brain.defence = BossDefence.new(cfg, f.body.id)
	f.brain.defence.own = BossDefenceOwn.of(f.spec.id)
	arena.duel.brace = f.brain.defence.absorb


func _init(cfg: BossDefenceTable.Row, id: int) -> void:
	row = cfg
	_id = id


## The first tick of recovery still reaches the boss's own parry listeners.
static func rebuffed(f: BossFight) -> bool:
	return f.brain != null and f.brain.defence != null and f.brain.defence._pending


## The duel asks before a contact can deal damage, stun or push.
func absorb(id: int) -> bool:
	if id != _id or not braced:
		return false
	_touch = true
	return true


func contact(blade: bool = false) -> void:
	_touch = true
	_cut = _cut or (blade and (_pending or riposte))


## Keep a press during the parry's recovery tick. If the aim just missed the cone at startup,
## a fresh blade can still prove itself by actually striking this boss during the opening.
func follow_up(swung: bool, aimed: bool) -> bool:
	if not (_pending or riposte):
		return aimed
	_fresh = _fresh or swung
	_aimed = _aimed or aimed or (_fresh and _cut)
	_cut = false
	return _aimed


func watch(motion: PlayerMotion) -> void:
	var tick: int = roundi(motion.roll_progress() * motion.roll_ticks) - 1
	_roll_age = tick - motion.iframe_from if tick <= motion.iframe_to else -1


## BossBlow calls only on the first frame a live attack touches an invulnerable body.
func evaded(f: BossFight) -> void:
	if _roll_age < 0 or f.brain.finish.active():
		return
	lower(f)
	if perfect(null, true):
		perfect_dodges += 1
		@warning_ignore("return_value_discarded")
		_earn(f, true)


## A normal parry still costs the boss stance and lowers his guard.
func parried(f: BossFight, timing: ParryTiming) -> bool:
	lower(f)
	turned = f.now()
	if not perfect(timing, false):
		return false
	perfect_parries += 1
	return _earn(f, false)


## THE one place a boss duel decides that a parry (`timing`) or a roll was perfectly timed
## (n39: the rivet lane points this at the single definition; nothing else here judges it).
func perfect(timing: ParryTiming, dodge: bool) -> bool:
	if dodge:
		return _roll_age >= 0 and _roll_age < row.dodge_ticks
	return timing != null and timing.fresh(row.parry_ticks)


## Before stance settles, after the arena's contacts. Return the wear for the stance book.
func step(arena: CombatArena, f: BossFight) -> float:
	var touched: bool = _touch
	_touch = false
	var theirs: bool = own != null and own.step(f, self, touched)
	if _pending:
		if _dodge or f.now() > earned:
			_open(arena, f)
		return 0.0
	if f.state in [BossFight.State.DOWN, BossFight.State.DEFEATED, BossFight.State.TRANSITION]:
		lower(f)
		return 0.0
	riposte = false
	if theirs:  # his own stance block answers: a stream he owns, or a window Rivet earned
		lower(f)
		return 0.0
	if f.now() - _last > row.gap_ticks or (not touched and _clean_miss(arena.rivet, f)):
		lower(f)
	if not touched:
		return 0.0
	if braced:
		glanced = f.now()
		deflections += 1
	elif own == null or own.counts(f):
		_contacts = _contacts + 1 if f.now() - _last <= row.gap_ticks else 1
		if _contacts >= (own.row.brace_hits if own != null else row.brace_hits):
			braced = true
			raised = f.now()
			braces += 1
			f.dazed = 0
	_last = f.now()
	return row.wear if own == null or braced or own.counts(f) else 0.0


func finish(arena: CombatArena, f: BossFight) -> void:
	if not riposte:
		return
	riposte = false
	struck = f.now()
	ripostes += 1
	arena.duel.stance.tally.finished.emit(f.body, f.body.pos)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_contacts)
	out.put_32(_last)
	out.put_32(earned)
	out.put_u8(int(_pending) | int(_dodge) << 1 | int(braced) << 2)
	out.put_u8(int(_touch) | int(riposte) << 1)
	out.put_u8(int(_fresh) | int(_cut) << 1 | int(_aimed) << 2)
	if own != null:
		own.write_state(out)


## An honest block or a pause lets a player start attacking again, without a free finisher.
func lower(f: BossFight) -> void:
	if braced:
		released = f.now()
	braced = false
	_contacts = 0


## Step around a swing and turn back in time. Trading into his armour during the live frames
## doesn't count, nor does a harmless summon or a miss on the far side of the arena.
func _clean_miss(r: Fighter, f: BossFight) -> bool:
	if not braced or f.state != BossFight.State.RECOVER or f.t != 0 or f.landed:
		return false
	if f.attack == null or f.attack.damage <= 0.0 or f.now() - _last < f.attack.active:
		return false
	return r.alive() and BossFinish.in_reach(r, f.body)


## False: the boss answers a perfect parry or roll himself (BossDefenceOwn).
func _earn(f: BossFight, dodge: bool) -> bool:
	if own != null and own.pays(f, dodge):
		earned = earned if dodge else f.now()  # views: a perfect parry (a roll is judged later)
		return false
	_fresh = false
	_cut = false
	_aimed = false
	earned = f.now()
	_pending = true
	_dodge = dodge
	return true


func _open(arena: CombatArena, f: BossFight) -> void:
	_pending = false
	riposte = f.knock_down(row.opening_ticks, 1.0)
	if riposte:
		arena.duel.stance.tally.broke.emit(f.body)
		Log.info("bosses", "%s perfect %s" % [f.spec.id, "roll" if _dodge else "parry"])
