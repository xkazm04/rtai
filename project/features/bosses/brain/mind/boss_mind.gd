class_name BossMind
extends RefCounted
## n43 (--bossmind-n43): the one model of the player all five bosses share. It takes in finished
## exchanges only (BossExchange), keeps them as faded counts (BossMemory) and reads his usual
## answer to a blow, the side he leaves by, and whether he presses on the count of a tell or on its
## release. A read is played as a BossBet (a held beat, a cut to his side), never on every blow; a
## lost bet costs the boss an opening and half of the read. What works on this Rivet also weighs
## the picks (row_k). The memory outlives a death and a retry of the same boss in one launch
## (RunMemory), fainter each time, and is dropped when the boss falls. Own RNG stream; hashed.

const FLAG: String = "--bossmind-n43"
const STREAM: StringName = &"boss_mind"
const KEY: String = "boss_mind/%s"

## Dev only (the lab's rival arm): false = the record weighs the picks and no bet is placed.
static var betting: bool = true

var table: BossMindTable
var sees: BossInsight
var bet: BossBet
var x: BossExchange = null
## What was bet and how it went (telemetry).
var book: BossMindLog = BossMindLog.new()
## What he says to a Rivet who comes back, and owes him.
var recall: BossRecall = BossRecall.new()
var _key: String = ""
var _rng: RandomNumberGenerator
var _open: bool = false
var _rest: bool = false


func _init(boss: StringName, rng: RandomNumberGenerator, t: BossMindTable = null) -> void:
	table = t if t != null else BossMindTable.shipped()
	bet = BossBet.new(table)
	sees = BossInsight.new(table)
	_key = KEY % boss
	_rng = rng


## The fight's mind, or null without the flag.
static func enrol(f: BossFight, rng: RngRegistry) -> BossMind:
	if not LaunchArgs.on(FLAG):
		return null
	var m: BossMind = BossMind.new(f.spec.id, rng.stream(STREAM))
	m.listen(f)
	var torque: TorqueMoves = f.moves as TorqueMoves
	if torque != null:
		torque.mind.shared = m  # his openers read this record, not their own
	return m


## `f`'s mind, or null.
static func of(f: BossFight) -> BossMind:
	return f.brain.mind if f.brain != null else null


## Where a tell of `f` looks, beside `target`: the cut of a bet, else nothing.
static func aside(f: BossFight, target: Vector2) -> Vector2:
	var m: BossMind = of(f)
	return m.bet.aside(f, target) if m != null else Vector2.ZERO


func listen(f: BossFight) -> void:
	var err: Error = f.attack_windup.connect(_on_tell.bind(f))
	assert(err == OK)
	err = f.defeated.connect(func() -> void: RunMemory.forget(_key))
	assert(err == OK)


## BossFight, every tick after the boss script's own: the memory opens on the first one, so a
## replay has put the tape's memory back by then.
func step(f: BossFight, target: Vector2, target_r: float) -> void:
	if not _open:
		_wake(f)
	if x != null:
		if f.state in [BossFight.State.WINDUP, BossFight.State.ACTIVE]:
			x.watch(f, target, target_r)
		else:
			_judge(f)
	bet.step(f, target)


## Rivet was destroyed: the boss remembers him, a little fainter, and shows it. Kept before it
## fades: a new fight fades it as it opens, and one loss is to cost one fade.
func died() -> void:
	RunMemory.keep(_key, sees.memory.pack())
	sees.memory.fade(table.retry_keep)
	recall.greet(sees)


func write_state(out: StreamPeerBuffer) -> void:
	sees.memory.write_state(out)
	bet.write_state(out)
	out.put_8(int(_open) | int(_rest) << 1 | recall.code() << 2)


func telemetry() -> Dictionary:
	var out: Dictionary = book.telemetry(sees)
	out["recall"] = [recall.said, recall.kept, recall.released]
	return out


func _wake(f: BossFight) -> void:
	_open = true
	var kept: Dictionary = RunMemory.of(_key)
	if not kept.is_empty():
		sees.memory = BossMemory.unpack(kept)
		sees.memory.fade(table.retry_keep)
		recall.greet(sees)
		Log.info("bosses", "%s remembers: %s %s" % [f.spec.id, sees.answer(), sees.side()])
	_share(f)


