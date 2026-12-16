extends SilentArt06
## Ocean-going freighters with cellular container stacks, and working piers
## below the tower. Far silhouettes are grouped by vessel rather than part.


func ship() -> Mesh:
	box(Vector3(.0, .0, .0), Vector3(24.23, 1.242, 5.58), ORANGE, .89)
	box(Vector3(.0, .823, .0), Vector3(24.257, 1.017, 5.6), COAL, .93)
	box(Vector3(.0, 1.402, .0), Vector3(24.37, .253, 5.62), BONE, .928)
	var tones: Array[Color] = [SKY, ORANGE, SAFETY, HULL, DEEP, TANGERINE, GLASS]
	for column: int in 5:
		for j: int in range(-1, 2):
			for layer: int in 2:
				var index: int = posmod(column * 2 + j * 3 + layer * 4, 7)
				var p := Vector3(3.137 * column - 5.041, 2.17 + 1.314 * layer, j * 1.574)
				box(p, Vector3(3.065, 1.269, 1.496), tones[index], .108)
	_cabin()
	return finish()


func _cabin() -> void:
	box(Vector3(-8.83, 3.27, .0), Vector3(2.714, 3.466, 4.627), EGG, .176)
	for j: int in 3:
		box(Vector3(-8.833, 2.89 + j * .702, .0), Vector3(2.812, .211, 4.731), SKY)
	box(Vector3(-8.763, 5.196, .0), Vector3(2.464, .5, 5.21), NAVY)
	box(Vector3(-8.764, 5.601, .0), Vector3(2.713, .315, 5.323), EGG)
	drum(Vector3(-8.41, 6.437, .0), .134, 2.68, HULL)
	drum(Vector3(-8.41, 7.775, .0), .19, .33, SHINE)
	drum(Vector3(-10.412, 3.946, .0), .466, 3.33, SAFETY)
	drum(Vector3(-10.412, 5.527, .0), .492, .529, NAVY)
	drum(Vector3(10.251, 2.716, .0), .083, 3.193, HULL)


func wharf() -> Mesh:
	box(Vector3(.0, .012, .0), Vector3(85., 1.736, 15.78), CLIP, .336)
	box(Vector3(.0, .84, 7.681), Vector3(85., .317, .517), HULL)
	for x: int in range(-15, 16):
		var slot := Vector3(x * 2.661, 1.626, -2.14)
		var c: Color = OCEAN if x % 3 else ORANGE
		box(slot, Vector3(2.449, 1.56, 6.366), c)
		if x % 2:
			box(slot + Vector3.UP * 1.652, Vector3(2.451, 1.566, 6.381), HULL)
	for i: int in range(-2, 3):
		_crane(Vector3(17. * i, .72, 5.485))
	return finish()


func _crane(p: Vector3) -> void:
	for side: int in [-1, 1]:
		var leg := p + Vector3(2.961 * side, .0, .0)
		tube(leg, leg + Vector3(-.337 * side, 7.45, .0), .176, LEMON)
		tube(leg - Vector3.BACK * 4.838, leg + Vector3(.0, 7.45, .0), .137, HULL)
	box(p + Vector3.UP * 7.547, Vector3(8.168, .779, 3.121), SAFETY)
	box(p + Vector3(.0, 8.314, 5.614), Vector3(1.586, .56, 22.95), HULL)
	box(p + Vector3(.0, 9.258, -2.371), Vector3(2.021, 1.452, 3.146), ORANGE)
	box(p + Vector3(.0, 10.414, .0), Vector3(.725, 4.597, .719), SAFETY)
	for z: float in [-4.7, 7., 14.391]:
		tube(p + Vector3(0., 12.754, .0), p + Vector3(0., 8.315, z), .089, HULL)
	drum(p + Vector3(0., 6.613, 10.47), .049, 3.196, NAVY)
	box(p + Vector3(0., 4.839, 10.47), Vector3(1.87, .456, 1.643), SAFETY)
