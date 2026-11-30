class_name MeleeWound
extends RefCounted
## n7-melee (combat-notes' next step 1): Rivet's melee hit that does not kill (a riot cop or SWAT
## at 2 hp takes the claw's 1, the katana's 1.5) played no wound: PlayerMelee lands through
## CombatArena.damage, which emits no struck. CombatArena.wounded (view only) now reports it, and
## this gate queues the melee wound family along Rivet -> victim once per strike: the chainsaw
## grind lands every tick, so a victim wounded less than GAP_TICKS ago is skipped.
## Render only: it reads the arena and writes nothing back. `--soft-swing` = none (the night's).

## About one strike's active window plus its follow-through (the chainsaw grind restarts the
## wound at most every 12 ticks, 5 a second, instead of 60).
const GAP_TICKS: int = 12
## n34 react 03y-b: the saw's grind re-queued the wound every 12 ticks, before a 27-tick family
## reached its peak, so the cop never left his aim pose. It now plays the heavy stagger (a drawn
## hit cell, 33 ticks) and queues the next one no sooner than the family ends. `--chain-bite=off`
## = the 12-tick spin (the before).
const SAW_GAP_TICKS: int = 36
const SAW: StringName = &"chainsaw"
## Rivet's melee weapons (rivet-arsenal's PlayerMelee ids; absent from weapons.json). Kept here,
## not on ReactLink: quest 1's slice build loads MeleeFeel, and ReactLink pulls PlasmaScorchView,
## which names the dev-only ArenaRigs (dev/ is not in the slice export: quest 1 failed to load).
const MELEE_IDS: Array[StringName] = [
	&"claw", &"chainsaw", &"electro_baton", &"katana", &"plasma_sword", &"dent_jab"
]

## DECISION n7-melee 2026-11-05: a melee hit that lands damage plays a body wound even on a riot
## cop's front (the claw reaches past the slab). The shield family with its sparks said "blocked"
## while the sim took his hp (he dies on the next jab). False = the slab takes it (the first cut).
static var past_slab: bool = true

var played: int = 0
var gated: int = 0
## Fighter id -> the tick its last wound was queued.
var _last: Dictionary[int, int] = {}
## Fighter id -> the tick a chainsaw wound was last queued on it (its grind stuns him: the stun
## family would redraw over the stagger every frame, so ReactLink.state_family stands aside).
var _saw: Dictionary[int, int] = {}


static func saw_stagger() -> bool:
	return LaunchArgs.value("--chain-bite") != "off"


static func hit_class_of(weapon: StringName, table: ReactTable) -> StringName:
	if weapon == MeleeLethal.BLOCK:
		return MeleeLethal.BLOCK
	if weapon == SAW and saw_stagger():
		return &"heavy"
	return &"melee" if weapon in MELEE_IDS else table.ghost_wound(weapon)


## True while the saw's stagger on fighter `id` is still playing at `tick`.
func sawing(id: int, tick: int) -> bool:
	return saw_stagger() and tick - _saw.get(id, -1000000) < SAW_GAP_TICKS


## Ticks between two wounds on one victim by `weapon`.
static func gap_of(weapon: StringName) -> int:
	return SAW_GAP_TICKS if weapon == SAW and saw_stagger() else GAP_TICKS


## True when a wound on fighter `id` at `tick` plays (and records it); false inside the gap.
func admit(id: int, tick: int, gap: int = GAP_TICKS) -> bool:
	var last: int = _last.get(id, -1000000)
	if tick - last < gap:
		gated += 1
		return false
	_last[id] = tick
	played += 1
	return true


## The pending hit for a non-lethal melee wound on `victim` by `weapon` (empty when it does not
## play): [id, Rivet -> victim dir, lethal false, hit class, cover false, weapon]. A ghost attack
## (the ram, the slam) passes its own class (ReactTable.ghost_wound).
func hit(
	arena: CombatArena, victim: Fighter, weapon: StringName, hit_class: StringName = &"melee"
) -> Array:
	if (
		victim == arena.rivet
		or (hit_class != MeleeLethal.BLOCK and not admit(victim.id, arena.tick, gap_of(weapon)))
	):
		return []
	var d: Vector2 = victim.pos - arena.rivet.pos
	d = d.normalized() if d.length() > 0.001 else -victim.facing
	if weapon == SAW:
		_saw[victim.id] = arena.tick
	return [victim.id, d, false, hit_class, false, weapon]
