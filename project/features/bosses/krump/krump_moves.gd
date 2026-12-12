class_name KrumpMoves
extends BossMoves
## General Krump's own moves (docs/bosses/krump.md). The SUIT (phases 1-2): the shared brain's
## dash and strafe, the medal shield (KrumpShield), and an airstrike whose ring is placed where
## Rivet is heading instead of on the suit (plus extra shells in phase 2, KrumpStrikes). The LAST
## STAND (`last_stand`): he ejects behind the suit (a solid wreck) and fences on foot (KrumpFence).

const LAST_STAND: StringName = &"last_stand"
const AIRSTRIKE: StringName = &"airstrike"
const OLD_STRIDE_M: float = 0.55
const TEMPO_STREAM: StringName = &"boss_krump_tempo"
const DRAW_TICKS: int = 50  # ticks after the eject before his first blow on foot

var table: KrumpTable = KrumpTable.shipped()
var shield: KrumpShield = KrumpShield.new(table)
var strikes: KrumpStrikes = KrumpStrikes.new(table)
var echo: KrumpEcho = KrumpEcho.new(table)
## The body's ground meter (the view draws it; never hashed) and the old view's (0.55 m a frame).
var gait: KrumpGait = KrumpGait.new().setup(table.gait_suit)
var gait_was: KrumpGait = _old_gait(table.gait_suit)
var sight: KrumpSight = KrumpSight.new()  # no blow through cover, no hunt along it
var tempo: KrumpTempo = KrumpTempo.new()  # pressure and breath (--boss-brain only)
var ejected: bool = false
var wreck_at: Vector2 = Vector2.INF  # where the empty suit stands once he has ejected
var wreck_facing: Vector2 = Vector2.RIGHT
var fence: KrumpFence = KrumpFence.new(table)  # the last stand: dodge, parry, footwork
var suit: KrumpSuit = KrumpSuit.new()  # n38: the suit's weighted walk and its tells (brain only)
var _swinging: bool = false
var _vel: Vector2 = Vector2.ZERO
var _last_target: Vector2 = Vector2.INF
var _rngs: RngRegistry = null
var _reflected: int = 0


func bind(f: BossFight, rng: RngRegistry) -> void:
	_rngs = rng
	var err: Error = f.attack_windup.connect(_on_blow.bind(f))
	assert(err == OK)


func _on_blow(id: StringName, f: BossFight) -> void:
	var a: BossAttack = f.spec.attacks.get(id)
	tempo.blow(a != null and a.tier == &"heavy")


func phase_entered(f: BossFight, phase: int) -> void:
	if f.brain != null and _rngs != null:
		_tempo_for(f)
	if f.spec.phases[phase].id != LAST_STAND or ejected:
		return
	ejected = true
	wreck_at = f.body.pos
	wreck_facing = f.body.facing
	f.body.radius_m = table.general_radius_m
	f.body.pos = wreck_at - wreck_facing * table.eject_m
	f.spec.brain = table.general_brain
	gait = KrumpGait.new().setup(table.gait_general)
	gait_was = _old_gait(table.gait_general)
	fence.setup(table.fence if f.brain != null else {})
	keep_m = BossAttack.opt(table.general_brain, "keep_m", keep_m)
	speed_k = table.general_walk_k
	strikes.shells.clear()
	if f.brain != null:  # the suit's answers (megaphone, shield charge) stay in the suit
		_hold_blows(f, DRAW_TICKS)  # he lands, straightens and draws: no blow yet
		var was: BossReactions = f.brain.reactions
		f.brain.reactions = BossReactions.new(table.general_brain)
		f.brain.reactions.latencies = was.latencies  # the fight's telemetry runs on
		f.brain.reactions.fired = was.fired
		f.brain.reactions.missed = was.missed


func tick(f: BossFight, target: Vector2, target_r: float) -> float:
	_vel = _velocity(f, target)
	strikes.place(f, target, _vel)
	gait.step(f.body.pos, f.body.facing, _in_air(f))
	gait_was.step(f.body.pos, f.body.facing, false)
	if f.brain != null:
		tempo.watch(f.brain.seen.hp_frac)
	fence.step(f, _swinging)
	suit.tick(f, ejected)
	return strikes.step(target, target_r, _vel)


