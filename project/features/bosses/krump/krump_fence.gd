class_name KrumpFence
extends RefCounted
## The general's fencing on foot (krump.json `fence`, --boss-brain, n37). FOOTWORK: inside
## `far_m` he no longer runs at Rivet; he advances, retreats and sidesteps in single steps of
## `step_m` with a plant between them, holding `guard_m` (beyond far_m the shared mover runs and
## dashes him in). PARRY AND RIPOSTE: his dodge hops out of Rivet's first swing; a swing begun
## while the dodge is on its cooldown meets his blade instead: for `parry.s` nothing from his
## front reaches him (the swing whiffs: the opening his cut and lunge punish, so the riposte is
## the picker's own, told like any blow), then the parry is on its own cooldown and the next
## swing lands. The DODGE itself (krump.json general.dodge) lives here too: a hop of `m` metres
## back and to a side over `s`. The held beat (KrumpBeat, krump.json `beat` by phase, set by
## KrumpMoves) is stepped here in every phase. Sim state: hashed through KrumpMoves.write_state.

const BEAT_STREAM: StringName = &"boss_krump_beat"

var table: KrumpTable
var beat: KrumpBeat = KrumpBeat.new()
var deflect: KrumpDeflect = KrumpDeflect.new()  # n38: a point-blank gun batted aside
var dodges: int = 0
## The dodge hop running now: ticks left; the side the last one went to.
var dodge_left: int = 0
var side: float = 1.0
var steps: int = 0
var parries: int = 0
var clashes: int = 0
## Ticks his blade still covers him, and the tick Rivet's swing last met it (views).
var parry_left: int = 0
var clash_tick: int = -1000000
var _cfg: Dictionary = {}
var _step_left: int = 0
var _rest_left: int = 0
var _step: Vector2 = Vector2.ZERO
var _side: float = 1.0
var _parry_ready: int = 0
var _dodge_step: Vector2 = Vector2.ZERO
var _dodge_ready: int = 0


func _init(p_table: KrumpTable) -> void:
	table = p_table


func setup(cfg: Dictionary) -> void:
	_cfg = cfg
	deflect.setup(BossAttack.opt_object(cfg, "deflect"))


## Rivet began a swing: the hop when it is ready, else the blade. False = the swing is his to land.
func answer(f: BossFight, read: BossRead) -> bool:
	if read.dist <= table.dodge_reach_m and f.now() >= _dodge_ready:
		_dodge(f, read)
		return true
	return parry(f, read)


func on() -> bool:
	return not _cfg.is_empty()


## Rivet is close enough to fence (else the shared mover closes the distance).
func engaged(dist: float) -> bool:
	return on() and dist <= BossAttack.opt(_cfg, "far_m", 0.0)


## One IDLE tick of footwork: a step runs, or the plant after it, or the next step is chosen:
## toward `guard_m` when he is off it by more than half a step, else round Rivet.
func footwork(f: BossFight, brain: BossBrain) -> void:
	var read: BossRead = brain.seen
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	brain.mover.face(f, brain, to)
	if _step_left > 0:
		_step_left -= 1
		f.body.pos += _step
		if _step_left == 0:
			_rest_left = BossAttack.ticks(BossAttack.opt(_cfg, "rest_s", 0.1))
		return
	if _rest_left > 0:
		_rest_left -= 1
		return
	var step_m: float = BossAttack.opt(_cfg, "step_m", 0.8)
	var off: float = read.dist - BossAttack.opt(_cfg, "guard_m", 2.0)
	var dir: Vector2 = to * signf(off)
	if absf(off) <= step_m * 0.5:
		_side = (
			signf(read.orbit_dps) if absf(read.orbit_dps) >= brain.table.strafe_cut_dps else -_side
		)
		dir = to.orthogonal() * _side
	_step_left = maxi(BossAttack.ticks(BossAttack.opt(_cfg, "step_s", 0.13)), 1)
	_step = dir * step_m / float(_step_left)
	steps += 1


## Rivet began a swing at `dist` with the dodge not ready: the blade takes it when the parry is.
func parry(f: BossFight, read: BossRead) -> bool:
	var row: Dictionary = BossAttack.opt_object(_cfg, "parry")
	var front: bool = read.dist > 0.01 and f.body.facing.dot(read.rel / read.dist) > 0.3
	if row.is_empty() or f.now() < _parry_ready or not front:
		return false
	if read.dist > BossAttack.opt(row, "reach_m", 0.0):
		return false
	parry_left = maxi(BossAttack.ticks(BossAttack.opt(row, "s", 0.3)), 1)
	_parry_ready = f.now() + parry_left + BossAttack.ticks(BossAttack.opt(row, "cd_s", 3.0))
	parries += 1
	_step_left = 0
	return true


## Every tick: the hop carries him; the cover runs out; a swing of Rivet's inside it is a clash
## (once per parry).
func step(f: BossFight, swinging: bool) -> void:
	beat.step(f, f.brain.seen.hp_frac if f.brain != null else 1.0)
	if dodge_left > 0:
		dodge_left -= 1
		f.body.pos += _dodge_step
	if parry_left <= 0:
		return
	parry_left -= 1
	if swinging and f.now() - clash_tick > parry_left + 30:
		clash_tick = f.now()
		clashes += 1


## His blade covers him this tick (KrumpHook: nothing reaches his body).
func covered() -> bool:
	return parry_left > 0


func telemetry() -> Dictionary:
	return {
		"steps": steps,
		"parries": parries,
		"clashes": clashes,
		"deflects": deflect.count,
		"beat": beat.telemetry(),
	}


## The hop out of Rivet's swing: back and to a side; no attack starts until it ends (the caller).
func _dodge(f: BossFight, seen: BossRead) -> void:
	var away: Vector2 = -seen.rel.normalized() if seen.dist > 0.01 else -f.body.facing
	side = -side
	var dir: Vector2 = (away + away.orthogonal() * 0.5 * side).normalized()
	dodge_left = table.dodge_ticks
	_dodge_step = dir * table.dodge_m / float(table.dodge_ticks)
	_dodge_ready = f.now() + table.dodge_ticks + table.dodge_cd
	dodges += 1


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_step_left)
	out.put_32(_rest_left)
	out.put_32(parry_left)
	out.put_32(_parry_ready)
	out.put_float(_side)
	out.put_32(dodge_left)
	out.put_32(_dodge_ready)
	out.put_32(dodges)
	if beat.on():
		beat.write_state(out)
	deflect.write_state(out)
