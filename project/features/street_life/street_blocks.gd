class_name StreetBlocks
extends RefCounted
## Keeps the gauntlet's life in step with its street (n43 street): places for the blocks the
## street holds, dropped with them.

var _life: StreetLife
var _street: GauntletStreet
var _by_block: Dictionary[GauntletSegment, Array] = {}


func _init(life: StreetLife, street: GauntletStreet) -> void:
	_life = life
	_street = street
	@warning_ignore("return_value_discarded")
	street.window_changed.connect(sync)
	sync()


func sync() -> void:
	for block: GauntletSegment in _by_block.keys():
		if not _street.window.has(block):
			var gone: Array[StreetPlace] = []
			gone.assign(_by_block[block])
			_life.drop_places(gone)
			@warning_ignore("return_value_discarded")
			_by_block.erase(block)
	for block: GauntletSegment in _street.window:
		if not _by_block.has(block):
			var made: Array[StreetPlace] = StreetGauntletPlan.places(
				StreetLifeTable.shared(), block
			)
			_by_block[block] = made
			_life.add_places(made)
