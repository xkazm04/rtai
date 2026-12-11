class_name KingSteps
extends RefCounted
## n37 agility: the King's two steps with intent on foot (--boss-brain; king.json `steps`).
## - The sidestep: Rivet winds up a swing in his face and the King is free: he hops `side.m`
##   metres across the blow and a little back (`side.back_k`), so the swing meets air, and the
##   whiff is then his to punish (the reaction rows do that). Once per `side.cd_s`: the other
##   swings he takes or answers.
## - The cut-off: Rivet circles or backs off (the orbit or kite habit counts) between `cut.from_m`
##   and `cut.to_m`: he runs `cut.s` seconds at `cut.mps` at where Rivet will be in `cut.lead_s`,
##   not at where he is, so the circle closes on him. Once per `cut.cd_s`.
## - The flank: Rivet holds his guard up in his face (the turtle habit counts): he does not hammer
##   the shield, he hops `flank.m` round him, across and a little in, and strikes from where the
##   guard does not face (a guard only takes a blow it faces). Once per `flank.cd_s`.
## No blow starts during a step (KingMoves holds the pick). Sim state: hashed by KingMoves.

enum Kind { NONE, SIDE, CUT }

var side: Dictionary = {}
var cut: Dictionary = {}
var flank: Dictionary = {}
var kind: Kind = Kind.NONE
## Ticks of the step left, and the way it goes (a unit vector; the cut-off re-aims each tick).
var left: int = 0
var dir: Vector2 = Vector2.ZERO
var sidesteps: int = 0
var cutoffs: int = 0
var flanks: int = 0
var _mps: float = 0.0
var _side_ready: int = 0
var _cut_ready: int = 0
var _flank_ready: int = 0
var _hand: float = 1.0


func _init(cfg: Dictionary = {}) -> void:
	side = BossAttack.opt_object(cfg, "side")
	cut = BossAttack.opt_object(cfg, "cut")
	flank = BossAttack.opt_object(cfg, "flank")


## One idle tick on foot. True while a step carries him (the caller moves nothing else).
func step(f: BossFight, brain: BossBrain, stride: KingStride) -> bool:
	var read: BossRead = brain.seen
	var to: Vector2 = read.rel / read.dist if read.dist > 0.01 else f.body.facing
	if left <= 0:
		_begin(f.now(), read, brain.habits, to)
	if left <= 0:
		kind = Kind.NONE
		return false
	left -= 1
	var mps: float = _mps
	if kind == Kind.CUT:
		dir = lead_dir(read, BossAttack.opt(cut, "lead_s", 0.0))
		if read.dist <= BossAttack.opt(cut, "from_m", 0.0) * 0.6:
			left = 0  # he is on him
	brain.mover.face(f, brain, to)
	stride.vel = dir * mps  # a hop off the mark, not a walk getting up to speed
	f.body.pos += stride.vel * SimClock.TICK_DT
	return true


## The way to where Rivet will be in `lead_s` seconds.
static func lead_dir(read: BossRead, lead_s: float) -> Vector2:
	var at: Vector2 = read.rel + read.vel * lead_s
	return at.normalized() if at.length() > 0.01 else Vector2.RIGHT


## The sidestep's way: across the line to Rivet (`to`), to `hand`'s side, a little back.
static func side_dir(to: Vector2, hand: float, back_k: float) -> Vector2:
	return (to.orthogonal() * hand - to * back_k).normalized()


func _begin(now: int, read: BossRead, habits: BossHabits, to: Vector2) -> void:
	var floor_k: float = habits.table.level_floor
	var near: bool = read.dist <= BossAttack.opt(side, "range_m", 0.0)
	if not side.is_empty() and now >= _side_ready and read.winding and near:
		_side_ready = _hop(now, side, to, BossAttack.opt(side, "back_k", 0.0))
		sidesteps += 1
		return
	var shut: bool = read.guarding and habits.level(BossHabits.TURTLE) >= floor_k
	if not flank.is_empty() and now >= _flank_ready and shut:
		if read.dist <= BossAttack.opt(flank, "range_m", 0.0):
			_flank_ready = _hop(now, flank, to, -BossAttack.opt(flank, "in_k", 0.0))
			flanks += 1
			return
	var circling: bool = habits.level(BossHabits.ORBIT) >= floor_k
	var leaving: bool = habits.level(BossHabits.KITE) >= floor_k
	var from: float = BossAttack.opt(cut, "from_m", INF)
	var band: bool = read.dist >= from and read.dist <= BossAttack.opt(cut, "to_m", 0.0)
	if not cut.is_empty() and now >= _cut_ready and band and (circling or leaving):
		kind = Kind.CUT
		_mps = BossAttack.opt(cut, "mps", 0.0)
		left = BossAttack.ticks(BossAttack.opt(cut, "s", 0.0))
		_cut_ready = now + left + BossAttack.ticks(BossAttack.opt(cut, "cd_s", 0.0))
		cutoffs += 1


## Starts a hop of `cfg` (m, mps, cd_s) across the line to Rivet, `back_k` of it backwards
## (negative: inwards, round him). Returns the tick the hop is ready again.
func _hop(now: int, cfg: Dictionary, to: Vector2, back_k: float) -> int:
	kind = Kind.SIDE
	_hand = -_hand  # he does not always go the same way
	dir = side_dir(to, _hand, back_k)
	_mps = BossAttack.opt(cfg, "mps", 1.0)
	left = BossAttack.ticks(BossAttack.opt(cfg, "m", 0.0) / _mps)
	return now + left + BossAttack.ticks(BossAttack.opt(cfg, "cd_s", 0.0))


func telemetry() -> Dictionary:
	return {"sidesteps": sidesteps, "cutoffs": cutoffs, "flanks": flanks}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(kind)
	out.put_32(left)
	out.put_float(dir.x)
	out.put_float(dir.y)
	out.put_32(_side_ready)
	out.put_32(_cut_ready)
	out.put_32(_flank_ready)
	out.put_float(_mps)
	out.put_float(_hand)
