extends "paint.gd"
## Smooth shoulders between the faces of a turned part. The radial path runs
## from the near axle, along the profile, then back to the axle on the far cap.

const SECTORS := 56
const GLARE := Color("fbf6da")
const CHARCOAL := Color("202438")
const PEWTER := Color("535974")
const SILVER := Color("a6b0c1")
const SAFFRON := Color("ffc233")
const HONEY := Color("d98c21")


func spindle(p: Vector3, r: float, h: float, tone: Color, axes: Basis = Basis.IDENTITY) -> void:
	var bevel := minf(h * .22, r * .093)
	var throat := r - bevel
	var y := h * .5
	var steps := PackedVector2Array(
		[
			Vector2(.0, -y),
			Vector2(throat, -y),
			Vector2(r, -y + bevel),
			Vector2(r, y - bevel),
			Vector2(throat, y),
			Vector2(.0, y)
		]
	)
	lathe(Transform3D(axes, p), steps, tone)


func lathe(pose: Transform3D, profile: PackedVector2Array, tone: Color) -> void:
	_surface.set_color(tone.srgb_to_linear())
	var rays: Array[Vector3] = []
	for i: int in SECTORS:
		var theta := TAU * i / SECTORS
		rays.append(pose.basis.x * sin(theta) + pose.basis.z * cos(theta))
	var axis := pose.basis.y
	for row: int in range(1, profile.size()):
		var a := profile[row - 1]
		var b := profile[row]
		var slope := (b - a).normalized()
		var base := pose.origin + axis * a.y
		var top := pose.origin + axis * b.y
		for i: int in SECTORS:
			var u := rays[i - 1]
			var v := rays[i]
			var na := u * slope.y - axis * slope.x
			var nb := v * slope.y - axis * slope.x
			if a.x > .0:
				_surface.set_normal(na)
				_surface.add_vertex(base + u * a.x)
				_surface.set_normal(nb)
				_surface.add_vertex(top + v * b.x)
				_surface.add_vertex(base + v * a.x)
			if b.x > .0:
				_surface.set_normal(na)
				_surface.add_vertex(base + u * a.x)
				_surface.add_vertex(top + u * b.x)
				_surface.set_normal(nb)
				_surface.add_vertex(top + v * b.x)


func bend(path: PackedVector3Array, radius: float, flat: float, tone: Color) -> void:
	# Round corners on a square-section casting. Make the same four faces
	# follow every turn so there is no seam where a hand crosses the curve.
	_surface.set_color(tone.srgb_to_linear())
	var spine := (path[1] - path[0]).normalized()
	var ortho := spine.cross(path[-1] - path[0]).normalized()
	var before := PackedVector3Array()
	for i: int in path.size():
		var rising := path[mini(i + 1, path.size() - 1)] - path[maxi(0, i - 1)]
		var tangent := rising.normalized()
		var across := tangent.cross(ortho)
		var ring := PackedVector3Array()
		for j: int in 8:
			var angle := (j + .5) * TAU / 8.
			var pair := Vector2(sin(angle), cos(angle))
			var offset := pair.sign() * flat + pair * (1. - flat)
			@warning_ignore("return_value_discarded")
			ring.append(path[i] + (across * offset.x + ortho * offset.y) * radius)
		if i > 0:
			for j: int in 8:
				_triangle(before[j - 1], before[j], ring[j])
				_triangle(before[j - 1], ring[j], ring[j - 1])
		before = ring


func stud(p: Vector3, r: float, axes: Basis) -> void:
	drum(p, r, .52 * r, CHARCOAL, axes)
	drum(p + axes.y * r * .19, r * .74, .56 * r, PEWTER, axes)
	box(p + axes.y * r * .49, Vector3(r, r * .09, r * .25), NAVY, .0003, axes)
