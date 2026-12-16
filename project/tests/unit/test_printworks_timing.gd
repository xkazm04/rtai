extends GutTest
## At wave eight the two sides of the loading bay used to spit out their
## pages together. Check the full pattern, including the wrap at bay six.

const LOOP: int = GauntletPrintworks.CYCLE * 3


func test_no_neighbouring_rollers_ever_drop_two_live_pages_together() -> void:
	for bay: int in 6:
		var drops: int = 0
		var shared: int = 0
		for tick: int in LOOP:
			var first: float = GauntletPrintworks.sheet_age(tick, bay)
			var other: float = GauntletPrintworks.sheet_age(tick, bay + 1)
			if first == 0.0:
				drops += 1
				var angle: float = GauntletPrintworks.phase(tick, false, bay)
				assert_almost_eq(angle, 0.53, 0.005, "the page leaves on the downstroke")
			if first <= 1.38 and other <= 1.38:
				shared += 1
		assert_eq(drops, 1)
		assert_eq(shared, 0)


func test_the_weighted_drive_keeps_turning_at_the_loop_and_after_a_skipped_frame() -> void:
	for bay: int in 6:
		var earlier: float = GauntletPrintworks.phase(-1, false, bay)
		var total: float = 0.0
		var backwards: int = 0
		for tick: int in LOOP:
			var now: float = GauntletPrintworks.phase(tick, false, bay)
			var step: float = fposmod(now - earlier, 1.0)
			if step > 0.011 or step <= 0.0:
				backwards += 1
			total += step
			earlier = now
		assert_eq(backwards, 0)
		assert_almost_eq(total, 3.0, 0.0001)
		assert_eq(GauntletPrintworks.phase(15675, true, bay), 0.0)
		assert_eq(
			GauntletPrintworks.phase(15675, false, bay),
			GauntletPrintworks.phase(15675 - LOOP, false, bay)
		)