## His tell begins: does he bet on what he knows? The blow after a bet is always an honest one, so a
## held beat or a cut stands out against his own count and never becomes his rhythm.
func _on_tell(_id: StringName, f: BossFight) -> void:
	x = BossExchange.open(f)
	bet.clear()
	recall.review(sees)
	var owes: bool = recall.owed != BossBet.NONE
	if (_rest and not owes) or not betting:
		_rest = false
		return
	var kind: StringName = _choose(f)
	if kind == BossBet.NONE or (owes and kind != recall.owed):
		return
	var hold: int = _rng.randi_range(table.hold_ticks.x, table.hold_ticks.y)
	if kind == BossBet.CUT:
		hold = table.cut_late if BossBet.can_hold(f.attack) else 0
	bet.place(kind, 1.0 if sees.side() == BossMemory.RIGHT else -1.0, hold)
	_rest = true
	recall.keep()
	book.place(kind)


## At most one bet a blow: the cut on a one-sided roll or walk, the held beat on a parry (or a
## roll with no side) pressed on the count.
func _choose(f: BossFight) -> StringName:
	var a: BossAttack = f.attack
	var does: StringName = sees.answer_to(a)
	var by: StringName = sees.side()
	var leaves: bool = does == BossMemory.ROLL or does == BossMemory.STEP
	if leaves and by != &"" and BossBet.can_cut(f, a):
		var known: float = sees.sure(sees.memory.sides, by)
		return BossBet.CUT if _rolls(known, known) else &""
	var rolls: bool = does == BossMemory.ROLL and not sees.retreats()
	var presses: bool = (does == BossMemory.PARRY and a.parryable) or rolls
	if presses and BossBet.can_hold(a):
		var seen: float = sees.sure(sees.memory.beats, BossMemory.COUNT)
		return BossBet.HOLD if _rolls(sees.count_sure(), seen) else &""
	return BossBet.NONE


## `seen` is evidence only: a probe of a beat he has never seen is no memory to greet him with.
func _rolls(sure: float, seen: float) -> bool:
	if recall.owed != BossBet.NONE and seen > BossRecall.SURE:
		return true
	return _rng.randf() < table.bet_max * clampf(sure, 0.0, 1.0)


## The strike is over: what the bet was worth, then what the exchange teaches.
func _judge(f: BossFight) -> void:
	var done: BossExchange = x
	x = null
	done.close(f)
	if not done.counts():
		bet.clear()
		return
	var through: bool = done.landed or done.blocked
	var won: bool = _won(done, through)
	var lost: bool = bet.kind != BossBet.NONE and not won and _beaten(done)
	if lost:
		_lost(f, done)
	book.judge(f.now(), done, bet.kind, through, lost)
	sees.learn(done)
	bet.clear()
	_share(f)
	RunMemory.keep(_key, sees.memory.pack())


func _won(done: BossExchange, through: bool) -> bool:
	if done.parried:
		return false
	if bet.kind == BossBet.CUT:
		return through or done.side() == (BossMemory.RIGHT if bet.side > 0.0 else BossMemory.LEFT)
	return through


## The read itself was wrong: Rivet waited the held beat out, or left by the other side. A press on
## the count that the blow missed all the same (it fell short) was read right.
func _beaten(done: BossExchange) -> bool:
	return done.parried or bet.kind == BossBet.CUT or done.beat() != BossMemory.COUNT


## Caught out: he is over-committed, most of the read that betrayed him is gone (the side he cut
## to, or that Rivet presses on the count).
func _lost(f: BossFight, done: BossExchange) -> void:
	bet.lose(f, not done.parried)
	var read: Dictionary[StringName, int] = sees.memory.beats
	if bet.kind == BossBet.CUT:
		read = sees.memory.sides
	BossMemory.scale(read, table.lost_keep)


## The picker's own habit levels (BossHabits) halve in seconds; the ones the record vouches for
## keep a floor, so his answers to a turtle or a roller do not fade between two phrases.
func _share(f: BossFight) -> void:
	var does: StringName = sees.answer()
	var k: float = table.lasting_k
	f.brain.habits.lasting[BossHabits.TURTLE] = k if does == BossMemory.BLOCK else 0.0
	f.brain.habits.lasting[BossHabits.ROLL_SPAM] = k if does == BossMemory.ROLL else 0.0
