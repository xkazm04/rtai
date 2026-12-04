class_name OverclockReclaim
extends RefCounted
## Health Rivet lost and can still win back: it holds, then fades, and every hit or kill he lands
## returns part of it. `pool` never reaches past the health he is missing.

var pool: float = 0.0
## Run total won back (the gauntlet row).
var won: float = 0.0
var _hold: int = 0
var _gap: int = 0
var _bound: bool = false
var _hit: bool = false


func lose(arena: CombatArena, amount: float, tuning: OverclockTuning) -> void:
	pool = minf(pool + amount, arena.rivet.max_hp - arena.rivet.hp)
	_hold = tuning.hold_ticks


func clear() -> void:
	pool = 0.0


func win(rivet: Fighter, amount: float) -> void:
	if not rivet.alive():
		return
	var back: float = minf(minf(amount, pool), rivet.max_hp - rivet.hp)
	if back <= 0.0:
		return
	pool -= back
	won += back
	rivet.hp += back


func step(arena: CombatArena, tuning: OverclockTuning) -> void:
	if not _bound:
		_bound = true
		@warning_ignore("return_value_discarded")
		arena.damaged.connect(_on_damaged)
	_gap = maxi(0, _gap - 1)
	if _hit and _gap == 0:
		win(arena.rivet, tuning.per_hit)
		_gap = tuning.hit_gap_ticks
	_hit = false
	_hold = maxi(0, _hold - 1)
	if _hold == 0:
		pool = maxf(0.0, pool - tuning.fade_per_tick)
	pool = minf(pool, maxf(0.0, arena.rivet.max_hp - arena.rivet.hp))


func write_state(out: StreamPeerBuffer) -> void:
	out.put_float(pool)
	out.put_32(_hold)
	out.put_32(_gap)


## CombatArena.damaged carries no attacker; only Rivet's side hurts a hostile.
func _on_damaged(
	victim: Fighter, _amount: float, _weapon: StringName, _at: Vector2, _k: float
) -> void:
	_hit = _hit or victim.kind != Fighter.Kind.RIVET
