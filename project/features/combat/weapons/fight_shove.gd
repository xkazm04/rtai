class_name FightShove
extends RefCounted
## Fixed-tick recoil for living fighters. A continuous burst shares a travel allowance
## until its velocity settles. ArenaStage resolves the resulting position against the map.


class Recoil:
	var velocity: Vector2 = Vector2.ZERO
	var remaining_m: float = 0.0


static var on: bool:
	get:
		return LaunchArgs.value("--hit-shove") != "off"
static var _feel: HitFeel
## A fighter's own share of the shove on top of the table's mass_scale, by id (n37 kronk: a
## giant under --boss-brain); empty = every fighter as the table says.
var mass_k: Dictionary[int, float] = {}
var _active: Dictionary[int, Recoil] = {}


static func tuning() -> HitFeel:
	if _feel == null:
		_feel = HitFeel.shipped()
	return _feel


static func mass_scale(f: Fighter) -> float:
	var mass: Dictionary = tuning().shove["mass_scale"]
	return mass.get("boss" if f.kind == Fighter.Kind.BOSS else String(f.archetype), 1.0)


## The share of a push `f` takes on top of the table's mass: its mass_k, 1 without an entry
## (FightShove, HitLink's knock and Rivet's melee shove all scale by it).
static func share(arena: CombatArena, f: Fighter) -> float:
	return arena.areas.shove.mass_k.get(f.id, 1.0) if arena.areas != null else 1.0


## Every round uses the table's speed and class, with weapon overrides for living targets.
func land(arena: CombatArena, f: Fighter, w: WeaponSpec, dir: Vector2, first_burn: bool) -> void:
	if not on or not f.alive() or f == arena.rivet or dir.is_zero_approx():
		return
	if w.knockback_mps >= FightAreas.KNOCKDOWN_MPS or w.kind == WeaponSpec.Kind.THROWN:
		return
	if w.kind == WeaponSpec.Kind.CONE and not first_burn:
		return
	var feel: HitFeel = tuning()
	var cfg: Dictionary = feel.shove
	if not cfg["enabled"]:
		return
	var speed: float = w.knockback_mps * feel.knock_scale(w.hit_class)
	speed = feel.weapon_num(w.id, "shove_mps", speed) * feel.weapon_num(w.id, "shove_scale", 1.0)
	var k: float = mass_scale(f) * mass_k.get(f.id, 1.0)
	if speed <= 0.0 or k <= 0.0:
		return
	var burst_m: float = cfg["burst_m"]
	var cap_mps: float = cfg["cap_mps"]
	if not _active.has(f.id):
		_active[f.id] = Recoil.new()
		_active[f.id].remaining_m = burst_m * k
	var recoil: Recoil = _active[f.id]
	var impulse: Vector2 = dir.normalized() * speed * k
	recoil.velocity = (recoil.velocity + impulse).limit_length(cap_mps * k)
	if w.stun_ticks == 0:
		var ticks: int = roundi(
			feel.weapon_num(w.id, "shove_ticks", feel.stagger_ticks(w.hit_class))
		)
		_hold(arena, f, ticks)


func _hold(arena: CombatArena, f: Fighter, ticks: int) -> void:
	var e: FighterFx = arena.areas.effect(f)
	# The impact tick's area step decrements timers before the next AI decision.
	if e.stun_ticks == 0 or e.hold_look_until >= arena.tick:
		e.hold_look_until = maxi(e.hold_look_until, arena.tick + ticks)
	e.stun_ticks = maxi(e.stun_ticks, ticks + 1)
	if f.archetype == &"war_machine" and arena.squad_ai != null and arena.squad_ai.owns(f):
		var mind: SquadMind = arena.squad_ai.mind_for(f)
		mind.stun_until = maxi(mind.stun_until, arena.tick + ticks + 1)


func step(f: Fighter) -> void:
	var recoil: Recoil = _active.get(f.id)
	if recoil == null:
		return
	var travel: Vector2 = (recoil.velocity * SimClock.TICK_DT).limit_length(recoil.remaining_m)
	f.pos += travel
	recoil.remaining_m = maxf(0.0, recoil.remaining_m - travel.length())
	var decay: float = tuning().shove["decay"]
	var stop_mps: float = tuning().shove["stop_mps"]
	recoil.velocity *= decay
	if recoil.velocity.length() <= stop_mps * mass_scale(f):
		@warning_ignore("return_value_discarded")
		_active.erase(f.id)


func forget(id: int) -> void:
	@warning_ignore("return_value_discarded")
	_active.erase(id)


func moving(id: int) -> bool:
	return _active.has(id)


func holding_wound(f: Fighter, e: FighterFx, tick: int) -> bool:
	return moving(f.id) and tick <= e.hold_look_until


## Default/settled fights retain their original replay encoding.
func write_state(out: StreamPeerBuffer) -> void:
	if _active.is_empty():
		return
	out.put_32(_active.size())
	for id: int in _active:
		var recoil: Recoil = _active[id]
		out.put_32(id)
		out.put_float(recoil.velocity.x)
		out.put_float(recoil.velocity.y)
		out.put_float(recoil.remaining_m)
