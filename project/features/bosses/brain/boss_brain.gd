class_name BossBrain
extends RefCounted
## `--boss-brain`: the reactive boss (docs/bosses/brain.md). One per BossFight (fight.brain; null
## with the flag off, so the old picker and walk run untouched). Each tick BossHook has it read
## Rivet (BossRead) and step his habits (BossHabits); between attacks the fight calls idle():
## the boss script moves (BossMoves.brain_step -> BossBrainMoves) and BossPicker picks.

const FLAG: String = "--boss-brain"
## Rivet behind the boss: the rear 120 degrees.
const BEHIND_DOT: float = -0.5
## A step faster than this is a teleport (a respawn, a vault), not a velocity.
const SANE_MPS: float = 40.0

var table: BossBrainTable
var seen: BossRead = BossRead.new()
var habits: BossHabits
var mover: BossBrainMoves = BossBrainMoves.new()
var finish: BossFinish = BossFinish.new()
## Why the last pick was made (BossPicker).
var why: StringName = &""
## The attack that just recovered (a chain may follow it), &"" once it is spent.
var chain_from: StringName = &""
var picks: Dictionary[StringName, int] = {}
var chains: int = 0
var openings_punished: int = 0
var blocked: int = 0
var guard_breaks: int = 0
var _rng: RandomNumberGenerator
var _fresh: bool = false
var _at: Vector2 = Vector2.INF
var _open_left: int = 0
var _was: Dictionary[StringName, int] = {}


func _init(
	f: BossFight, rng: RandomNumberGenerator, p_table: BossBrainTable = BossBrainTable.shipped()
) -> void:
	table = p_table
	habits = BossHabits.new(table)
	_rng = rng
	var err: Error = f.attack_recovered.connect(func(id: StringName) -> void: chain_from = id)
	assert(err == OK)


## The fight's brain, or null with --boss-brain off.
static func enrol(f: BossFight, rng: RandomNumberGenerator) -> BossBrain:
	return BossBrain.new(f, rng) if LaunchArgs.on(FLAG) else null


## BossHook, once per tick before the fight steps: the meter always, the read and the finisher
## under the flag.
static func tick(stage: ArenaStage, hook: BossHook) -> void:
	var f: BossFight = hook.fight
	hook.meter.step(f, stage.arena.rivet)
	if f.brain == null:
		return
	@warning_ignore("return_value_discarded")
	f.brain.read(stage, f)
	if stage.pilot != null:
		f.brain.finish.step(stage.arena, f, stage.pilot.melee)


## Fills `seen` for this tick and steps the habits.
func read(stage: ArenaStage, f: BossFight) -> BossRead:
	var r: Fighter = stage.arena.rivet
	feed(f, r.pos)
	seen.hp_frac = r.hp / maxf(r.max_hp, 0.001)
	seen.los_blocked = stage.walls != null and stage.walls.blocks(f.body.pos, r.pos)
	if stage.pilot != null:
		_hands(stage.arena, stage.pilot.motion, stage.pilot.melee)
	if f.state in [BossFight.State.DOWN, BossFight.State.TRANSITION]:
		chain_from = &""
	settle()
	_fresh = true
	return seen


## The geometry of `seen` from Rivet's position `at` (velocity from his last one).
func feed(f: BossFight, at: Vector2) -> void:
	seen.rel = at - f.body.pos
	seen.dist = seen.rel.length()
	seen.vel = (at - _at) / SimClock.TICK_DT if _at != Vector2.INF else Vector2.ZERO
	if seen.vel.length() > SANE_MPS:
		seen.vel = Vector2.ZERO
	_at = at
	var n: Vector2 = seen.rel / seen.dist if seen.dist > 0.01 else Vector2.RIGHT
	seen.closing = -seen.vel.dot(n)
	seen.orbit_dps = rad_to_deg(n.cross(seen.vel) / maxf(seen.dist, 0.5))
	seen.behind = f.body.facing.dot(n) <= BEHIND_DOT


## After `seen` is filled: the opening runs out, the habits step.
func settle() -> void:
	if _open_left > 0:
		_open_left -= 1
	else:
		seen.opening = &""
	habits.step(seen)


## Rivet just left himself open (`id`: whiff, roll_end, reload, guard_broken).
func open(id: StringName) -> void:
	seen.opening = id
	_open_left = table.opening


## BossFight's IDLE step under the flag: move, then pick.
func idle(f: BossFight, target: Vector2) -> void:
	if not _fresh:  # no hook read this tick (a unit test, an add): geometry only
		feed(f, target)
		settle()
	_fresh = false
	f.moves.brain_step(f, self)
	if mover.dashing():
		return
	var a: BossAttack = BossPicker.pick(f, seen, habits, _rng)
	if a == null:
		return
	chains += 1 if why == BossPicker.CHAIN else 0
	openings_punished += 1 if why == BossPicker.OPENING else 0
	picks[why] = picks.get(why, 0) + 1
	chain_from = &""
	f.begin(a, target + seen.vel * (a.lead * SimClock.TICK_DT))
	f.locked = a.lead > 0  # led: the ring is fixed from the tell's first tick


func telemetry() -> Dictionary:
	return {
		"habit_peaks": habits.telemetry(),
		"picks_by_habit": picks.duplicate(),
		"chains": chains,
		"dashes": mover.dashes,
		"openings_punished": openings_punished,
		"blocked": blocked,
		"guard_breaks": guard_breaks,
		"finishers": finish.count,
	}


func write_state(out: StreamPeerBuffer) -> void:
	habits.write_state(out)
	mover.write_state(out)
	finish.write_state(out)
	out.put_32(_open_left)
	out.put_32(chains + openings_punished)


## What Rivet's hands and feet do this tick, and the openings they leave.
func _hands(arena: CombatArena, motion: PlayerMotion, melee: PlayerMelee) -> void:
	var g: PlayerGuard = arena.guard
	var gun: GunHand = arena.gun
	seen.guarding = g != null and g.up()
	seen.rolling = motion.phase == PlayerMotion.Phase.ROLL
	seen.rolled = _edge(&"rolls", motion.rolls)
	seen.sprinting = motion.sprinting
	seen.shooting = _edge(&"shots", gun.shots_fired if gun != null else 0)
	seen.swinging = melee.busy()
	if _edge(&"starts", melee.combo.starts):
		_was[&"landed"] = melee.landed
	var whiff: bool = melee.combo.phase() == MeleeCombo.Phase.RECOVERY
	whiff = whiff and melee.landed == _was.get(&"landed", 0)
	var reloading: bool = gun != null and gun.trigger != null and gun.trigger.reloading()
	if _rise(&"roll", seen.rolling) == -1:
		open(&"roll_end")
	if _rise(&"reload", reloading) == 1:
		open(&"reload")
	if _rise(&"whiff", whiff) == 1:
		open(&"whiff")
	if _rise(&"broken", g != null and g.broken()) == 1:
		open(&"guard_broken")


## True when the counter `key` changed since the last tick.
func _edge(key: StringName, value: int) -> bool:
	var changed: bool = _was.has(key) and _was[key] != value
	_was[key] = value
	return changed


## 1 when `key` just turned true, -1 when it just turned false, else 0.
func _rise(key: StringName, on: bool) -> int:
	var before: int = _was.get(key, 0)
	_was[key] = int(on)
	return int(on) - before
