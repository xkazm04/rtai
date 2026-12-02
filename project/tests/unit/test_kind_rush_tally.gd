extends GutTest
## wk 04 AI-01: the rush counter of the kinds probe (dev/foes_n33/kind_rush.gd).

const Rush = preload("res://dev/foes_n33/kind_rush.gd")
const Row = preload("res://dev/foes_n33/kind_row.gd")

var _roster: EnemyRoster = EnemyRoster.shipped(EnemyRoster.TABLE, true)


func _cop() -> Fighter:
	var h: Fighter = Fighter.new()
	h.id = 7
	h.pos = Vector2.ZERO
	h.facing = Vector2.RIGHT
	return h


## Rivet walks in from 12 m to 1 m along +x over `ticks`, from tick 0.
func _rush(rush: Rush, row: Row, h: Fighter, ticks: int, rel_at: int = -1) -> int:
	var arch: EnemyRoster.Archetype = _roster.archetype(&"patrol_cop")
	for t: int in ticks:
		var rivet: Vector2 = Vector2(lerpf(12.0, 1.0, float(t) / float(ticks - 1)), 0.0)
		rush.tick = t
		rush.sample(row, arch, h, rivet, t == rel_at)
	return ticks


func test_a_scripted_rush_on_a_cop_counts_one_entry_and_one_free_kill() -> void:
	var rush: Rush = Rush.new()
	var row: Row = Row.new()
	var h: Fighter = _cop()
	var end: int = _rush(rush, row, h, 120)
	rush.tick = end + 10
	rush.retire(h.id, true)
	assert_eq(row.rush_entries, 1)
	assert_eq(row.rush_free_kills, 1)
	assert_eq(row.rush_answered, 0)


func test_a_hit_inside_the_window_answers_the_rush_and_is_no_free_kill() -> void:
	var rush: Rush = Rush.new()
	var row: Row = Row.new()
	var h: Fighter = _cop()
	var end: int = _rush(rush, row, h, 120, 115)
	var credited: Array[StringName] = [&"patrol_cop"]
	rush.tick = end
	rush.settle(credited)
	rush.tick = end + 10
	rush.retire(h.id, true)
	assert_eq(row.rush_answered, 1)
	assert_eq(row.rush_free_kills, 0)


func test_a_kill_after_the_window_is_not_a_free_kill() -> void:
	var rush: Rush = Rush.new()
	var row: Row = Row.new()
	var h: Fighter = _cop()
	var end: int = _rush(rush, row, h, 120)
	rush.tick = end + Rush.WINDOW_TICKS + 30
	rush.retire(h.id, true)
	assert_eq(row.rush_entries, 1)
	assert_eq(row.rush_free_kills, 0)


func test_facing_away_near_rivet_counts_back_ticks() -> void:
	var rush: Rush = Rush.new()
	var row: Row = Row.new()
	var h: Fighter = _cop()
	h.facing = Vector2.LEFT
	var arch: EnemyRoster.Archetype = _roster.archetype(&"patrol_cop")
	rush.sample(row, arch, h, Vector2(5.0, 0.0), false)
	rush.sample(row, arch, h, Vector2(8.0, 0.0), false)
	assert_eq(row.back_near_ticks, 1)


func test_melee_kinds_are_not_watched() -> void:
	assert_false(Rush.watched(_roster.archetype(&"riot_cop")))
	assert_true(Rush.watched(_roster.archetype(&"swat")))
