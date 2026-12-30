class_name StreetCityDraft
extends RefCounted
## One chunk's fronts on the way to being planned (n45 city-cost): StreetChunks works a block out a
## building a frame while it is still far off, so that it lands on the frame it is wanted without
## holding that frame up. StreetCityPlan.places() is a draft worked to its end in one go, and the
## fronts are the same either way: they depend on the chunk's baked commands and cells only.

## Fronts whose people are placed in one piece of work (about as long as one building).
const FILL: int = 6

var chunk: CityChunk
var out: Array[StreetPlace] = []
## The next draw command to read, then the next front to fill.
var command: int = 0
var filled: int = 0


func _init(of: CityChunk) -> void:
	chunk = of


func done() -> bool:
	return command >= chunk.command_count() and filled >= out.size()


## The next draw command that stands a building up (not its shadow); -1 when there is none left.
func next_building(lift: ChunkLift) -> int:
	while command < chunk.command_count():
		var k: int = command
		command += 1
		if lift.is_building_tex(chunk.tex[k]) and chunk.xf[k * CityChunk.XF_STRIDE + 3] <= 0.5:
			return k
	return -1
