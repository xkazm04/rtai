class_name LastKillTable
extends RefCounted
## n33 fight 01a (dev only): the probe's wave ends as a markdown table.


static func markdown(ends: Array[Dictionary], hold: int) -> String:
	var lines: PackedStringArray = _header(hold)
	var full: int = 0
	var seeds: Dictionary[int, bool] = {}
	var holds: PackedInt32Array = PackedInt32Array()
	for e: Dictionary in ends:
		var seed_id: int = e.seed
		var k: Dictionary = e.kill
		var hold_ticks: int = e.hold
		@warning_ignore("return_value_discarded")
		holds.append(hold_ticks)
		if k.is_empty():
			@warning_ignore("return_value_discarded")
			lines.append("| %d | %d | none | %d | | | | | |" % [seed_id, e.wave, e.cards])
			continue
		var ok: bool = k.full
		full += int(ok)
		@warning_ignore("return_value_discarded")
		lines.append(
			(
				"| %d | %d | %d | %d | %s | %s | %d | %d | %s |"
				% [seed_id, e.wave, k.tick, e.cards, k.row, k.weapon, k.needed, k.visible, ok]
			)
		)
		seeds[seed_id] = seeds.get(seed_id, true) and ok
	@warning_ignore("return_value_discarded")
	lines.append("")
	@warning_ignore("return_value_discarded")
	lines.append(
		(
			"fully visible: %d/%d wave ends; %d/%d seeds with every wave end visible"
			% [full, ends.size(), seeds.values().count(true), seeds.size()]
		)
	)
	@warning_ignore("return_value_discarded")
	lines.append(_hold_line(holds))
	return "\n".join(lines)


static func _hold_line(holds: PackedInt32Array) -> String:
	if holds.is_empty():
		return "hold: none"
	var total: int = 0
	var most: int = 0
	for h: int in holds:
		total += h
		most = maxi(most, h)
	return "hold ticks: mean %.1f, max %d" % [float(total) / holds.size(), most]


static func _header(hold: int) -> PackedStringArray:
	var lines: PackedStringArray = PackedStringArray()
	@warning_ignore("return_value_discarded")
	lines.append(
		(
			"# Last kill of a wave before the pick cards (hold %s)"
			% ("per death length" if hold < 0 else "%d ticks" % hold)
		)
	)
	@warning_ignore("return_value_discarded")
	lines.append("")
	@warning_ignore("return_value_discarded")
	lines.append(
		"| seed | wave | kill tick | cards tick | row | weapon | needed | visible | full |"
	)
	@warning_ignore("return_value_discarded")
	lines.append("|---|---|---|---|---|---|---|---|---|")
	return lines
