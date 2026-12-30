class_name GauntletBoss
extends RefCounted
## The gauntlet's boss wave fields a real boss (features/bosses) in the war machine's place
## (`--gauntlet-boss=on`; default off = the war-machine wave until the owner's play verdict).
## The boss is mounted through BossHook, the same driver as the dev arena's `--boss=`: the fight
## steps after the stage, the brain is on, hits on Rivet go through the CombatArena chokepoint.
## The hook is one more stage hook; its body is a member of the wave, so the wave clears when the
## boss is down.

## Fires with each mounted hook, so a live scene can attach the boss's view (BossView).
signal mounted(hook: BossHook)

const FLAG: String = "--gauntlet-boss"
## How far ahead of Rivet (m) the boss stands when the wave begins.
const AHEAD_M: float = 9.0

static var mode: StringName = &""  # tests: &"on" / &"off" overrides the flag
static var _ids: Array[StringName] = []
static var _read: bool = false


static func on() -> bool:
	return mode == &"on" if mode != &"" else LaunchArgs.value(FLAG) == "on"


## The boss ids the table rotates through, one per boss wave (empty when the flag is off).
static func rotation() -> Array[StringName]:
	var out: Array[StringName] = []
	if on():
		out.assign(ids())
	return out


## The rotation's ids that name a bosses.json row (read once).
static func ids() -> Array[StringName]:
	if not _read:
		_read = true
		var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
		for id: Variant in rules.array(rules.raw, "boss_rotation"):
			if BossSpec.shipped(StringName(str(id))) != null:
				_ids.append(StringName(str(id)))
	return _ids


## The bosses.json row, scaled by gauntlet.json `boss_scale.<id>` (hp_k, damage_k): the boss wave
## is one fight among a street's others, not a duel, so its hp and blows are sized for the street.
static func scaled(id: StringName) -> BossSpec:
	var spec: BossSpec = BossSpec.shipped(id)
	var rules: DataTable = DataTable.open(GauntletStreet.TABLE, GauntletStreet.SCHEMA)
	var scales: Dictionary = rules.raw.get("boss_scale", {})
	if not scales.has(String(id)):
		return spec
	var row: Dictionary = rules.object(scales, String(id))
	spec.hp *= rules.num(row, "hp_k")
	for attack: BossAttack in spec.attacks.values():
		attack.damage *= rules.num(row, "damage_k")
	if LaunchArgs.on("--torque-walls-n45"):
		spec.arena.parked.clear()  # his lot's cars are not on the street: nobody draws them there
	return spec


static func is_boss(kind: StringName) -> bool:
	return on() and ids().has(kind)


## Mounts boss `id` on the street ahead of Rivet; returns its hook (the body is `hook.fight.body`).
func mount(stage: ArenaStage, rng: RngRegistry, id: StringName) -> BossHook:
	var spec: BossSpec = scaled(id)
	var arena: CombatArena = stage.arena
	var ground: Rect2 = arena.squad_ai.pit.bounds
	var at: Vector2 = arena.rivet.pos + Vector2(AHEAD_M, 0.0)
	at = at.clamp(ground.position, ground.end)
	var hook: BossHook = BossHook.new()
	hook.embedded = true
	hook.engage(stage, rng, spec, stage.walls.push_out(at, spec.radius_m), ground)
	hook.fight.start()
	hook.fight.body.archetype = id
	stage.hooks.append(hook)
	arena.announce_boss(id)
	mounted.emit(hook)
	Log.info("gauntlet", "boss %s mounted at %s" % [id, at])
	return hook
