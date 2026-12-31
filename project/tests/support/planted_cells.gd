class_name PlantedCells
extends StageCells
## City cells a test plants by overriding solid(): a route map's rows are then read from it too.


func solid_row(cy: int, from: int, to: int) -> PackedByteArray:
	var out: PackedByteArray = PackedByteArray()
	@warning_ignore("return_value_discarded")
	out.resize(to - from)
	for x: int in range(from, to):
		out[x - from] = 1 if solid(x, cy) else 0
	return out
