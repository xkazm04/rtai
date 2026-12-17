extends RefCounted
## Two station clocks on each approach. The outer hand turns once a minute
## in simulation time, with the same phase on both banks of the channel.
const Galleria := preload("galleria.gd")
const SITES := [736., 1498., 6876., 7638.]
const OFFSET := 62.4
const YAW := .496
const DIAL := Vector3(0., 8.88, 8.6)
const WALL := Color("754444")
const COAL := Color("292035")
const COPPER := Color("b26e50")
const STONE := Color("91818a")
const PAPER := Color("ffdea3")
const WARM := Color("ffa252")
const MINT := Color("56ffdd")
const RED := Color("ff3631")
var _steel := MailMetal.new()
var _halls := Galleria.new()
var _hands: Array[Node3D] = []


func build(host: Node3D, block: MailBlock, steel: ShaderMaterial, glass: ShaderMaterial) -> void:
	var shape := station(steel, glass)
	var needle := _sweep()
	for site: float in SITES:
		for side: int in [-1, 1]:
			var at := Vector3(OFFSET * side, 0., -site)
			block.add(shape, at, Vector3.ONE, -side * YAW)
			var needle_at := at + DIAL.rotated(Vector3.UP, -side * YAW)
			_hands.append(MailMetal.mount(host, needle, steel, needle_at))


func update(t: float, z: float) -> void:
	for i: int in _hands.size():
		var hand := _hands[i]
		hand.visible = absf(z - hand.position.z) < 585.
		if hand.visible:
			var dir := 1. if i % 2 == 0 else -1.
			hand.basis = Basis(Vector3.UP, dir * YAW) * Basis(Vector3.BACK, -t * TAU / 60.)


func station(steel: ShaderMaterial, glass: ShaderMaterial) -> ArrayMesh:
	_base()
	_crown()
	_clock()
	for i: int in 4:
		_arcade(i)
	return MailBlock.layer(_steel, steel, MailBlock.layer(_halls, glass))


static func shelter(m: MailMetal, at: Vector3) -> void:
	var top := at + Vector3.UP * .862
	for side: int in [-1, 1]:
		var sill := top + Vector3.RIGHT * side * 2.34
		m.cuboid(sill, Vector3(3.66, .167, 63.18), m.TIRES)
		for j: int in 18:
			var pane := sill + Vector3(.0, .132, (j - 8.5) * 3.447)
			var glow := Color("58f8ef") if j % 3 == 0 else Color("467378")
			m.cuboid(pane, Vector3(3.19, .145, 3.08), glow)
		m.cuboid(sill + Vector3.RIGHT * side * 2.67, Vector3(.167, .41, 63.81), PAPER)
	for j: int in 9:
		var rib := top + Vector3(.0, .182, (j - 4.) * 6.894)
		m.cuboid(rib, Vector3(11.04, .29, .21), WALL)
	for end: int in [-1, 1]:
		var bar := at + Vector3.BACK * end * 32.63
		m.cuboid(bar, Vector3(11.52, 1.99, .391), m.TIRES)
		for i: int in 7:
			var light := bar + Vector3((i - 3.) * 1.491, .0, .226 * end)
			m.cuboid(light, Vector3(1.184, .583, .161), Color("ffac51"))


func _base() -> void:
	var m := _steel
	m.box(Vector3.DOWN * 43.1, Vector3(24., 53., 22.), COAL, 1.31)
	m.box(Vector3.DOWN * 51.3, Vector3(24.6, 3.04, 22.8), STONE, 1.28)
	m.box(Vector3.DOWN * 31., Vector3(24.6, 1.24, 22.8), COPPER, 1.28)
	m.box(Vector3.DOWN * 20., Vector3(25.7, 3.73, 23.8), STONE, 1.24)
	m.box(Vector3.DOWN * 17.9, Vector3(25.9, .381, 24.), WARM, 1.24)
	m.cuboid(Vector3.UP * 1.4, Vector3(16., 40., 16.), WALL)
	m.box(Vector3(.0, 9.6, .0), Vector3(19.2, 20.6, 16.8), COAL, .433)
	for i: int in [-1, 1]:
		var sill := Vector3(i * 9.44, 1., 8.58)
		m.cuboid(sill, Vector3(2.06, 39., 1.94), WALL)
		m.cuboid(sill + Vector3.BACK * .978, Vector3(.318, 38., .414), WARM)
		m.cuboid(sill + Vector3.UP * 20., Vector3(2.55, .773, 2.71), COPPER)


