class_name FuzzFairRules
extends RefCounted
## What a player may call unfair: a melee blow that hurts Rivet must come from a foe that has been
## winding up long enough to be seen, and that stands close enough to touch him.

## The shortest wind-up a player can read at all (0.17 s).
const MIN_TELL_TICKS: int = 10
const OLD_SWING_TICKS: int = 240
const SPARE_M: float = 0.5
## Blows that leave the foe: a jaw on a neck, a canister, a hook, a leap.
const THROWN: Array[StringName] = [&"snap", &"lob", &"hook", &"pounce"]

var _play: WavePlay
var _note: Callable


func _init(play: WavePlay, note: Callable) -> void:
	_play = play
	_note = note
	@warning_ignore("return_value_discarded")
	play.session.stage.arena.damaged.connect(_on_damaged)


## Inside CombatArena.damage, before the blow moves anybody.
func _on_damaged(
	victim: Fighter, amount: float, weapon: StringName, _at: Vector2, _k: float
) -> void:
	var arena: CombatArena = _play.session.stage.arena
	if victim != arena.rivet:
		return
	var told: bool = false
	var near: float = INF
	var last: String = ""
	var spec: EnemyWeapon = null
	for foe: Fighter in arena.hostiles:
		var mind: SquadMind = arena.squad_ai.minds.get(foe.id)
		if mind == null or mind.agent.arch.weapon.id != weapon:
			continue
		spec = mind.agent.arch.weapon
		var wound: int = arena.tick - foe.swing_tick
		var seen: bool = wound >= MIN_TELL_TICKS and wound < OLD_SWING_TICKS
		told = told or (seen and foe.swing_tick >= 0)
		var away: float = foe.pos.distance_to(victim.pos)
		if away < near:
			near = away
			last = "%s, wind-up began %d ticks before" % [FuzzBodyRules.kind_of(foe), wound]
	if spec == null or not spec.melee:
		return
	if not told:
		_note.call(&"no_tell", String(weapon), "%.0f hp by a %s" % [amount, last])
	if weapon not in THROWN and near > spec.reach_m + spec.lunge_m + victim.radius_m + SPARE_M:
		_note.call(&"far_blow", String(weapon), "%.1f m away, %s" % [near, last])
