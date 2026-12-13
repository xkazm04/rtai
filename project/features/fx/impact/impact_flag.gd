class_name ImpactFlag
extends RefCounted
## n39 impact: is the impact pass on? `--impact=on`, or the night's umbrella `--n39=on` unless
## `--impact=off` says otherwise. Everything under features/fx/impact asks here.

const FLAG: String = "--impact"
const UMBRELLA: String = "--n39"
const PHASE_KEY: StringName = &"impact_boss_phase"

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flags


static func on() -> bool:
	if mode != &"":
		return mode == &"on"
	if LaunchArgs.has(FLAG):
		return LaunchArgs.value(FLAG) != "off"
	return LaunchArgs.on(UMBRELLA)


## The director's seam decision (n39 round 2): with the impact pass on, the boss's parry star
## (BossParryFlash, 1.9 m for 16 ticks over his body) is always the small one, so the contact's
## own answer (ImpactFx: the flare, the sparks, the held frame) is what the player sees.
static func small_star() -> bool:
	return on()


## The same seam in the street: StanceMarks' parry star (0.9 m, drawn on the overlays above every
## body) sat over Rivet's legs in a clinch; with the pass on it is the small one too (x0.45).
static func star(size_m: float) -> float:
	return size_m * (0.45 if small_star() else 1.0)


## The layer hears a boss change phase (BossStance.enrol calls this at the boss's mount; the
## fight has no arena-level event for it): the phase index and the tick go on the arena as a
## meta. Nothing with the pass off. View side: a meta is not sim state, and the listener only
## writes it.
static func watch_phases(arena: CombatArena, fight: BossFight) -> void:
	if arena == null or fight == null or not on():
		return
	@warning_ignore("return_value_discarded")
	fight.phase_changed.connect(func(index: int, _id: StringName) -> void: phase(arena, index))


## A boss entered phase `index` (0 = the phase a fight opens in: no beat).
static func phase(arena: CombatArena, index: int) -> void:
	if arena != null and index > 0 and on():
		arena.set_meta(PHASE_KEY, Vector2i(index, arena.tick))


## The last phase change noted on `arena` as (index, tick); (0, 0) when there is none.
static func phase_of(arena: CombatArena) -> Vector2i:
	var noted: Vector2i = arena.get_meta(PHASE_KEY, Vector2i.ZERO)
	return noted
