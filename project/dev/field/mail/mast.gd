class_name MailMast
extends RefCounted
## Harbor control towers. The bridge anchor and roof bands stay in proportion
## at different tower heights. Service shafts occupy the shadow side.

var m := MailMetal.new()


func tower() -> ArrayMesh:
	m.box(Vector3(0, 47, 0), Vector3(23, 94, 22), m.TIN, 2.1)
	m.box(Vector3(0, 52, -2), Vector3(19, 100, 22), m.SLATE, 1.8)
	m.box(Vector3(0, 38, 5), Vector3(18, 76, 15), m.ICE, 1.7)
	m.box(Vector3(0, 16, 5.5), Vector3(17, 31, 15), m.BLUE, 1.53)
	m.box(Vector3(0, 7, 0), Vector3(29, 14, 30), m.SLATE, 2.8)
	m.box(Vector3(0, 1.36, 0), Vector3(32, 3.8, 33), m.HONEY, 3.)
	for s: float in [-1., 1.]:
		_service(s)
		_panels(s)
	for y: float in [27., 92.]:
		m.box(Vector3(0, y, -.4), Vector3(26.4, 2.6, 28), m.HONEY, .89)
		m.box(Vector3(0, y - 1.6, -.4), Vector3(26.8, 1., 27.), m.TIRES, 1.4)
		_landing(y)
	m.box(Vector3(0, 98, 1.), Vector3(21, 8.5, 20), m.ICE, 1.3)
	m.cuboid(Vector3(0, 99.8, 11.), Vector3(15, 1.84, .5), m.TIRES)
	for i: int in 8:
		m.cuboid(Vector3(-7. + i * 2., 99.8, 11.31), Vector3(1.43, 1.25, .25), m.AZURE)
	_roof()
	return m.finish()


func _service(s: float) -> void:
	m.box(Vector3(s * 9.55, 57., 9.67), Vector3(3.13, 71., 6.5), m.TIRES, .57)
	m.box(Vector3(s * 11.3, 47, -2), Vector3(1.63, 84, 5.5), m.BLUE, .37)
	m.tube(Vector3(s * 9.42, 16, 12.), Vector3(s * 9.42, 92., 12.), .59, m.TIN)
	m.tube(Vector3(s * 11.875, 11., 1.), Vector3(s * 11.875, 94., 1.), .43, m.TIRES)
	for y: float in [17., 34., 64., 79., 88.]:
		m.cuboid(Vector3(s * 9.47, y, 12.25), Vector3(3., 1., 1.), m.SLATE)
		m.cuboid(Vector3(s * 11.68, y, 1.), Vector3(1.4, 1., 6.8), m.HONEY)
		m.cuboid(Vector3(s * 11.68, y - 2., 1.), Vector3(1.4, .51, 6.8), m.IVORY)
	for i: int in 10:
		var y := 29. + i * 6.
		m.cuboid(Vector3(s * 10.83, y, 12.945), Vector3(.32, 4.78, .11), m.TIN)


func _panels(s: float) -> void:
	for i: int in 5:
		for j: int in 2:
			var p := Vector3(s * (1.9 + j * 3.789), 32.2 + i * 6.86, 12.526)
			m.cuboid(p, Vector3(3.744, 6.79, .16), m.IVORY if i == 3 else m.ICE)
			m.cuboid(p + Vector3(s * 1.611, 3.13, .088), Vector3(.344, .326, .038), m.SLATE)
	m.cuboid(Vector3(s * 6., 79., 10.96), Vector3(3.3, 23., 1.), m.BLUE)
	m.cuboid(Vector3(s * 6., 79., 11.48), Vector3(1.5, 22., .21), m.AZURE)
	if s > 0.:
		m.cuboid(Vector3(0., 75., 12.61), Vector3(16., 12.75, .41), m.HONEY)
		m.letter(Vector3(0., 75., 12.867), Vector3.RIGHT * 10., Vector3.UP * 6.9)
	var side := Vector3(s * 11.65, 46., 5.46)
	m.cuboid(side, Vector3(.16, 9., 8.), m.HONEY)
	m.letter(side + Vector3.RIGHT * s * .112, Vector3.FORWARD * s * 6., Vector3.UP * 4.6)


func _landing(y: float) -> void:
	for i: int in 8:
		var x := -11.9 + 3.4 * i
		m.cuboid(Vector3(x, y - .15, 13.631), Vector3(2.83, 1.56, 1.), m.SLATE)
		m.cuboid(Vector3(x, y - .19, 14.18), Vector3(1.85, .56, .27), m.LEMON)
		m.cuboid(Vector3(x, y + 2., 13.32), Vector3(.186, 1.91, .198), m.TIRES)
	m.cuboid(Vector3(0, y + 2.72, 13.32), Vector3(25.44, .151, .22), m.HONEY)


func _roof() -> void:
	m.box(Vector3(-4., 105., -2.), Vector3(6., 7., 6.), m.SLATE, .6)
	m.box(Vector3(3., 104., 1.), Vector3(9., 6., 6.), m.TIN, .8)
	for i: int in 5:
		var x := -6.4 + i * 3.12
		var h := 12. + cos(i * 9.41) * 5.
		var p := Vector3(x, 103., -3.)
		m.cuboid(p + Vector3.UP * 3., Vector3(.63, 7.88, .8), m.TIRES)
		m.tube(p, p + Vector3.UP * h, .153, m.SLATE)
		m.drum(p + Vector3.UP * h, .29, .45, m.LEMON)


func traffic_control() -> ArrayMesh:
	m.drum(Vector3.UP * 44., 7., 88., m.ICE)
	m.drum(Vector3.UP * 4., 11.2, 12., m.BLUE)
	for y: float in [14., 48., 82.]:
		m.drum(Vector3.UP * y, 7.5, 1.4, m.HONEY)
		m.drum(Vector3.UP * (y - 1.), 7.44, .67, m.TIRES)
	for i: int in 8:
		var rot := Basis(Vector3.UP, i * TAU / 8.)
		m.cuboid(rot * Vector3(0, 47, 7.), Vector3(.86, 73., .53), m.TIN, rot)
	m.drum(Vector3.UP * 89., 10., 5., m.SLATE)
	m.drum(Vector3.UP * 92., 13., 2., m.ICE)
	m.drum(Vector3.UP * 95., 12.4, 5., m.AZURE)
	m.drum(Vector3.UP * 97.48, 14.3, 1.73, m.HONEY)
	m.drum(Vector3.UP * 98.23, 11., 3., m.SLATE)
	for i: int in 24:
		var rot := Basis(Vector3.UP, i * TAU / 24.)
		m.cuboid(rot * Vector3(0, 95., 12.566), Vector3(.45, 4., .78), m.TIRES, rot)
		m.cuboid(rot * Vector3(1.58, 94.1, 12.5), Vector3(2.12, .52, .71), m.JADE, rot)
	_roof()
	return m.finish()
