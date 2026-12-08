extends GutTest
## rivet_melee.json press_buffer_ticks: a press in the last N ticks of a single swing's recovery
## starts the next swing on the first free tick; an earlier press is dropped; mashing never
## double-fires.


func _combo(buffer: int) -> MeleeCombo:
	var table: MeleeTable = MeleeTable.shipped()
	table.press_buffer_ticks = buffer
	return MeleeCombo.new(table)


## Runs ticks until `tick_in` (steps done in the swing) equals `at`, with no presses.
func _advance_to(c: MeleeCombo, at: int) -> void:
	while c.tick_in < at:
		c.step()


func test_the_shipped_buffer_is_on() -> void:
	assert_gt(MeleeTable.shipped().press_buffer_ticks, 0)
	assert_gt(MeleeTable.weapon(&"katana").press_buffer_ticks, 0)


func test_a_press_on_the_buffer_boundary_fires_once_the_swing_ends() -> void:
	var c: MeleeCombo = _combo(4)
	c.press()
	c.step()
	var length: int = c.current().length()
	_advance_to(c, length - 4)
	c.press()  # the first tick inside the buffer
	assert_true(c.queued)
	var guard: int = 0
	while c.starts == 1 and guard < 100:
		c.step()
		guard += 1
	assert_eq(c.starts, 2, "the buffered press started the next swing")
	assert_eq(c.tick_in, 1, "on the first free tick, as a fresh press would")


func test_a_press_one_tick_before_the_buffer_is_dropped() -> void:
	var c: MeleeCombo = _combo(4)
	c.press()
	c.step()
	_advance_to(c, c.current().length() - 5)
	c.press()
	assert_false(c.queued)
	for i: int in 200:
		c.step()
	assert_eq(c.starts, 1)


func test_a_press_in_windup_or_active_is_never_buffered() -> void:
	var c: MeleeCombo = _combo(200)
	c.press()
	c.step()
	c.press()
	assert_false(c.queued)


func test_mashing_a_whole_swing_starts_exactly_one_next_swing() -> void:
	var c: MeleeCombo = _combo(6)
	var length: int = c.table.hits[0].length()
	for tick: int in length:  # the first swing's whole life, a press every tick
		c.press()
		c.step()
	assert_eq(c.starts, 1 + 0, "still the first swing, then free")
	assert_eq(c.hit_index, 0)
	c.step()
	assert_eq(c.starts, 2, "one queued press, one swing")
	for tick: int in length - 3:  # mash again: only the buffer window counts
		c.press()
		c.step()
	assert_eq(c.starts, 2)


func test_zero_buffer_drops_every_press_in_recovery() -> void:
	var c: MeleeCombo = _combo(0)
	c.press()
	c.step()
	var length: int = c.current().length()
	for tick: int in length - 1:
		c.press()
		c.step()
		assert_false(c.queued)
	assert_eq(c.starts, 1)
	assert_eq(c.hit_index, 0)


func test_cancel_and_cut_clear_a_queued_press() -> void:
	var c: MeleeCombo = _combo(6)
	c.press()
	c.step()
	_advance_to(c, c.current().length() - 2)
	c.press()
	assert_true(c.queued)
	c.cancel()
	assert_false(c.queued)
	c.step()
	assert_eq(c.starts, 1)


func test_a_held_level_is_not_a_fresh_press() -> void:
	var c: MeleeCombo = _combo(6)
	c.press()
	c.step()
	_advance_to(c, c.current().length() - 3)
	c.holding = true  # held since before: the host's repeat handles it
	c.press()
	assert_false(c.queued)
