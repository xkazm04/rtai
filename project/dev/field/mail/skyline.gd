class_name MailSkyline
extends RefCounted
## Gaps in the street wall reveal the opposite shore. A floor of 3-4 m
## keeps the city in scale even where a tower is only a silhouette.

var _styles: Array[ArrayMesh] = []
var _windows: ShaderMaterial
var _iron: ShaderMaterial
var _island := ArrayMesh.new()


func build(block: MailBlock, windows: ShaderMaterial, steel: ShaderMaterial) -> void:
	_windows = windows
	_iron = steel
	for kind: MailTower.Kind in MailTower.Kind.values():
		_styles.append(MailTower.new().build(kind, _windows, _iron))
	_island = _apron()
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
	block.add(_island, edge)
	var court := side > 0 and m >= 0. and m < 293.
	if zone == MailDistrict.Area.POWER and MailDistrict.utility_gap(edge):
		return
	if absi(i - MailConcourse.BAY) <= 1:
		court = true
	if not court and (v > .176 or i in [1, 2, 3]):
		var kind := _style(zone, id, i)
		var r := .894 + .153 * v
		var h := .75 + .391 * j
		var offset := 72.6 + 14. * j
		if i == 1 and side < 0:
			kind = MailTower.Kind.CRESCENT
			offset = 66.84
		if i < 7 and side < 0:
			h = maxf(h, .905)
		if zone == MailDistrict.Area.GARDEN:
			offset += 11.4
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


func _shore(block: MailBlock, side: int, i: int) -> void:
	var h := MailDistrict.variation(i, side * 12)
	var k := MailDistrict.variation(i + 32, side * 17)
	var m := float(i) * 79. + side * 22.
	var zone := MailDistrict.area(m)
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
			return MailTower.Kind.TERRACE if id % 4 else MailTower.Kind.CRESCENT
		MailDistrict.Area.POWER:
			return MailTower.Kind.STATION
		MailDistrict.Area.GARDEN:
			if index % 4 == 0:
				return MailTower.Kind.PINNACLE
			return MailTower.Kind.BEACON if id % 3 else MailTower.Kind.CRESCENT
	var linear := MailTower.Kind.OFFICES if id % 3 else MailTower.Kind.BEACON
	return MailTower.Kind.CRESCENT if index % 4 == 0 else linear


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
