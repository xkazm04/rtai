class_name BossStance
extends RefCounted
## `--stance=on`: a boss's stance (bosses.json `stance`) in the arena's StanceBook. Rivet's hits
## drain it by the hp they took: a blade more than a gun, a hit in a punish window more again. A
## parried blow costs him a fixed part. At zero he goes DOWN
## (BossFight.knock_down), and comes back with more of it, so a break stays an event. A boss with no
## `stance` block cannot be broken; his parryable blows can still be parried.

## Whether Rivet's parry window is open toward a point: DuelParry's answer (a test forces it).
var window: Callable = DuelParry.window_open
var breaks: int = 0
var parries: int = 0
## The last parry: when, and where the blow met the guard (views).
var parry_tick: int = -1000000
var parry_at: Vector2 = Vector2.ZERO
var defence: BossDefence = null
var _book: StanceBook
var _row: Dictionary
var _id: int = 0
var _most: float = 0.0
var _owed: float = 0.0
var _grow: bool = false
var _fight: BossFight
var _blades: Array[StringName] = MeleeTable.weapon_ids()


## Null with --stance off.
static func enrol(arena: CombatArena, f: BossFight) -> BossStance:
	BossDefence.enrol(arena, f)
	ImpactFlag.watch_phases(arena, f)  # n39 impact (--impact): its burst as a phase begins
	if arena.duel == null or arena.duel.stance == null:
		return null
	var s: BossStance = BossStance.new()
	s._book = arena.duel.stance
	s._row = f.spec.stance
	s._id = f.body.id
	s._fight = f
	s.defence = f.brain.defence if f.brain != null else null
	s._most = s._num("most")
	s._refill()
	var err: Error = arena.damaged.connect(s._on_damaged)
	assert(err == OK)
	return s


## Before the fight's own step: what Rivet did to him since the last one.
func step(arena: CombatArena, f: BossFight) -> void:
	var owed: float = _owed
	_owed = 0.0
	if defence != null:
		owed += defence.step(arena, f)
	if f.state == BossFight.State.DEFEATED:
		_book.forget(_id)
		return
	if not breakable() or _book.broken(_id):
		return
	if f.state in [BossFight.State.DOWN, BossFight.State.TRANSITION]:
		return
	if not _grow:  # the arena forgets a body whose hp it saw at 0 before the fight gave it back
		_refill()
	else:  # up again: more stance than before
		_grow = false
		_most *= _num("grow_k")
		_book.forget(_id)
		_refill()
	if _book.hit(_id, owed) and f.knock_down(BossAttack.ticks(_num("down_s")), _num("down_k")):
		if defence != null:
			defence.lower(f)
		breaks += 1
		Log.info("bosses", "%s stance broken, tick %d" % [f.spec.id, f.now()])
		_grow = true
		_book.tally.note_break(f.body)
		arena.duel.beat(arena, Duel.STANCE_BREAK)


## The hp his hit still costs Rivet: a parryable blow into an open parry window costs nothing, ends
## there, and costs him stance. His late hits (bombs) are not blows and come through.
func meet(arena: CombatArena, f: BossFight, hit: float) -> float:
	if hit <= f.late_hit or f.attack == null or not f.attack.parryable:
		return hit
	if not window.call(arena, f.body.pos):
		return hit
	parries += 1
	parry_tick = f.now()
	if defence == null or f != _fight:
		_owed += _num("parry")
	elif not defence.parried(f, arena.guard.parry):
		_owed += _num("parry") * (defence.own.take_k() if defence.own != null else 1.0)
	f.cut_short()
	_tell_parry(arena, f)
	return f.late_hit


## What a squad's parry does (DuelParry.takes): the next raise is armed, the sound and burst play.
func _tell_parry(arena: CombatArena, f: BossFight) -> void:
	if arena.guard != null and arena.guard.parry != null:
		arena.guard.parry.landed()
	_book.tally.note_parry(f.body, arena.tick)
	var r: Fighter = arena.rivet
	parry_at = RivetBeatPose.clash_at(r, r.pos + r.facing * r.radius_m)  # n39 rivet
	arena.duel.parried.emit(parry_at, r.facing)
	arena.duel.beat(arena, Duel.PARRY)


func breakable() -> bool:
	return _most > 0.0


## 1 full .. 0 broken; while he is down, the part of the window that is over.
func share() -> float:
	if _fight.state == BossFight.State.DOWN:
		return clampf(float(_fight.t) / float(maxi(_fight.down_ticks, 1)), 0.0, 1.0)
	return _book.share(_id)


func telemetry() -> Dictionary:
	var stats: Dictionary = BossDuelState.stats(defence) if defence != null else {}
	stats.merge({"breaks": breaks, "parries": parries})
	return stats


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(_owed)
	out.put_float(_most)


func _refill() -> void:
	var per_tick: float = _num("refill_per_s") * SimClock.TICK_DT
	_book.enrol(_id, _most, BossAttack.ticks(_num("down_s")), per_tick)


func _on_damaged(
	victim: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float
) -> void:
	if victim != _fight.body:
		return
	if defence != null:
		defence.contact(weapon == MeleeTable.CLAW or weapon in _blades)
		if defence.own == null or not defence.own.his_stance(_fight):
			return  # the shared brace wears him; else his own stance block does (n39 unify)
	var f: BossFight = _fight
	var k: float = _num("melee_k") if weapon in _blades else _num("gun_k")
	var open: bool = f.state == BossFight.State.RECOVER and f.t <= f.attack.punish
	_owed += amount * k * (_num("punish_k") if open else 1.0)


func _num(key: String) -> float:
	return BossAttack.opt(_row, key, 0.0)
