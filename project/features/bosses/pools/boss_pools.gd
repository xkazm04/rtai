class_name BossPools
extends RefCounted
## `--boss-pools=on`: what a boss spills (BossMoves.spills) stays on the floor as pools. Each is
## told before it bites, spreads, and dries; together they never cover more than the phase's share
## of the floor and never close Rivet's way out (BossPoolWay). Rivet's use for them: the boss's own
## charge through a live pool shorts him and spends it, so a pool between the two is worth having.

## A body's clearance (m) round every pool and solid when the way out is checked.
const BODY_M: float = 0.45
## He shorts himself through a pool's middle, not by clipping its edge (a share of its radius).
const HEART_K: float = 0.55
## How far ahead of a step steer() reads the floor.
const LOOK_M: float = 1.2

var pools: Array[BossPool] = []
var tuning: BossPoolTuning
var bounds: Rect2
## The last pool the boss shorted himself on (views: the burst) and its tick.
var short_at: Vector2 = Vector2.ZERO
var short_tick: int = -1000000
## Pools the floor had no room for (its share, or Rivet's way out).
var refused: int = 0
var _stood: int = 0
var _made: int = 0
var _shorts: int = 0
var _bites: int = 0
var _hurt: float = 0.0
var _most: float = 0.0


static func from_flags(boss_id: StringName, floor_rect: Rect2) -> BossPools:
	return make(boss_id, floor_rect) if LaunchArgs.on("--boss-pools") else null


static func make(boss_id: StringName, floor_rect: Rect2) -> BossPools:
	var t: BossPoolTuning = BossPoolTuning.shipped(boss_id)
	if t == null:
		return null
	var p: BossPools = BossPools.new()
	p.tuning = t
	p.bounds = floor_rect
	return p


func step(arena: CombatArena, f: BossFight, solids: Array[Rect2], stance: BossStance) -> void:
	for p: BossPool in pools:
		p.age += 1
	pools = pools.filter(func(p: BossPool) -> bool: return not p.gone())
	if f.state == BossFight.State.DEFEATED:
		_dry_all()
		return
	for at: Vector2 in f.moves.spills():
		_spill(at, f.phase, arena.rivet, solids)
	_most = maxf(_most, covered())
	_short(f, stance)
	_bite(arena, f)


## The share of the fight's floor under pools now, overlaps counted twice (never an underestimate).
func covered() -> float:
	var sum: float = 0.0
	for p: BossPool in pools:
		sum += PI * p.radius() * p.radius()
	return sum / bounds.get_area()


func _spill(at: Vector2, phase: int, rivet: Fighter, solids: Array[Rect2]) -> void:
	for p: BossPool in pools:
		if p.pos.distance_to(at) < tuning.full_m:
			p.top_up()
			return
	var full: float = PI * tuning.full_m * tuning.full_m * float(pools.size() + 1)
	if full > tuning.cover(phase) * bounds.get_area() or not _way(at, rivet, solids):
		refused += 1
		return
	_made += 1
	pools.append(BossPool.at(at, tuning))


func _way(at: Vector2, rivet: Fighter, solids: Array[Rect2]) -> bool:
	var way: BossPoolWay = BossPoolWay.new(bounds, solids, BODY_M)
	way.wet(at, tuning.full_m + BODY_M)
	for p: BossPool in pools:
		way.wet(p.pos, tuning.full_m + BODY_M)
	return way.open(rivet.pos, tuning.exit_m, tuning.open_min)


## His charge through a live pool: the pool is spent and he pays for it.
func _short(f: BossFight, stance: BossStance) -> void:
	if f.state != BossFight.State.ACTIVE or f.attack.shape != BossAttack.Shape.CHARGE:
		return
	for p: BossPool in pools:
		if not p.live() or p.pos.distance_to(f.body.pos) > p.radius() * HEART_K:
			continue
		pools.erase(p)
		_shorts += 1
		short_at = p.pos
		short_tick = f.now()
		Log.info("bosses", "%s shorted in his own pool, tick %d" % [f.spec.id, f.now()])
		@warning_ignore("return_value_discarded")
		f.hurt(tuning.short_hp)
		if stance != null:
			stance.short()
		return


func _bite(arena: CombatArena, f: BossFight) -> void:
	var r: Fighter = arena.rivet
	if not r.alive() or not r.exposed or not wet(r.pos):  # a roll clears it
		_stood = 0
		return
	_stood += 1
	if _stood < tuning.grace or (_stood - tuning.grace) % tuning.bite_every != 0:
		return
	var before: float = r.hp
	arena.hit_dir = Vector2.ZERO
	arena.hit_at = r.pos
	arena.damage(r, tuning.bite, f.body.id, &"boss_pool")
	_bites += 1
	_hurt += before - r.hp


func wet(at: Vector2) -> bool:
	return pools.any(func(p: BossPool) -> bool: return p.live() and p.holds(at))


## The way out of every pool that holds a body of clearance `r` at `at`, told ones included (a
## player walks out of them while they are still harmless); zero = clear floor.
func away(at: Vector2, r: float) -> Vector2:
	var out: Vector2 = Vector2.ZERO
	for p: BossPool in pools:
		var off: Vector2 = at - p.pos
		if p.dried() <= 0.0 and off.length() < p.radius() + r:
			out += off.normalized() if off.length() > 0.05 else Vector2.RIGHT
	return out.normalized() if out.length() > 0.01 else Vector2.ZERO


## `move` as a player walks it: out of a pool he is in, round the edge of one in his way.
func steer(at: Vector2, move: Vector2, r: float) -> Vector2:
	var out: Vector2 = away(at, r)
	if out != Vector2.ZERO:
		return (out + move * 0.3).normalized()
	var back: Vector2 = away(at + move.limit_length(1.0) * LOOK_M, r)
	if back == Vector2.ZERO:
		return move
	var along: Vector2 = back.orthogonal()
	return along if along.dot(move) >= 0.0 else -along


func _dry_all() -> void:
	for p: BossPool in pools:
		p.age = maxi(p.age, tuning.warn + tuning.live)


func telemetry() -> Dictionary:
	return {
		"made": _made,
		"refused": refused,
		"shorts": _shorts,
		"bites": _bites,
		"hurt": _hurt,
		"covered_max": _most,
	}


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_stood)
	out.put_32(pools.size())
	for p: BossPool in pools:
		out.put_float(p.pos.x)
		out.put_float(p.pos.y)
		out.put_32(p.age)
