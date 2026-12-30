class_name DoctorProps
extends RefCounted
## The solid props of the city's chunks as footprints on the ground, read once a chunk.

var _tex: CityTextures
var _chunks: Dictionary[Vector2i, Array] = {}


func _init(view: CityView) -> void:
	_tex = view.textures


func read(s: DoctorSample, city: CitySystem, at: Vector2, near_m: float) -> void:
	var lo: Vector2i = Vector2i(((at - Vector2.ONE * near_m) / SimConst.CHUNK_M).floor())
	var hi: Vector2i = Vector2i(((at + Vector2.ONE * near_m) / SimConst.CHUNK_M).floor())
	for y: int in range(lo.y, hi.y + 1):
		for x: int in range(lo.x, hi.x + 1):
			var chunk: CityChunk = city.residency.chunk_at(Vector2i(x, y))
			if chunk == null:
				continue
			if not _chunks.has(chunk.key()):
				_chunks[chunk.key()] = _read(chunk)
			for row: Array in _chunks[chunk.key()]:
				var box: Rect2 = row[0]
				if box.get_center().distance_to(at) < near_m:
					s.props.append(box)
					@warning_ignore("return_value_discarded")
					s.prop_names.append(str(row[1]))


func _read(chunk: CityChunk) -> Array:
	var out: Array = []
	for c: int in chunk.command_count():
		var t: int = chunk.tex[c]
		var o: int = c * CityChunk.XF_STRIDE
		var shadow: bool = chunk.xf[o + 3] > 0.5
		if shadow or _tex.classes[t] != "prop" or not CityPropBases.solid(_tex.names[t]):
			continue
		var size: Vector2 = _tex.size_px[t] / SimConst.PX_PER_M
		if absf(sin(chunk.xf[o + 2])) > 0.7:
			size = Vector2(size.y, size.x)
		var at: Vector2 = Vector2(chunk.xf[o], chunk.xf[o + 1])
		out.append([Rect2(at - size * 0.5, size), _tex.names[t].replace("_", " ")])
	return out
