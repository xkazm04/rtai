class_name FloorWatch
extends RefCounted
## n45 servo-slam (dev): how near what Servo's blows leave on the floor comes to a spot. The sizes
## are the draw code's own numbers (ServoBreak, ServoFurrow); bolts and loose dust are not counted.


## From `at` to the nearest crack or slab of a slam, or the dust and furrow of a
## spin, that is drawn on `tick` (m; INF: nothing is).
static func floor_gap(slam: ServoSlam, at: Vector2, tick: int) -> float:
	var near: float = INF
	for h: ServoBreak.Hole in slam.broken.holes:
		if tick - h.tick >= ServoBreak.STAY:
			continue
		for line: PackedVector2Array in h.cracks + h.dents:
			for i: int in range(1, line.size()):
				near = minf(near, _to_line(at - h.at, line[i - 1], line[i]))
		for i: int in h.slabs.size():
			near = minf(near, h.spots[i].distance_to(at - h.at) - ServoBreak.SLAB_M.x * 0.7)
	for m: ServoFurrow.Mark in slam.furrows.marks:
		var gone: int = tick - m.tick
		if gone < ServoFurrow.WAKE_TICKS:
			var tip: Vector2 = m.from.direction_to(m.at) * ServoFurrow.wake_m(m, gone)
			near = minf(near, _to_line(at, m.at, m.from + tip) - 0.2)
	return near


static func _to_line(p: Vector2, a: Vector2, b: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)
