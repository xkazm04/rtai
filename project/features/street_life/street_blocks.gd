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
		if RouteTail.is_rest(block) and _by_block.has(block):
			_cut(block)
		if not _by_block.has(block):
			var made: Array[StreetPlace] = StreetGauntletPlan.places(
				StreetLifeTable.shared(), block
			)
			_by_block[block] = made
			_life.add_places(made)


## n45 road-ahead: of `block` only the part west of its cut is left; so of the life before it.
func _cut(block: GauntletSegment) -> void:
	var x: float = block.cut_x * StreetPlace.PX
	var kept: Array = []
	var gone: Array[StreetPlace] = []
	for place: StreetPlace in _by_block[block]:
		if place.strip.position.x >= x:
			gone.append(place)
			continue
		kept.append(place)
		if place.strip.end.x > x:
			StreetCut.trim(place, x)
	_by_block[block] = kept
	_life.drop_places(gone)
