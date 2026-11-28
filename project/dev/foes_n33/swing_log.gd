class_name SwingLog
extends RefCounted
## Observe completed releases of the followed foe. A shield winds down to zero before its lunge.
## The guard sees the real killer_id at CombatArena.damage and always returns the original verdict.


class DamageWatch:
	extends PlayerGuard
	var hits: Dictionary[int, int] = {}
	var _source: int = -1
	var _tick: int = -1
	var _before: float = 0.0

	func blocks_melee(
		arena: CombatArena, victim: Fighter, killer_id: int, weapon: StringName, kind: StringName
	) -> bool:
		var blocked: bool = super.blocks_melee(arena, victim, killer_id, weapon, kind)
		if victim == arena.rivet:
			settle(victim.hp)
			if not blocked and kind == &"melee":
				_source = killer_id
				_tick = arena.tick
				_before = victim.hp
		return blocked

	## Close this damage call before the next Rivet damage call, or at the end of the tick.
	func settle(hp: float) -> void:
		if _source >= 0 and hp < _before:
			hits[_source] = _tick
		_source = -1


var damage: DamageWatch = DamageWatch.new()
var rows: PackedStringArray = []
var _foe: Fighter
var _start: int = -1
var _zero: int = -1
var _prev_left: int = 0
var _dodge: int = -1


func observe(arena: CombatArena, foe: Fighter, dodge_at: int) -> void:
	damage.settle(arena.rivet.hp)
	# The tracked fighter can die on the same tick it released, before the camera picks another.
	if _foe != null and _foe != foe:
		_observe_foe(arena, _foe, dodge_at)
		_start = -1
		_prev_left = 0
	_foe = foe
	if foe != null:
		_observe_foe(arena, foe, dodge_at)


func _observe_foe(arena: CombatArena, foe: Fighter, dodge_at: int) -> void:
	var squad: ArenaSquad = arena.squad_ai
	if squad == null or not squad.minds.has(foe.id):
		return
	var mind: SquadMind = squad.minds[foe.id]
	if foe.swing_left > 0 and _prev_left == 0:
		_start = foe.swing_tick
		_zero = -1
		_dodge = -1
	if _start >= 0 and dodge_at >= _start and dodge_at <= arena.tick:
		_dodge = dodge_at
	if _prev_left > 0 and foe.swing_left == 0:
		_zero = arena.tick
	_prev_left = foe.swing_left
	if _start < 0 or _zero < 0:
		return
	var released: bool = (
		mind.agent.shot_tick == arena.tick
		if mind.shield != null
		else (_zero == arena.tick and mind.agent.state == EnemyAgent.State.FIRE)
	)
	if released:
		_log_release(arena, foe)
	if released or mind.shield == null or mind.shield.lunge_left == 0:
		_start = -1


func _log_release(arena: CombatArena, foe: Fighter) -> void:
	var near: int = 0
	for other: Fighter in arena.hostiles:
		if other != foe and other.alive() and other.pos.distance_squared_to(foe.pos) <= 64.0:
			near += 1
	var hit: bool = damage.hits.get(foe.id, -1) == arena.tick
	var dist: float = foe.pos.distance_to(arena.rivet.pos)
	var row: String = (
		"swing foe=%d start=%d zero=%d strike=%d dodge=%d dist=%.2f hit=%d attacker=%d near=%d"
		% [foe.id, _start, _zero, arena.tick, _dodge, dist, int(hit), foe.id if hit else -1, near]
	)
	@warning_ignore("return_value_discarded")
	rows.append(row)
	Log.info("swing", row)
