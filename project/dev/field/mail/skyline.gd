class_name MailSkyline
extends RefCounted
## Gaps in the street wall reveal the opposite shore. A floor of 3-4 m
## keeps the city in scale even where a tower is only a silhouette.

const Palace := preload("palace.gd")
var _styles: Array[ArrayMesh] = []
var _windows: ShaderMaterial
var _iron: ShaderMaterial
var _island := ArrayMesh.new()
var _palace: ArrayMesh
var _shops := ArrayMesh.new()


func build(
	block: MailBlock, windows: ShaderMaterial, steel: ShaderMaterial, galleries: ShaderMaterial
) -> void:
	_windows = windows
	_iron = steel
	_palace = Palace.new().build(windows, steel, galleries)
	for kind: MailTower.Kind in MailTower.Kind.values():
		_styles.append(MailTower.new().build(kind, _windows, _iron))
	_island = _apron()
	_shops = _arcade()
	for side: int in [-1, 1]:
		for i: int in range(-1, 188):
			_street(block, side, i)
		for i: int in 145:
			_shore(block, side, i)


func _street(block: MailBlock, side: int, i: int) -> void:
	var id := i * side + side * 200
	var m := 61. * i + 39.
	var zone := MailDistrict.area(m)
	var v := MailDistrict.variation(id, 1)
	var j := MailDistrict.variation(id, 2)
	if MailDistrict.channel(zone):
		return
	var edge := Vector3(side * 113., MailDistrict.QUAY, -m)
	_frontage(block, edge, zone, v)
	var court := side > 0 and ((m >= 0. and m < 293.) or i == 48)
	if zone == MailDistrict.Area.POWER and MailDistrict.utility_gap(edge):
		return
	if absi(i - MailConcourse.BAY) <= 1 or preload("casting.gd").reserved(i, side):
		court = true
	if Palace.reserved(i, side):
		block.add(_palace, Vector3(side * Palace.OFFSET, .0, -m))
	elif not court and (v > .176 or i in [1, 2, 3]):
		var kind := _style(zone, id, i)
		var r := .894 + .153 * v
		var h := .75 + .391 * j
		var offset := _setback(i, side, zone, j)
		if i == 1 and side < 0:
			kind = MailTower.Kind.CRESCENT
		if i < 7 and side < 0:
			h = maxf(h, .905)
		var p := Vector3(side * offset, MailDistrict.QUAY, -m)
		block.add(_styles[kind], p, Vector3(r, h, r), .052 * sin(id * 1.457))
	if v > .212 and zone != MailDistrict.Area.POWER:
		var tower := MailTower.Kind.MILL if zone == MailDistrict.Area.FOUNDRY else _distant(j)
		var p := edge + Vector3(side * 38., 0., -19.2)
		if court:
			p.x += 45.
		block.add(
			_styles[tower],
			p,
			Vector3(1.07 + .23 * j, .581 + v * .941, .887 + .143 * v),
			-.11 + .241 * j
		)


func _setback(index: int, side: int, zone: MailDistrict.Area, jitter: float) -> float:
	var offset := 66.84 if index == 1 and side < 0 else 72.6 + 14. * jitter
	return offset + 11.4 if zone == MailDistrict.Area.GARDEN else offset


func _shore(block: MailBlock, side: int, i: int) -> void:
	var h := MailDistrict.variation(i, side * 12)
	var k := MailDistrict.variation(i + 32, side * 17)
	var m := float(i) * 79. + side * 22.
	var zone := MailDistrict.area(m)
	if zone == MailDistrict.Area.SOUND:
		_waterfront(block, side, i, m, k)
	var dist := 267. + sin(m * .011) * 41.
	if MailDistrict.channel(zone):
		dist += 137.
	for layer: int in 2:
		var p := Vector3(side * (dist + layer * 138.), -73., -m + layer * 29.)
		var plan := MailDistrict.variation(side * (i + 17), layer + 84)
		var h_scale := .713 + layer * .184 + lerpf(h, plan, layer) * 1.33
		p.z -= 10. * h + 13. * k
		p.x += side * (k - .5) * 52.
		if zone == MailDistrict.Area.FOUNDRY and layer == 0:
			h_scale *= .61
		var size := Vector3(1.214 + k * .677, h_scale, 1.169 + k * .381)
		block.add(_styles[_distant(plan)], p, size, .29 * k - .14)


func _waterfront(block: MailBlock, side: int, step: int, m: float, key: float) -> void:
	# Leave a channel on either side of the main span. The quays step down
	# to the water, with open slips between the flanking hotels.
	var x := 288. * side
	block.add(_island, Vector3(x, MailDistrict.QUAY, -m), Vector3(1.59, 1., 1.3))
	var low := MailDistrict.variation(step, side * 41)
	var kind := _distant(low)
	if step % 5 == 0:
		kind = MailTower.Kind.BEACON
	elif step % 3 == 1:
		kind = MailTower.Kind.TERRACE
	if low > .17:
		var near := Vector3((193. + 36. * key) * side, MailDistrict.QUAY, -m)
		var height := .451 + .641 * low
		var mass := Vector3(1.06, height, 1.24)
		block.add(_styles[kind], near, mass, -.319 * side)
	var far := Vector3((291. + key * 22.) * side, MailDistrict.QUAY, -m + 22.)
	var scale := Vector3(1.641, .984 + key * .981, 1.176)
	block.add(_styles[_distant(key)], far, scale, .216 * sin(m))
	if posmod(step, 3) != 0:
		var plinth := Vector3(172.7 * side, MailDistrict.QUAY, -m)
		var fit := Vector3(1., 1.21 + key * .38, 1.34)
		block.add(_shops, plinth, fit, PI if side < 0 else .0)


