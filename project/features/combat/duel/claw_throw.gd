class_name ClawThrow
extends RefCounted
## n44 (--impact-n44): the simulation's side of a claw finisher that takes hold. Rivet has the dead
## man overhead, turns with him, and throws him at the nearest enemy still on his feet; whoever the
## body meets is held as a parried one is (stance.json foe_hold_ticks) and shoved off his spot. No
## damage, and no second charge on his stance: the finisher's ring already took it. The clock, the
## line and the landing are decided here; ClawHold and FinaleHold draw what this says.

const FLAG: String = "--impact-n44"
## Too big to lift or bolted down: they keep their own finish.
const TOO_BIG: Array[StringName] = [&"sentry_turret", &"war_machine"]
const RELEASE_AT: int = 16
const FLIGHT: int = 13
const REACH_M: float = 2.8
const SHORT_M: float = 0.9  # he comes down at the feet, not on the head
const MIN_M: float = 1.2
const RING_M: float = 4.4
const FAN: float = 0.35  # cos of the widest throw off his facing
## The body reaches this far from its middle: across the pavement, and in the air on its way.
const LIES_M: float = 0.9
const FLIES_M: float = 0.3
## Lighter than this (hit_feel.json mass_scale) and a flying man moves him.
const HEAVY: float = 0.3
const SHOVE_MPS: float = 2.3

const LOG: StringName = &"impact"

static var _on: int = -1

var victim: Fighter
var at_tick: int
var released: int = -1
## True when something else ended the hold early: the picture drops its pose.
var cut: bool = false
var line: Vector2
var to: Vector2
var struck: Array[int] = []
## The enemy he throws at, -1 when nobody is in reach.
var aimed: int = -1
var _melee: PlayerMelee
var _starts: int
var _shots: int
var _hurt: int


static func on() -> bool:
	if _on < 0:
		_on = 1 if LaunchArgs.on(FLAG) else 0
	return _on == 1


static func set_on(value: bool) -> void:
	_on = 1 if value else 0


## The finisher is landing on `h`: he is lifted when it kills him and the claw does it. Before the
## blow, so the views that hear of the kill find it; a victim who lives drops it on the next tick.
static func begin(arena: CombatArena, h: Fighter, melee: PlayerMelee) -> void:
	if not on() or not h.alive() or melee.weapon_id != MeleeTable.CLAW or TOO_BIG.has(h.archetype):
		return
	if not GauntletCombat.regular_wave(arena):  # the only fights whose dead are held and thrown
		return
	var t: ClawThrow = ClawThrow.new()
	t.victim = h
	t.at_tick = arena.tick
	t._melee = melee
	t._starts = melee.combo.starts
	t._shots = _fired(arena)
	t._hurt = arena.rivet.hurt_tick
	t._aim(arena)
	arena.duel.thrown.append(t)


## The throw that carries `h`, null when none does.
static func of(arena: CombatArena, h: Fighter) -> ClawThrow:
	if arena.duel != null:
		for t: ClawThrow in arena.duel.thrown:
			if t.victim == h:
				return t
	return null


## Every tick after the pilot's own moves: his hands are needed elsewhere, he lets go.
static func watch(arena: CombatArena, motion: PlayerMotion, melee: PlayerMelee) -> void:
	if arena.duel != null:
		for t: ClawThrow in arena.duel.thrown:
			if t.released < 0:
				t._hands(arena, motion, melee)


func _hands(arena: CombatArena, motion: PlayerMotion, melee: PlayerMelee) -> void:
	var swings: bool = melee != _melee and melee.busy()
	swings = swings or _melee.combo.starts != _starts
	var fires: bool = _fired(arena) != _shots
	cut = swings or fires or motion.phase == PlayerMotion.Phase.ROLL


## Once per arena tick, after every blow and round of the tick.
static func step_all(arena: CombatArena, all: Array[ClawThrow]) -> void:
	for i: int in range(all.size() - 1, -1, -1):
		if all[i].victim.alive() or all[i]._step(arena):
			all.remove_at(i)


## True once he has come down.
func _step(arena: CombatArena) -> bool:
	var age: int = arena.tick - at_tick
	if released < 0:
		cut = cut or not arena.rivet.alive() or arena.rivet.hurt_tick != _hurt
		_aim(arena)
		if not cut and age < RELEASE_AT:
			return false
		released = age
	var flown: int = age - released
	_meet(arena, arena.rivet.pos.lerp(to, minf(flown / float(FLIGHT), 1.0)), FLIES_M)
	if flown < FLIGHT:
		return false
	_meet(arena, to, LIES_M)
	Log.info(LOG, "thrown at %d, meets %d, tick %d" % [aimed, struck.size(), arena.tick])
	return true


## Where the body comes down (m): short of the nearest standing enemy in the throw's fan, a kneeling
## one when nobody stands, else straight on; never through a wall.
func _aim(arena: CombatArena) -> void:
	var from: Vector2 = arena.rivet.pos
	line = arena.rivet.facing
	var run: float = REACH_M
	aimed = -1
	var best: float = INF
	for f: Fighter in arena.hostiles:
		var gap: float = from.distance_to(f.pos)
		if not _stands(f) or gap > RING_M or gap < MIN_M:
			continue
		if from.direction_to(f.pos).dot(arena.rivet.facing) < FAN:
			continue
		var cost: float = gap + (RING_M if arena.duel.stance.broken(f.id) else 0.0)
		if cost < best:
			best = cost
			aimed = f.id
			line = from.direction_to(f.pos)
			run = maxf(gap - SHORT_M, MIN_M * 0.6)
	while run > 0.3 and arena.walls != null and arena.walls.blocks(from, from + line * run):
		run -= 0.4
	to = from + line * maxf(run, 0.0)


func _stands(f: Fighter) -> bool:
	return f != victim and f.alive() and f.exposed


func _meet(arena: CombatArena, at: Vector2, reach: float) -> void:
	for f: Fighter in arena.hostiles:
		if not _stands(f) or struck.has(f.id):
			continue
		if f.pos.distance_to(at) > reach + f.radius_m:
			continue
		if arena.walls != null and arena.walls.blocks(at, f.pos):
			continue
		struck.append(f.id)
		_reel(arena, f)


func _reel(arena: CombatArena, f: Fighter) -> void:
	if f.kind != Fighter.Kind.GUARD or f.brain_owned or FightShove.mass_scale(f) < HEAVY:
		return
	StanceBreak.hold(arena, f, StanceTable.shipped().foe_hold_ticks)
	var w: WeaponSpec = WeaponSpec.new()
	w.id = &"thrown_body"
	w.kind = WeaponSpec.Kind.BULLET
	w.hit_class = &"heavy"
	w.knockback_mps = SHOVE_MPS
	PlayerShock.areas_of(arena).shove.land(arena, f, w, line, false)
	arena.duel.stance.tally.knocked.emit(f, line)


static func _fired(arena: CombatArena) -> int:
	return arena.gun.shots_fired if arena.gun != null else 0


func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(victim.id)
	out.put_32(at_tick)
	out.put_32(released)
	out.put_float(to.x)
	out.put_float(to.y)
	out.put_32(struck.size())
