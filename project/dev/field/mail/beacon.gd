class_name MailBeacon
extends RefCounted
## Low detail skyline and the raised islands beyond the harbor.

var m := MailMetal.new()


func island() -> ArrayMesh:
	m.ellipse(Vector3.ZERO, Vector3(78., 19., 88.), Color("306d99"), 14)
	for i: int in 5:
		var y := 10. + 22. * absf(cos(i * 7.7))
		var p := Vector3(sin(i) * 27., 4., (i - 2) * 24.)
		m.ellipse(p, Vector3(31., y, 37.), Color("357e98"), 10)
		m.ellipse(p + Vector3.UP * y * .62, Vector3(24., y * .47, 32.), m.MOSS, 10)
	for i: int in 6:
		var p := Vector3(58., 11., (i - 3) * 13.)
		m.cuboid(p, Vector3(8., 7., 6.), m.IVORY)
		m.cuboid(p + Vector3.UP * 3.76, Vector3(8.7, 1., 6.6), m.PEACH)
	return m.finish()


func city() -> ArrayMesh:
	m.cuboid(Vector3.UP * 2., Vector3(98., 7., 166.), m.TIN)
	for i: int in 24:
		var h := 12. + absf(37. * sin(i * 4.12))
		var w := 13. + 4. * cos(i * 9.52)
		var x := fmod(i, 3.) * 25. - 25.
		var z := floorf(i / 3.) * 19. - 70.
		var p := Vector3(x, h * .5 + 4., z)
		m.cuboid(p, Vector3(w, h, w), m.ICE if i % 4 else m.BLUE)
		m.cuboid(p + Vector3.UP * h * .5, Vector3(w + 1., 2., w + 1.), m.IVORY)
		m.cuboid(p + Vector3.UP * h * .4, Vector3(w + 1., h * .05, w + 1.), m.HONEY)
		m.cuboid(p + Vector3.BACK * w * .5, Vector3(w * .42, h * .98, 1.), m.BLUE)
		if i % 2 == 0:
			m.cuboid(p + Vector3.UP * (h * .5 + 3.), Vector3(w * .33, 8., w * .47), m.SLATE)
	return m.finish()