func _arcade(i: int) -> void:
	var normal := Vector3.BACK.rotated(Vector3.UP, i * PI * .5)
	var along := Vector3.UP.cross(normal)
	var p := normal * 8.213 - Vector3.UP * 9.16
	var steps := Rect2(float(i % 2), 1., 4., 2.)
	_halls.glazing(p, along * 16., 14.43, steps, Color.WHITE)
	for j: int in 5:
		var col := p + along * (j * 4. - 8.) + normal * .16
		_steel.cuboid(col, Vector3(.884, 16., .886), COPPER)
		_steel.cuboid(col + normal * .49, Vector3(.221, 12.22, .221), WARM)
	for j: int in [-1, 0, 1]:
		var line := p + normal * .39 + Vector3.UP * 7.169 * j
		_steel.cuboid(line, along.abs() * 16. + normal.abs() * .712 + Vector3.UP * .473, COAL)
		_steel.girder(line - along * 8. + normal * .4, line + along * 8. + normal * .4, .18, PAPER)
	if i == 0:
		return
	var light := normal * 8.462 + Vector3.UP * 9.7
	_halls.glazing(light, along * 14., 16., Rect2(1., 0., 3., 3.), Color.WHITE)
	for side: int in [-1, 1]:
		_steel.girder(
			light - along * 7. + Vector3.UP * side * 8.,
			light + along * 7. + Vector3.UP * side * 8.,
			.42,
			MINT
		)


func _crown() -> void:
	var m := _steel
	var p := Vector3.UP * 20.04
	m.box(p, Vector3(21.3, 1.161, 19.3), COPPER, .667)
	m.box(p + Vector3.UP * .716, Vector3(21.39, .313, 19.37), PAPER, .664)
	for i: int in 4:
		var size := Vector3(16. - i * 2.62, 1.84, 15. - i * 2.43)
		var core := p + Vector3.UP * (1.67 + i * 1.94)
		m.box(core, size, COAL, .78)
		size.y = .284
		m.box(core + Vector3.UP, size * 1.018, WARM if i % 2 else COPPER, .788)
	var tip := p + Vector3.UP * 12.2
	m.drum(tip, 2.78, 7.1, COPPER)
	m.drum(tip + Vector3.UP * 1.41, 2.94, 3.91, MINT)
	m.drum(tip + Vector3.UP * 3.7, 3.21, 1.12, COAL)
	m.drum(tip + Vector3.UP * 8.3, .286, 8.11, STONE)
	m.drum(tip + Vector3.UP * 12.55, .619, 1.42, RED)
	var crown := tip + Vector3.UP * 1.48
	for i: int in 10:
		var angle := i * TAU / 10.
		var rib := Vector3(3.017 * sin(angle), .0, 3.017 * cos(angle))
		m.cuboid(crown + rib, Vector3(.361, 4.26, .371), COAL)
		m.girder(crown + rib + Vector3.UP * 2.618, crown + Vector3.UP * 4.48, .216, COPPER)
		if i % 2:
			continue
		var fin := crown + rib * 1.66
		m.girder(fin - Vector3.UP * 6.871, fin - Vector3.UP * 2.77, .401, STONE)
		m.girder(fin - Vector3.UP * 2.77, crown + rib - Vector3.UP * .931, .241, COPPER)
	m.drum(crown + Vector3.UP * .07, 3.16, .237, COPPER)
	m.drum(crown - Vector3.UP * 2.09, 3.31, .413, COPPER)


func _clock() -> void:
	var m := _steel
	m.drum(DIAL, 8.922, .97, COPPER, m.FACE)
	m.drum(DIAL + Vector3.BACK * .492, 8.575, .367, WARM, m.FACE)
	m.drum(DIAL + Vector3.BACK * .723, 8.313, .287, COAL, m.FACE)
	m.drum(DIAL + Vector3.BACK * .90, 6.156, .17, COPPER, m.FACE)
	m.drum(DIAL + Vector3.BACK * 1.02, 5.94, .232, _steel.TIRES, m.FACE)
	for i: int in 60:
		var dir := Vector3.UP.rotated(Vector3.BACK, i * TAU / 60.)
		var mark := DIAL + Vector3.BACK * 1.04 + dir * 7.41
		var thick: bool = i % 5 == 0
		var bar := dir * (.87 if thick else .264)
		m.stripe(mark - bar, mark + bar, Vector3.BACK, .49 if thick else .224, PAPER)
		if i % 15 == 0:
			m.drum(mark - dir * 1.84, .348, .291, MINT, m.FACE)
	var mid := DIAL + Vector3.BACK * 1.25
	m.girder(mid, mid + Vector3(4.44, 3.62, .0), .523, PAPER)
	m.girder(mid, mid + Vector3(-3.41, 2.36, .0), .684, PAPER)
	m.drum(mid + Vector3.BACK * .44, .734, .837, MINT, m.FACE)


func _sweep() -> ArrayMesh:
	var hand := MailMetal.new()
	hand.cuboid(Vector3(.0, 2.69, 1.92), Vector3(.249, 8.31, .213), RED)
	hand.drum(Vector3(.0, -1.61, 1.94), .479, .313, WARM, hand.FACE)
	return hand.finish()