func _distant(proportion: float) -> MailTower.Kind:
	if proportion < .194:
		return MailTower.Kind.ROTUNDA
	if proportion < .456:
		return MailTower.Kind.PINNACLE
	if proportion < .695:
		return MailTower.Kind.ZIGGURAT
	return MailTower.Kind.DISTANT


func _style(zone: MailDistrict.Area, id: int, index: int) -> MailTower.Kind:
	match zone:
		MailDistrict.Area.FOUNDRY:
			return MailTower.Kind.MILL if id % 3 else MailTower.Kind.STATION
		MailDistrict.Area.RESORT:
			if posmod(id, 5) == 1 and index > 38:
				return MailTower.Kind.OPERA
			return MailTower.Kind.TERRACE if id % 4 else MailTower.Kind.CRESCENT
		MailDistrict.Area.POWER:
			return MailTower.Kind.STATION
		MailDistrict.Area.GARDEN:
			var gem := MailTower.Kind.BEACON if id % 3 else MailTower.Kind.CRESCENT
			return MailTower.Kind.PINNACLE if index % 4 == 0 else gem
	var linear := MailTower.Kind.OFFICES if id % 3 else MailTower.Kind.BEACON
	return MailTower.Kind.CRESCENT if index % 4 == 0 else linear


func _frontage(block: MailBlock, edge: Vector3, zone: MailDistrict.Area, scale: float) -> void:
	block.add(_island, edge)
	if zone not in [MailDistrict.Area.SQUARE, MailDistrict.Area.RESORT, MailDistrict.Area.GARDEN]:
		return
	var starboard := edge.x > 0.
	var shore := Vector3(44. * signf(edge.x), edge.y, edge.z)
	var h := .749 + .292 * scale
	block.add(_shops, shore, Vector3(1., h, .979), .0 if starboard else PI)


func _arcade() -> ArrayMesh:
	# Two storeys of shopfronts under a set-back terrace, with a landing at the canal.
	var m := MailMetal.new()
	var glass := MailMetal.new()
	glass.box(Vector3(.0, 13., .0), Vector3(10., 27., 58.), MailTower.GLASS, .689)
	glass.box(Vector3(2., 28., .0), Vector3(6., 6., 51.), MailTower.DECO, .736)
	m.cuboid(Vector3(-3.1, 25.8, .0), Vector3(7.5, 1.959, 58.8), m.TIRES)
	m.cuboid(Vector3(2., 30.91, .0), Vector3(6.6, .873, 51.45), MailTower.METAL)
	m.cuboid(Vector3(-4., 8., .0), Vector3(12.6, 1.14, 61.), m.TIRES)
	for i: int in 8:
		var s := Vector3(-5.41, 12.41, (i - 3.5) * 7.086)
		var post := s - Vector3.BACK * 3.532
		m.cuboid(post, Vector3(.864, 24.9, .728), m.SLATE)
		m.cuboid(s, Vector3(.42, 4.941, 6.17), m.CARBON)
		m.cuboid(
			s + Vector3(-1.3, 5., .0), Vector3(4., .438, 6.788), m.TIN, Basis(Vector3.BACK, .21)
		)
		m.cuboid(post + Vector3(-3.24, -4.43, .0), Vector3(.683, 16., .718), m.SLATE)
		var tone := MailTower.LINER if i % 3 else MailTower.BLUE
		var warmth := tone.darkened(.036 + MailDistrict.variation(i, 2) * .19)
		m.cuboid(s + Vector3(-3.3, 4.61, .0), Vector3(.173, .29, 5.86), warmth)
		m.cuboid(post + Vector3(-3.24, 3.92, .0), Vector3(.741, .742, .741), tone)
		if i % 3 != 1:
			m.cuboid(s - Vector3.RIGHT * .315, Vector3(.241, 2.337, 5.358), warmth)
			m.cuboid(s - Vector3.RIGHT * .481, Vector3(.311, 3.846, .349), m.CARBON)
	return MailBlock.layer(m, _iron, MailBlock.layer(glass, _windows))


func _apron() -> ArrayMesh:
	var m := MailMetal.new()
	m.cuboid(Vector3.DOWN * .91, Vector3(147., 2.81, 61.), m.SLATE)
	m.cuboid(Vector3.UP * .33, Vector3(147.9, .471, 61.), m.TIRES)
	for i: int in 8:
		for side: float in [-1., 1.]:
			var p := Vector3(side * 73.11, -1.54, (i - 3.5) * 7.61)
			m.cuboid(p, Vector3(1.67, 6.31, .783), m.TIRES)
			m.cuboid(p + Vector3.UP * 3.137, Vector3(1.24, .446, .79), MailTower.LINER)
	return MailBlock.layer(m, _iron)