func brain_step(f: BossFight, brain: BossBrain) -> void:
	var swung: bool = brain.seen.swinging and not _swinging
	_swinging = brain.seen.swinging
	if fence.dodge_left > 0:
		return
	if not tempo.on() and _rngs != null:
		_tempo_for(f)
	if ejected and swung and fence.answer(f, brain.seen):
		_hold_blows(f, fence.dodge_left)  # no blow mid hop; behind his blade he may riposte
		return
	if fence.covered():
		return  # he holds the parry: planted, blade across
	if sight.step(f, brain):
		return  # out of sight too long: he falls back to the middle of the floor
	var seen: BossRead = brain.seen
	var rounds: int = shield.reflected + shield.swallowed
	var shot: bool = seen.shooting or rounds != _reflected  # a round off the medal
	_reflected = rounds
	if tempo.breathing(f, seen.hp_frac > 0.0, seen.dist, shot):
		suit.back(f, brain, tempo, ejected)
		_hold_blows(f, 2)
		return
	if fence.engaged(brain.seen.dist) and not brain.mover.lunging():
		fence.footwork(f, brain)
	elif not suit.walk(f, brain, ejected):
		super.brain_step(f, brain)
	if brain.seen.los_blocked and not brain.mover.lunging():  # round the cover, not into it
		var side: Vector2 = f.body.facing.orthogonal() * fence.side
		f.body.pos += side * f.spec.move_mps * SimClock.TICK_DT


func solids() -> Array[Rect2]:
	var out: Array[Rect2] = []
	if wreck_at != Vector2.INF:
		var half: Vector2 = Vector2.ONE * table.wreck_m * 0.5
		out.append(Rect2(wreck_at - half, half * 2.0))
	return out


## A shell's ring to leave; else, for a Rivet off the floor behind cover, the way round it.
func threat_away(at: Vector2, r: float) -> Vector2:
	var out: Vector2 = strikes.threat_away(at, r)
	return out if out != Vector2.ZERO else sight.way


func telemetry() -> Dictionary:
	return {
		"reflected": shield.reflected,
		"swallowed": shield.swallowed,
		"strikes": [strikes.called, strikes.landed],
		"dodges": fence.dodges,
		"fence": fence.telemetry(),
		"echo": [echo.landed, echo.blocked, echo.rolled],
		"ejected": ejected,
		"gait": gait.telemetry(),
		"gait_was": gait_was.telemetry(),
		"tempo": tempo.telemetry(),
		"sight": sight.telemetry(),
		"suit": suit.telemetry(),
	}


func write_state(out: StreamPeerBuffer) -> void:
	super.write_state(out)
	shield.write_state(out)
	strikes.write_state(out)
	echo.write_state(out)
	fence.write_state(out)
	out.put_8(int(ejected))
	tempo.write_state(out)
	sight.write_state(out)
	suit.write_state(out)


## The rhythm of the phase he is in and its held beat (krump.json tempo and beat, by phase id).
func _tempo_for(f: BossFight) -> void:
	KrumpDuelRows.apply(f, table.duel_rows)  # the duel's row changes, never with the brain off
	var id: String = String(f.spec.phases[f.phase].id)
	tempo.setup(BossAttack.opt_object(table.tempo, id), _rngs.stream(TEMPO_STREAM))
	fence.beat.setup(BossAttack.opt_object(table.beat, id), _rngs.stream(KrumpFence.BEAT_STREAM))
	suit.setup(table.stride)


## The body is carried, not walking: the brain's dash (the suit's jets, the general's fleche),
## the dodge hop, or a charge row driving him down its lane (the shield charge, the lunge).
func _in_air(f: BossFight) -> bool:
	if fence.dodge_left > 0 or (f.brain != null and f.brain.mover.lunging()):
		return true
	var charging: bool = f.attack != null and f.attack.shape == BossAttack.Shape.CHARGE
	var driving: bool = charging and f.origin.distance_to(f.body.pos) < f.attack.range_m
	return driving and f.state == BossFight.State.ACTIVE


## The old view's legs over the same travel (0.55 m a frame whatever the sheet, never in air).
static func _old_gait(cfg: Dictionary) -> KrumpGait:
	var g: KrumpGait = KrumpGait.new().setup(cfg)
	g.stride_m = OLD_STRIDE_M
	g.airs = false
	return g


## Rivet's velocity (m/s): the brain's read under --boss-brain, else from his last position.
func _velocity(f: BossFight, target: Vector2) -> Vector2:
	var v: Vector2 = Vector2.ZERO
	if f.brain != null:
		v = f.brain.seen.vel
	elif _last_target != Vector2.INF:
		v = (target - _last_target) / SimClock.TICK_DT
	_last_target = target
	return v if v.length() <= BossBrain.SANE_MPS else Vector2.ZERO


## No blow of this phase starts for `ticks` (a hop, a breath): each cooldown runs at least that.
func _hold_blows(f: BossFight, ticks: int) -> void:
	for id: StringName in f.spec.phases[f.phase].attacks:
		var was: int = f.ready_at.get(id, 0)
		f.ready_at[id] = maxi(was, f.now() + ticks)
