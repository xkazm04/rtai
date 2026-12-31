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
var defence: BossDefence = null
## n43: what he knows of this player, across retries (--bossmind-n43); null = off.
var mind: BossMind = null
## The instant layer (bosses.json `brain.reactions`); no rows = inert.
var reactions: BossReactions
## Rivet's hands, read in this brain's own tick order (the squad has its own RivetRead).
var hands: RivetRead = RivetRead.new()
## A landed blow throws Rivet (rows with `knock_m`; none = inert).
var knock: BossKnock = BossKnock.new()
## n38: a destroyed Rivet comes back near the boss, not at the arena's hub.
var respawn: BossRespawn = BossRespawn.new()
## Why the last pick was made (BossPicker).
var why: StringName = &""
## The attack that just recovered (a chain may follow it), &"" once it is spent.
var chain_from: StringName = &""
var picks: Dictionary[StringName, int] = {}
var chains: int = 0
var openings_punished: int = 0
var blocked: int = 0
var guard_breaks: int = 0
## Ticks a shot of Rivet's was seen leaving his hand (telemetry: the bots' shots read too, n38).
var shots_seen: int = 0
var _rng: RandomNumberGenerator
var _fresh: bool = false
var _at: Vector2 = Vector2.INF
var _open_left: int = 0
var _shots: int = -1
var _in_picture: bool = LaunchArgs.on(InPicture.FLAG)


func _init(
	f: BossFight, rng: RandomNumberGenerator, p_table: BossBrainTable = BossBrainTable.shipped()
) -> void:
	table = p_table
	habits = BossHabits.new(table)
	reactions = BossReactions.new(f.spec.brain)
	_rng = rng
	var err: Error = f.attack_recovered.connect(func(id: StringName) -> void: chain_from = id)
	assert(err == OK)


## The fight's brain, or null with --boss-brain off.
static func enrol(f: BossFight, rng: RandomNumberGenerator) -> BossBrain:
	if not LaunchArgs.on(FLAG):
		return null
	f.track = BossTrack.enrol(f.spec.id)
	return BossBrain.new(f, rng)


## BossHook.engage: the fight's brain (always on an `embedded` one, a wave's) and its mind.
static func mount(f: BossFight, rng: RngRegistry, embedded: bool) -> BossBrain:
	var b: BossBrain = enrol(f, rng.stream(f.spec.rng))
	if b == null and embedded:
		b = BossBrain.new(f, rng.stream(f.spec.rng))
	if b != null:
		b.mind = BossMind.enrol(f, rng)
	return b


## BossHook, once per tick before the fight steps: the meter always, the read and the finisher
## under the flag.
static func tick(stage: ArenaStage, hook: BossHook) -> void:
	var f: BossFight = hook.fight
	hook.meter.step(f, stage.arena.rivet)
	if f.brain == null:
		return
	f.brain.respawn.step(stage, hook)
	BossBody.apply(f)
	f.brain.knock.step(f, stage.arena.rivet, stage.walls)
	@warning_ignore("return_value_discarded")
	f.brain.read(stage, f)
	if f.track != null:
		f.track.walk.observe(f, stage.walls, hook.bounds)
		f.track.reflex.shots(stage.shots_fired)
	if stage.pilot != null:
		if f.brain.defence != null:
			f.brain.defence.watch(stage.pilot.motion)
		f.brain.finish.step(stage.arena, f, stage.pilot.melee)


## Fills `seen` for this tick and steps the habits.
func read(stage: ArenaStage, f: BossFight) -> BossRead:
	var r: Fighter = stage.arena.rivet
	feed(f, r.pos)
	seen.hp_frac = r.hp / maxf(r.max_hp, 0.001)
	seen.los_blocked = stage.walls != null and stage.walls.blocks(f.body.pos, r.pos)
	if stage.pilot != null:
		_hands(stage.arena, stage.pilot.motion, stage.pilot.melee)
	_shot(stage.shots_fired)
	if f.state in [BossFight.State.DOWN, BossFight.State.TRANSITION]:
		chain_from = &""
	settle()
	reactions.step(seen, f.now(), habits)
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
		reactions.step(seen, f.now(), habits)
	_fresh = false
	var before: Vector2 = f.body.pos
	f.moves.brain_step(f, self)
	if f.track != null and f.track.owns_between() and f.state == BossFight.State.IDLE:
		f.track.walk.idle(f, before, target)
	if mover.dashing() or f.moves.holds_pick(f, self) or _unseen(f):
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


## n45 (--in-picture-n45): he is out of the picture; he comes on, and picks once he is in it.
func _unseen(f: BossFight) -> bool:
	if not _in_picture:
		return false
	var tall: float = BossBody.shipped().drawn_h_m(f.spec.id, BossBody.phase_of(f), 2.0)
	return not InPicture.shows_boss(-seen.rel, tall)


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
		"reactions": reactions.telemetry(),
		"respawns_near": respawn.moved,
		"shots_seen": shots_seen,
		"mind": mind.telemetry() if mind != null else {},
	}


func write_state(out: StreamPeerBuffer) -> void:
	if defence != null:
		defence.write_state(out)
	habits.write_state(out)
	if mind != null:
		mind.write_state(out)
	mover.write_state(out)
	finish.write_state(out)
	reactions.write_state(out)
	knock.write_state(out)
	out.put_32(_open_left)
	out.put_32(chains + openings_punished)


## n38: a shot left Rivet's hand this tick by the stage's count, which every fire path keeps (the
## arena's own Gloria fires without a GunHand, so `hands.shooting` never saw a bot's shot).
func _shot(fired: int) -> void:
	seen.shooting = seen.shooting or (_shots >= 0 and fired != _shots)
	_shots = fired
	shots_seen += 1 if seen.shooting else 0


## What Rivet's hands and feet do this tick (the shared RivetRead), and the openings they leave.
func _hands(arena: CombatArena, motion: PlayerMotion, melee: PlayerMelee) -> void:
	hands.update(arena, motion, melee)
	seen.guarding = hands.guarding
	seen.rolling = hands.rolling
	seen.rolled = hands.rolled
	seen.roll_dir = motion.roll_dir
	seen.sprinting = hands.sprinting
	seen.shooting = hands.shooting
	seen.swinging = hands.swinging
	seen.winding = hands.winding
	seen.reloading = hands.reloading
	for id: StringName in hands.events:
		open(id)
