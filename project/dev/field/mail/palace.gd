extends RefCounted
## The promenade's rounded hotel. Windows sit behind a double brass handrail,
## deep cantilevered landings and the tapered mullions of the guest galleries.

const Galleria := preload("galleria.gd")
const COUNT := 20
const OFFSET := 70.7
const BRONZE := Color("a58168")
const LAMP := Color("ffc081")
const INLAY := Color("ecc682")
const FUCHSIA := Color("da50fa")
var lobby := Galleria.new()
var glass := MailMetal.new()
var trim := MailMetal.new()


static func reserved(i: int, side: int) -> bool:
	if side > 0:
		return i in [6, 46, 88, 106, 139, 173]
	return i in [1, 41, 98, 102, 144]


func build(windows: ShaderMaterial, steel: ShaderMaterial, lights: ShaderMaterial) -> ArrayMesh:
	# Two occupied bands of double-height archways at flight level.
	glass.drum(Vector3.UP * 5., 22.05, 145., MailTower.CORNER)
	glass.drum(Vector3.UP * 81., 17.6, 32., MailTower.CORNER)
	for i: int in COUNT:
		var frame := Basis(Vector3.UP, TAU * (float(i) + .5) / COUNT)
		var post := Basis(Vector3.UP, TAU * i / COUNT)
		_porch(frame, i, 23.8, -33., 2)
		_porch(frame, i, 23.35, -4., 1)
		_porch(frame, i, 23.62, 18., 2)
		_porch(frame, i, 22.94, 58., 1)
		_ribs(post, i)
		for height: float in [-56., -44., -21., -10., 4., 28., 39., 48., 68.]:
			_landing(frame, height)
		_spire(post, i)
	trim.drum(Vector3.UP * 96., 18.26, 2.71, trim.CARBON)
	trim.drum(Vector3.UP * 97., 18.41, .47, INLAY)
	trim.drum(Vector3.UP * 104., 8.67, 14., BRONZE)
	trim.drum(Vector3.UP * 122., 1.382, 23., trim.STEEL)
	trim.drum(Vector3.UP * 133.6, 1.395, 1.34, MailTower.DIODE)
	var facade := MailBlock.layer(glass, windows)
	var hotel := MailBlock.layer(lobby, lights, facade)
	return MailBlock.layer(trim, steel, hotel)


func _porch(frame: Basis, i: int, r: float, y: float, floors: int) -> void:
	var p := frame.z * (r * cos(PI / COUNT)) + Vector3.UP * y
	var span := 2. * r * sin(PI / COUNT)
	var uv := Rect2(float(i % 4), fposmod(floorf(y), 4.), 1., float(floors))
	var variation := MailDistrict.variation(i, int(y))
	var warmth := Color("ffd8a9").lerp(Color("f9fcff"), variation)
	if variation < .224:
		warmth = Color("7a7789")
	lobby.glazing(p, frame.x * span, 8.6 * floors, uv, warmth)
	for k: int in floors + 1:
		var edge := p + Vector3.UP * (float(k) * 8.6 - 4.3 * floors)
		trim.cuboid(edge - frame.z, Vector3(span + .18, .64, 3.36), trim.TIRES, frame)
		trim.cuboid(edge + frame.z * .783, Vector3(span + .39, .16, .263), BRONZE, frame)
		if k != floors:
			trim.cuboid(
				edge + frame.z * .628 + Vector3.UP * 1.17,
				Vector3(span + .361, .114, .119),
				trim.STEEL,
				frame
			)


func _ribs(post: Basis, i: int) -> void:
	var p := post.z * 22.32 + Vector3.UP * 2.
	var major := i % 4 == 0
	var width := .54 if major else .271
	trim.cuboid(p, Vector3(width, 130., 1.31), trim.TIRES, post)
	trim.cuboid(p + post.z * .79, Vector3(width * .53, 121., .34), BRONZE, post)
	for y: float in [-33., -4., 18., 58.]:
		var sill := post.z * 23.21 + Vector3.UP * y
		var h := 18.5 if y in [-33., 18.] else 9.91
		trim.cuboid(sill, Vector3(.73, h, 2.1), trim.CARBON, post)
		trim.cuboid(sill + post.z * 1.141, Vector3(.312, h - .6, .22), BRONZE, post)
		trim.cuboid(sill + post.z * 1.312, Vector3(.327, 1.19, .37), LAMP, post)
	if major:
		var stem := p + post.z * 1.589
		trim.cuboid(stem, Vector3(1., 80., 1.37), trim.TIRES, post)
		trim.cuboid(stem + post.z * .766, Vector3(.175, 70., .146), INLAY, post)


func _landing(frame: Basis, height: float) -> void:
	var main := height in [-44., -10., 28., 68.]
	var radius := 25.3 if main else 23.1
	var span := 2. * radius * sin(PI / COUNT)
	var edge := frame.z * (radius * cos(PI / COUNT)) + Vector3.UP * height
	trim.cuboid(edge - frame.z * 2., Vector3(span, 1.962, 4.), trim.TIRES, frame)
	trim.cuboid(edge + Vector3.UP * .792, Vector3(span + .05, .26, .197), BRONZE, frame)
	if main:
		var lamp := LAMP if height > .0 else FUCHSIA
		trim.cuboid(edge - Vector3.UP * .52, Vector3(span + .036, .153, .119), lamp, frame)
		trim.cuboid(edge - Vector3.UP * .31, Vector3(span + .056, .078, .143), lamp, frame)
		trim.girder(edge, edge - frame.z * 4. - Vector3.UP * 3.21, .321, trim.STEEL)


func _spire(post: Basis, i: int) -> void:
	var h := 26. if i % 2 == 0 else 21.
	var p := post.z * 18.1 + Vector3.UP * 88.
	trim.cuboid(p, Vector3(.941, h, 2.16), BRONZE, post)
	trim.cuboid(p + post.z * 1.19, Vector3(.341, h - 1., .349), LAMP, post)
	trim.cuboid(p + Vector3.UP * (h * .5), Vector3(1.37, .82, 2.3), MailTower.PEARL, post)
