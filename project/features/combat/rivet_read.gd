class_name RivetRead
extends RefCounted
## What Rivet's hands and feet do this tick: ONE read for every reader of him. BossBrain keeps its
## own instance (fed in its own tick order, so boss replays stay byte-identical); the squad reads
## the instance StagePilot feeds through `watch`, kept as meta on arena.rivet (CombatArena is
## not a home for it). Fields are this tick's state; `events` lists the openings that began
## this tick, in the order BossBrain opens them (a later one wins): roll_end, reload, whiff,
## guard_broken.

## Meta key on arena.rivet; read only through `of` / `watch`.
const META: StringName = &"rivet_read"
const ROLL_END: StringName = &"roll_end"
const RELOAD: StringName = &"reload"
const WHIFF: StringName = &"whiff"
const GUARD_BROKEN: StringName = &"guard_broken"

var guarding: bool = false
var rolling: bool = false
## A roll began this tick.
var rolled: bool = false
var sprinting: bool = false
## A gun shot left Rivet's hand this tick.
var shooting: bool = false
## A melee hit is playing (any phase).
var swinging: bool = false
## The playing hit has not yet reached its active ticks (a wind-up the target can still read).
var winding: bool = false
var reloading: bool = false
var events: Array[StringName] = []
## The tick `watch` last fed this read (-1 before the first).
var tick: int = -1
var _was: Dictionary[StringName, int] = {}


## The read StagePilot feeds for `arena`, or null before it has fed one.
static func of(arena: CombatArena) -> RivetRead:
	if not arena.rivet.has_meta(META):
		return null
	var r: RivetRead = arena.rivet.get_meta(META)
	return r


## StagePilot, once per tick after Rivet's melee stepped: feeds (creating it) the arena's read.
static func watch(arena: CombatArena, motion: PlayerMotion, melee: PlayerMelee) -> RivetRead:
	var r: RivetRead = of(arena)
	if r == null:
		r = RivetRead.new()
		arena.rivet.set_meta(META, r)
	r.update(arena, motion, melee)
	r.tick = arena.tick
	return r


## Refreshes every field from Rivet's hands.
func update(arena: CombatArena, motion: PlayerMotion, melee: PlayerMelee) -> void:
	var g: PlayerGuard = arena.guard
	var gun: GunHand = arena.gun
	events.clear()
	guarding = g != null and g.up()
	rolling = motion.phase == PlayerMotion.Phase.ROLL
	rolled = _edge(&"rolls", motion.rolls)
	sprinting = motion.sprinting
	shooting = _edge(&"shots", gun.shots_fired if gun != null else 0)
	swinging = melee.busy()
	winding = melee.combo.phase() == MeleeCombo.Phase.WINDUP
	if _edge(&"starts", melee.combo.starts):
		_was[&"landed"] = melee.landed
	var whiff: bool = melee.combo.phase() == MeleeCombo.Phase.RECOVERY
	whiff = whiff and melee.landed == _was.get(&"landed", 0)
	reloading = gun != null and gun.trigger != null and gun.trigger.reloading()
	if _rise(&"roll", rolling) == -1:
		events.append(ROLL_END)
	if _rise(&"reload", reloading) == 1:
		events.append(RELOAD)
	if _rise(&"whiff", whiff) == 1:
		events.append(WHIFF)
	if _rise(&"broken", g != null and g.broken()) == 1:
		events.append(GUARD_BROKEN)


## True when `id` began this tick.
func began(id: StringName) -> bool:
	return id in events


## True when the counter `key` changed since the last tick.
func _edge(key: StringName, value: int) -> bool:
	var changed: bool = _was.has(key) and _was[key] != value
	_was[key] = value
	return changed


## 1 when `key` just turned true, -1 when it just turned false, else 0.
func _rise(key: StringName, on: bool) -> int:
	var before: int = _was.get(key, 0)
	_was[key] = int(on)
	return int(on) - before
