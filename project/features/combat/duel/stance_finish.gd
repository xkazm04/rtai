class_name StanceFinish
extends RefCounted
## A melee swing on a broken enemy. Rivet steps to him through the wind-up, cannot be hurt on the
## way, and the blow takes his row's finish_share of him (a kill for ordinary enemies). Everyone
## near it loses stance, so a herd can fall one finisher after the other. One per PlayerMelee.

## The swing's tail after the cutting ticks: short, so the next finisher can follow at once.
const TAIL_TICKS: int = 5
## Air left between the two bodies when the blow lands.
const GAP_M: float = 0.15

var _foe: Fighter = null
var _safe: int = 0


## The broken enemy a swing along `facing` would finish now, or null: the nearest one in reach.
static func pick(arena: CombatArena, facing: Vector2) -> Fighter:
	if not DuelParry.on(arena):
		return null
	var table: StanceTable = StanceTable.shipped()
	var at: Vector2 = arena.rivet.pos
	var best: Fighter = null
	for f: Fighter in arena.hostiles:
		if not f.alive() or not f.exposed or not arena.duel.stance.broken(f.id):
			continue
		if StanceBreak.row_of(f) == null or at.distance_to(f.pos) > table.reach_m + f.radius_m:
			continue
		if at.direction_to(f.pos).dot(facing) < table.cone_dot or not _clear(arena, at, f.pos):
			continue
		if best == null or at.distance_to(f.pos) < at.distance_to(best.pos):
			best = f
	return best


## True while the swing in `combo` is a finisher.
func playing(combo: MeleeCombo) -> bool:
	return _foe != null and combo.hit_index != 0


## The broken enemy this swing's finisher is on, null outside one (n43 claw: views).
func victim() -> Fighter:
	return _foe


## Once per tick, every tick, before the swing resolves: makes `melee.finish` in a stance fight,
## keeps the cover a finisher gives him, and starts one when a new swing has a broken foe in reach.
static func watch(melee: PlayerMelee, arena: CombatArena, facing: Vector2) -> void:
	if not DuelParry.on(arena):
		return
	if melee.finish == null:
		melee.finish = StanceFinish.new()
	var f: StanceFinish = melee.finish
	arena.duel.stance.ammo.watch(arena)
	if melee.combo.hit_index == 0:
		f._foe = null
	elif melee.combo.starts != melee.starts:
		f._foe = pick(arena, facing)
		f._safe = StanceTable.shipped().safe_ticks if f._foe != null else 0
	if f._safe > 0:
		f._safe -= 1
		arena.rivet.exposed = false


## One tick of a finisher: returns how far Rivet moves (m). Lands on the swing's contact tick.
func step(melee: PlayerMelee, arena: CombatArena) -> Vector2:
	var combo: MeleeCombo = melee.combo
	var h: MeleeHit = combo.current()
	var to: Vector2 = _foe.pos - arena.rivet.pos
	var dir: Vector2 = to.normalized() if to.length() > 0.001 else arena.rivet.facing
	if combo.tick_in <= h.windup:
		arena.rivet.facing = dir
	if combo.tick_in == h.windup:
		melee.landed += 1
		melee.last_land_tick = arena.tick
		melee.last_land_index = combo.hit_index
		ClawThrow.begin(arena, _foe, melee)  # n44: he is lifted and thrown, if this kills him
		_land(arena, combo.table.id, dir)
	elif combo.tick_in >= h.windup + h.active + TAIL_TICKS:
		combo.tick_in = maxi(combo.tick_in, h.length() - 1)
	if combo.tick_in >= h.windup:
		return Vector2.ZERO
	var gap: float = to.length() - arena.rivet.radius_m - _foe.radius_m - GAP_M
	return dir * maxf(gap, 0.0) / float(h.windup - combo.tick_in)


func _land(arena: CombatArena, weapon: StringName, dir: Vector2) -> void:
	if not _foe.alive():
		return
	var table: StanceTable = StanceTable.shipped()
	var share: float = StanceBreak.row_of(_foe).finish_share
	arena.hit_dir = dir
	arena.hit_at = _foe.pos
	var amount: float = _foe.hp if share >= 1.0 else _foe.max_hp * share
	arena.damage(_foe, amount, arena.rivet.id, weapon, MeleeLethal.FINISH)
	if _foe.alive():
		StanceBreak.release(arena, _foe)
	arena.duel.stance.tally.note_finish(_foe, arena.tick, table.chain_ticks)
	arena.duel.beat(arena, Duel.FINISH)
	arena.duel.stance.ammo.feed()
	for f: Fighter in arena.hostiles:
		if f != _foe and f.pos.distance_to(_foe.pos) <= table.ring_m + f.radius_m:
			if _clear(arena, _foe.pos, f.pos):
				@warning_ignore("return_value_discarded")
				StanceBreak.take(arena, f, table.ring_cost)


static func _clear(arena: CombatArena, a: Vector2, b: Vector2) -> bool:
	return arena.walls == null or not arena.walls.blocks(a, b)


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_foe.id if _foe != null else -1)
	out.put_32(_safe)
