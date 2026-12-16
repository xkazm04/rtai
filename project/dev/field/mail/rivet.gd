class_name MailRivet
extends RefCounted
## Pilot silhouette. The handle is part of the head. Gloves and sleeves follow the yoke.

var m := MailMetal.new()


func shoulders() -> ArrayMesh:
	m.box(Vector3(0, .656, -.138), Vector3(.656, .561, .405), m.CARBON, .103)
	m.box(Vector3(0, .662, .069), Vector3(.484, .434, .183), m.TIN, .067)
	m.box(Vector3(0, .655, .15), Vector3(.353, .31, .033), m.SLATE, .012)
	for i: int in 3:
		m.box(Vector3(0, .573 + i * .085, .172), Vector3(.267, .043, .015), m.CARBON, .008)
	for s: float in [-1., 1.]:
		var shoulder := Vector3(s * .395, .823, -.18)
		var elbow := Vector3(s * .482, .703, -.163)
		var glove := Vector3(s * .335, .714, -.532)
		m.drum(shoulder, .14, .212, m.TIRES, m.AXLE)
		m.tube(shoulder, elbow, .139, m.IVORY)
		m.tube(elbow, glove, .091, m.TIRES)
		m.tube(glove, glove.lerp(elbow, .64), .106, m.HONEY)
		m.drum(glove, .111, .193, m.TIRES, m.FACE)
		m.bolt(elbow + Vector3(0, .082, .113), .031)
	_scarf()
	return m.finish()


func _scarf() -> void:
	m.box(Vector3(0, .953, -.16), Vector3(.811, .231, .549), m.TIRES, .094)
	m.box(Vector3(0, .967, -.149), Vector3(.785, .193, .541), m.CITRUS, .087)
	for i: int in range(-1, 2):
		var p := Vector3(i * .227, .96, .125)
		m.box(p, Vector3(.106, .216, .017), m.CARBON, .014, Basis(Vector3.BACK, -.433))
	m.drum(Vector3(0, 1.069, -.143), .203, .107, m.TIRES)


func head() -> ArrayMesh:
	m.box(Vector3.ZERO, Vector3(.619, .413, .492), m.IVORY, .072)
	m.box(Vector3(0, -.016, -.181), Vector3(.648, .217, .177), m.CARBON, .036)
	m.box(Vector3(0, .076, .241), Vector3(.526, .145, .036), m.IVORY, .02)
	m.box(Vector3(0, -.055, .248), Vector3(.272, .119, .033), m.TIRES, .016)
	m.box(Vector3(0, -.061, .274), Vector3(.198, .057, .032), m.JADE, .012)
	for s: float in [-1., 1.]:
		var ear := Vector3(s * .314, -.014, .042)
		m.drum(ear, .168, .111, m.TIRES, m.AXLE)
		m.drum(ear + Vector3.RIGHT * s * .067, .116, .066, m.SLATE, m.AXLE)
		var post := Vector3(s * .179, .3, .004)
		m.box(post, Vector3(.061, .337, .078), m.TIRES, .012)
		m.box(post + Vector3.DOWN * .108, Vector3(.104, .09, .106), m.SLATE, .025)
		m.drum(post + Vector3.UP * .154, .067, .117, m.TIRES, m.FACE)
		m.bolt(post + Vector3(0, .154, .059), .026)
		m.bolt(Vector3(s * .212, .057, .255), .026)
	m.drum(Vector3(0, .454, 0), .044, .355, m.CARBON, m.AXLE)
	m.drum(Vector3(0, .454, 0), .051, .275, m.HONEY, m.AXLE)
	return m.finish()
