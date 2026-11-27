class_name FoeSigPairGait
extends FoeGait
## Members keep their partner ID even after a death. The lower ID owns the shared swap clock.

var partner_id: int
var pair_index: int
var decided_tick: int = NEVER
var swap_tick: int = NEVER
var suppressor_id: int
var flank: Vector2 = Vector2.INF
var role_tick: int = NEVER


func _init(previous: FoeGait, other_id: int, index: int) -> void:
	partner_id = other_id
	pair_index = index
	mode = previous.mode
	mode_since_tick = previous.mode_since_tick
	settle_until_tick = previous.settle_until_tick
	panic = previous.panic


func take_role(tick: int, holds: bool) -> void:
	role_tick = tick
	var role: Mode = Mode.FIGHT if holds else Mode.TRAVEL
	if mode != role:
		mode_since_tick = tick
	mode = role
	settle_until_tick = tick


func update(tick: int, want: Mode, now: bool, min_ticks: int, settle_ticks: int) -> void:
	if role_tick != tick:
		super.update(tick, want, now, min_ticks, settle_ticks)
