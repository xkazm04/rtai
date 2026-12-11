class_name BossBrainMoves
extends RefCounted
## The default movement between attacks under --boss-brain (bosses.json boss row `brain`): always
## face Rivet; dash in when he is beyond dash.when_m or has been kiting; walk in to keep_m; strafe
## at mid range, cutting off the side he circles to. A boss row without a `brain` block walks as
## today (BossMoves.idle_step). A boss script overrides BossMoves.brain_step and may still call
## step() or dash() here.

var dashes: int = 0
## A boss script's own movement holds the pick this tick (a lurch's crouch): set it each tick.
var hold: bool = false
var _dash_left: int = 0
var _ready_tick: int = 0
var _side: float = 1.0
## He is still turning to face Rivet: no blow starts (BossBrain.idle asks dashing()).
var _turning: bool = false


func step(f: BossFight, brain: BossBrain) -> void:
	var read: BossRead = brain.seen
	var cfg: Dictionary = f.spec.brain
	_turning = false
	if cfg.is_empty():
		f.moves.idle_step(f, f.body.pos + read.rel)
		return
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	face(f, brain, to)
	var keep: float = BossAttack.opt(cfg, "keep_m", f.moves.keep_m)
	var dash_cfg: Dictionary = BossAttack.opt_object(cfg, "dash")
	if _dash_left > 0:
		_dash_left = _dash_left - 1 if read.dist > keep else 0
		f.body.pos += to * BossAttack.opt(dash_cfg, "mps", 0.0) * SimClock.TICK_DT
		return
	if wants_dash(f, brain, dash_cfg) and read.dist > keep:
		dash(f, dash_cfg)
		return
	var mps: float = BossAttack.opt(cfg, "move_mps", f.spec.move_mps) * f.moves.speed_k
	var move: Vector2 = to if read.dist > keep else Vector2.ZERO
	if read.dist <= BossAttack.opt(dash_cfg, "when_m", keep):
		move += to.orthogonal() * _strafe_side(f, brain) * BossAttack.opt(cfg, "strafe_k", 0.0)
	f.body.pos += move.limit_length(1.0) * mps * SimClock.TICK_DT


## A dash is due: off cooldown, and Rivet is far (dash.when_m) or a kiter.
func wants_dash(f: BossFight, brain: BossBrain, dash_cfg: Dictionary) -> bool:
	if dash_cfg.is_empty() or f.now() < _ready_tick:
		return false
	var kiting: bool = brain.habits.level(BossHabits.KITE) >= brain.table.level_floor
	return brain.seen.dist > BossAttack.opt(dash_cfg, "when_m", INF) or kiting


## Starts a dash of dash.m metres at dash.mps toward Rivet (it re-aims each tick, stops at keep_m).
func dash(f: BossFight, dash_cfg: Dictionary) -> void:
	var mps: float = BossAttack.opt(dash_cfg, "mps", 1.0)
	_dash_left = BossAttack.ticks(BossAttack.opt(dash_cfg, "m", 0.0) / mps)
	_ready_tick = f.now() + _dash_left + BossAttack.ticks(BossAttack.opt(dash_cfg, "cd_s", 0.0))
	dashes += 1


## Mid-dash, or still turning to face Rivet: BossBrain.idle starts no attack meanwhile.
func dashing() -> bool:
	return _dash_left > 0 or _turning or hold


## Mid-dash only (a boss script's own overlays on the dash).
func lunging() -> bool:
	return _dash_left > 0


## Turns him toward `to` at his rate (BossTurn; snaps without one). While Rivet is outside the
## cone a blow starts from, the pick waits, unless the answer to a Rivet behind is ready.
func face(f: BossFight, brain: BossBrain, to: Vector2) -> void:
	BossTurn.face(f, to)
	var answer: bool = brain.habits.level(BossHabits.BEHIND) >= brain.table.level_floor
	_turning = BossTurn.turning(f, to) and not answer


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_dash_left)
	out.put_32(_ready_tick)
	out.put_float(_side)
	out.put_32(int(_turning))


## The strafe's side: with Rivet's circling when he circles (it cuts him off), else swapping.
func _strafe_side(f: BossFight, brain: BossBrain) -> float:
	var orbit: float = brain.seen.orbit_dps
	if absf(orbit) >= brain.table.strafe_cut_dps:
		_side = signf(orbit)
	elif f.now() % brain.table.strafe_flip == 0:
		_side = -_side
	return _side
