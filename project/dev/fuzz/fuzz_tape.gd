class_name FuzzTape
extends GauntletPilot
## Input words by tick, played back; idle once they run out.

var words: PackedInt64Array


func _init(p_words: PackedInt64Array) -> void:
	words = p_words


func sample(tick: int) -> TickInput:
	return TickInput.unpack(words[tick]) if tick < words.size() else TickInput.new()


## The words of a saved log, one per tick.
static func of_log(log: ReplayLog) -> PackedInt64Array:
	var out: PackedInt64Array = PackedInt64Array()
	for tick: int in log.ticks:
		@warning_ignore("return_value_discarded")
		out.append(log.input_at(tick).pack())
	return out
