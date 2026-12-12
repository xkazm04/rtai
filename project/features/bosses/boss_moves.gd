class_name BossMoves
extends RefCounted
## How a boss's body moves and what its attacks do beyond the shared zone hit. The framework's
## default: walk toward Rivet between attacks (holding `keep_m`), stand still through a tell, and
## for a CHARGE drive the body along the locked aim at move_mps. A boss with its own needs (King's
## throne-car, Servo's rotor dash) names a script in bosses.json (`features/bosses/<id>/`) that
## extends this class and overrides only what differs.

## A walk that made less than this share of its step (cover pushed it back) is blocked.
const STUCK_K: float = 0.3
## Ticks a blocked walk sidesteps around what blocks it (a crate row, the stalled car).
const DETOUR_TICKS: int = 45

## The distance the default walk stops at.
var keep_m: float = 4.0
## The walk's speed factor (an add under its boss's buff; 1 = the row's move_mps).
var speed_k: float = 1.0
var _from: Vector2 = Vector2.ZERO
var _want: float = 0.0
var _t: int = -2
var _detour: int = 0
var _side: float = 1.0


## Between attacks (IDLE): close in on the target, sidestepping when cover blocks the way.
func idle_step(f: BossFight, target: Vector2) -> void:
	var d: Vector2 = target - f.body.pos
	if f.t == _t + 1 and _want > 0.0 and _from.distance_to(f.body.pos) < _want * STUCK_K:
		_side = -_side if _detour > 0 else (1.0 if f.body.id % 2 == 0 else -1.0)
		_detour = DETOUR_TICKS
	_t = f.t
	_want = 0.0
	_from = f.body.pos
	if d.length() > keep_m:
		var dir: Vector2 = d.normalized()
		if _detour > 0:
			_detour -= 1
			dir = (dir * 0.3 + dir.orthogonal() * _side).normalized()
		_want = f.spec.move_mps * speed_k * SimClock.TICK_DT
		f.body.pos += dir * _want
	if d.length() > 0.01:
		f.body.facing = d.normalized()


## Between attacks under --boss-brain, in place of idle_step: the brain's default (dash in on a
## far or kiting Rivet, strafe at mid range, always face him). A boss script overrides it and may
## read brain.seen (BossRead), brain.habits and brain.mover.
func brain_step(f: BossFight, brain: BossBrain) -> void:
	brain.mover.step(f, brain)


## Under --boss-brain, after brain_step: true = no blow starts this tick (a boss script's own
## rhythm: Torque's breath between phrases). Default: the picker is never held.
func holds_pick(_f: BossFight, _brain: BossBrain) -> bool:
	return false


## Under --boss-brain: the picker's factor on row `id`'s weight (a boss script that learns which
## of its rows Rivet beats: Torque). Default 1: the table's weights as they are.
func pick_k(_id: StringName) -> float:
	return 1.0


## n38 (opt-in): where a tell whose aim still tracks looks this tick (King leads a moving Rivet).
## Default: Rivet himself, as it always did.
func track_target(_f: BossFight, target: Vector2) -> Vector2:
	return target


## Each tick a tell can still turn (n38 x-tells): turn toward track_target. A boss may override it
## to lead a moving target or offset its landing (Torque).
func track_windup(f: BossFight, target: Vector2) -> void:
	BossTurn.track(f, track_target(f, target))


## Each tick of the active window. Return true when the target is struck this tick (the fight
## lands the damage once per attack).
func active_step(f: BossFight, target: Vector2, target_r: float) -> bool:
	var a: BossAttack = f.attack
	if a.shape == BossAttack.Shape.CHARGE:
		var travelled: float = f.origin.distance_to(f.body.pos)
		if travelled < a.range_m:
			f.body.pos += f.aim * a.move_mps * SimClock.TICK_DT
		return BossZone.body_hits(f.body.pos, f.body.radius_m, a, target, target_r)
	return BossZone.hits(a, f.origin, f.aim, target, target_r)


## A stun of `ticks` on the body does not daze this boss (BossHook). Default: every stun dazes.
func shrugs(_ticks: int) -> bool:
	return false


## Once, by whoever builds the fight (BossHook): a boss script takes its own named RNG streams
## here (Servo's swarm), never a global or an unnamed one.
func bind(_f: BossFight, _rng: RngRegistry) -> void:
	pass


## Every tick in every state but DEFEATED, before the state's own step: damage that lands outside
## the active window (Servo's parcels, a late coin hail). The fight adds it to what it returns.
func tick(_f: BossFight, _target: Vector2, _target_r: float) -> float:
	return 0.0


## Extra hittable bodies the boss owns this tick (Servo's drones): BossHook keeps exactly these in
## the arena's hostiles (added when new, removed when gone), so every weapon and ghost hits them;
## the boss script reads their hp back itself. Default: none.
func bodies() -> Array[Fighter]:
	return []


## What a duelling player at `me` strikes when no add is nearer (the duel bot asks): a body of
## the boss script within `within` m (Kronk's magnet stuck in the ground), else `boss`.
func strike_first(_me: Vector2, _within: float, boss: Fighter) -> Fighter:
	return boss


## The way out of the boss script's own hazards that land outside the attack zone (Servo's drop
## rings, a late hail) for a body at `at` with clearance `r`, or zero when none threatens it. Only
## what a player can see by now: the bot reads it (BossBot). Default: none.
func threat_away(_at: Vector2, _r: float) -> Vector2:
	return Vector2.ZERO


## The phase changed (after its transition): a boss swaps its body or arena here.
func phase_entered(_f: BossFight, _phase: int) -> void:
	pass


## Solid boxes the boss script owns this tick (Servo's landed CS crates): BossHook keeps exactly
## these in the stage's ArenaWalls, so they push Rivet, the adds and the boss out and stop shots
## both ways, like the arena's own cover. Default: none.
func solids() -> Array[Rect2]:
	return []


## The boss script's own numbers for the bot's table (BossHook.telemetry, under `moves`).
func telemetry() -> Dictionary:
	return {}


## Extra state for the replay hash (a boss script that overrides it calls super first).
func write_state(out: StreamPeerBuffer) -> void:
	out.put_32(_detour)
	out.put_float(_side)


## The per-boss moves `path` names, or the default (logged when the path is broken).
static func make(path: String) -> BossMoves:
	if path.is_empty() or not path.begins_with("res://features/bosses/"):
		return BossMoves.new()
	if not ResourceLoader.exists(path):
		Log.warn("bosses", "moves %s not found: default moves" % path)
		return BossMoves.new()
	var scr: GDScript = load(path) as GDScript
	var obj: Variant = scr.new() if scr != null and scr.can_instantiate() else null
	if not obj is BossMoves:
		Log.warn("bosses", "%s does not extend BossMoves: default moves" % path)
		return BossMoves.new()
	return obj
