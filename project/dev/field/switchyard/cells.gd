class_name YardCells
extends RefCounted

var spots: Array[Vector2] = []
var captured: PackedInt32Array
var charge: int
var total: int
var flash: int
var repaired: int
var nearest: Vector2
var sealed: Array[int] = []
var last_stamp := -120
var receipt: StringName
var trains: int


func _init(map: YardRunway) -> void:
	for i: int in map.piers.size() - 1:
		var a := map.piers[i]
		if a.link == YardPier.Link.FORK:
			trains += 1
		var b := map.piers[i + 1]
		var left := a.origin.x + a.width
		var gap := a.gap
		for j: int in 3:
			var u: float = .15 + j * .35
			var x := left + gap * u
			var y := lerpf(a.origin.y, b.origin.y, u) - 72. - sin(u * PI) * 99.
			if a.has_hook():
				x = left + gap * (.415 + j * .192)
				y = b.origin.y - 114. - (j - 1.) * 7.
			if a.link == YardPier.Link.SPRING:
				x = left - 43. + j * 72.
				y = b.origin.y - 28. - j * 18.
			if i == 0:
				x = left + 176. + j * 55.
				y = b.origin.y + 80.
			spots.append(Vector2(x, y))
	@warning_ignore("return_value_discarded")
	captured.resize(spots.size())
	captured.fill(-1)
	for i: int in 3:
		captured[i] = -2


func collect(f: YardRunner) -> void:
	if f.respawn > 0:
		return
	var mid := f.p + YardLine.HIP
	for i: int in range(maxi(0, f.latest - 1) * 3, mini((f.latest + 2) * 3, spots.size())):
		if captured[i] != -1 or spots[i].distance_squared_to(mid) > 74. * 74.:
			continue
		captured[i] = f.tick
		nearest = spots[i]
		total += 1
		flash = 18
		charge = mini(charge + 1, 9)
		if charge == 9 and f.hearts < 3:
			f.hearts += 1
			repaired += 1
			charge = 3


func freight(f: YardRunner, id: int) -> void:
	if sealed.has(id):
		return
	sealed.append(id)
	last_stamp = f.tick
	if f.hearts < 3:
		f.hearts += 1
		repaired += 1
		receipt = &"YARD__REPAIR"
	elif charge < 9:
		charge = mini(9, charge + 3)
		receipt = &"YARD__CHARGE"
	else:
		receipt = &"YARD__SEAL"
