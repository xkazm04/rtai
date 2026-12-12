class_name BossFinish
extends RefCounted
## --boss-brain with --stance=on: while a boss is DOWN after a stance break, a melee swing of
## Rivet's within reach, facing him, is a finisher. Rivet cannot be hurt for finish.safe_s, the
## blow takes the row's stance.finish_hp (boss_brain.json finish.hp without one) finish.hit_s
## in, and the boss rises finish.tail_s later. One per break. Beat: Duel.FINISH.

var count: int = 0
var _left: int = 0
var _hit_at: int = -1
var _done: bool = false
var _starts: int = -1


## Once per tick, before the fight steps (BossBrain.tick).
func step(arena: CombatArena, f: BossFight, melee: PlayerMelee) -> void:
	var swung: bool = _starts >= 0 and melee.combo.starts != _starts
	_starts = melee.combo.starts
	if _left > 0:
		_left -= 1
		arena.rivet.exposed = false
		if _left == _hit_at:
			_blow(arena, f)
		return
	var ready: bool = swung and in_reach(arena.rivet, f.body)
	if f.brain != null and f.brain.defence != null:
		ready = f.brain.defence.follow_up(swung, ready)
	if f.state != BossFight.State.DOWN:
		_done = false
		return
	if _done or not ready or not DuelParry.on(arena):
		return
	start(arena, f)


## Begins the finisher on the DOWN boss `f` (step() checks the swing and the reach).
func start(arena: CombatArena, f: BossFight) -> void:
	var table: BossBrainTable = f.brain.table
	_done = true
	_left = maxi(table.finish_safe, table.finish_hit + 1)
	_hit_at = _left - table.finish_hit
	if f.brain.defence != null and f.brain.defence.riposte:
		f.down_ticks = maxi(f.down_ticks, f.t + table.finish_hit + table.finish_tail)
	arena.rivet.exposed = false


func active() -> bool:
	return _left > 0


## Rivet within the finisher's reach of `boss`, facing him (stance.json finish).
static func in_reach(r: Fighter, boss: Fighter) -> bool:
	var table: StanceTable = StanceTable.shipped()
	var to: Vector2 = boss.pos - r.pos
	if to.length() > table.reach_m + boss.radius_m:
		return false
	return to.length() < 0.01 or to.normalized().dot(r.facing) >= table.cone_dot


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_left)
	out.put_32(count)


func _blow(arena: CombatArena, f: BossFight) -> void:
	if f.state != BossFight.State.DOWN:
		return
	var hp: float = BossAttack.opt(f.spec.stance, "finish_hp", f.brain.table.finish_hp)
	var took: float = f.hurt(hp / maxf(f.down_k, 0.001))
	f.down_ticks = mini(f.down_ticks, f.t + f.brain.table.finish_tail)
	count += 1
	if f.brain.defence != null:
		f.brain.defence.finish(arena, f)
	if arena.duel != null:
		arena.duel.beat(arena, Duel.FINISH)
	Log.info("bosses", "%s finished: %.1f hp, tick %d" % [f.spec.id, took, f.now()])
