class_name CloudCanopy03
extends CloudMetal03
## Twelve alternating envelope-colored sail panels spring open on Halo's
## existing umbrella shaft. The outer ribs finish in teal signal lamps.


func open_sail() -> ArrayMesh:
	var pole := Vector3.DOWN * .069
	for i: int in 12:
		var theta: float = i * TAU / 12.
		var a := Vector3(cos(theta), 0, sin(theta))
		var b := Vector3(cos(theta + PI / 6.), 0, sin(theta + PI / 6.))
		var u: Vector3 = a * .397 + Vector3.UP * .026
		var v: Vector3 = b * .397 + Vector3.UP * .026
		var edge: Vector3 = Vector3.UP * .346
		var w: Vector3 = a * .785 + edge
		var x: Vector3 = b * .785 + edge
		_surface.set_color((MILK if i % 2 == 0 else PUMPKIN).srgb_to_linear())
		_triangle(pole, u, v)
		_triangle(pole, v, u)
		_triangle(u, w, x)
		_triangle(u, x, v)
		_triangle(u, x, w)
		_triangle(v, x, u)
		tube(pole, u, .016, GOLD)
		tube(u, w, .017, LEMON)
		tube(w, x, .023, NIGHT)
		drum(w, .038, .051, CYAN)
	drum(pole, .113, .123, GOLD)
	return finish()
