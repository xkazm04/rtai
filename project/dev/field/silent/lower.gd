extends SilentArt06
## Stacked intermodal boxes, weigh station and transfer straddle cranes.


func blocks() -> Mesh:
	box(Vector3(0., -.697, .0), Vector3(28., 1.411, 46.), BOLT, .156)
	box(Vector3(-13.912, .188, .0), Vector3(.337, .389, 45.851), NAVY, .064)
	for i: int in 18:
		box(Vector3(-9.762, .012, 2.499 * (i - 8.5)), Vector3(.177, .077, 1.971), EGG)
		box(Vector3(-13.94, .449, 2.499 * (i - 8.5)), Vector3(.475, .439, .769), SAFETY)
	var selection: Array[Color] = [SKY, HULL, DEEP, ORANGE, SAFETY, GLASS, TANGERINE]
	for j: int in 5:
		for i: int in 6:
			var at := Vector3((j - 2.5) * 3.377 + 3.546, .0, (i - 2.5) * 6.744)
			var n: int = 1 + posmod(j * 23 + i * 3, 4)
			for k: int in n:
				var p := at + Vector3.UP * (.981 + k * 2.014)
				var tint: Color = selection[posmod(i * 2 - j + k * 4, 7)]
				box(p, Vector3(2.73, 1.971, 5.445), tint, .063)
				box(p + Vector3(0., .898, .0), Vector3(2.813, .077, 5.514), ASH, .024)
				if j == 0 or i == 5:
					_hatches(p)
	return finish()


func _hatches(p: Vector3) -> void:
	for side: int in [-1, 1]:
		var corner := p + Vector3(-1.365, .0, 2.637 * side)
		box(corner, Vector3(.057, 1.977, .147), ASH)
		box(p + Vector3(.921 * side, .0, 2.751), Vector3(.121, 1.941, .068), CLIP)
	for i: int in 8:
		box(p + Vector3(-1.371, -.09, (i - 3.5) * .608), Vector3(.07, 1.512, .103), NAVY)
	box(p + Vector3(-1.412, .498, -.791), Vector3(.034, .451, 2.189), HULL)


func swivel() -> Mesh:
	for x: int in [-1, 1]:
		for z: int in [-1, 1]:
			var p := Vector3(4.115 * x, .0, 2.212 * z)
			box(p + Vector3.UP * 5.243, Vector3(.61, 10.58, .706), SAFETY, .076)
			box(p + Vector3.UP * 1.39, Vector3(1.24, 2.96, 1.882), DEEP, .073)
			var dir := Vector3.UP * 4.684 - Vector3(2.612 * x, .0, 1.826 * z)
			tube(p + Vector3.UP * 5.277, p + Vector3.UP * 5.277 + dir, .217, LEMON)
		var bar := Vector3(.0, 10.596, 2.217 * x)
		box(bar, Vector3(28.487, .76, .764), LEMON, .085)
		box(bar + Vector3.UP * .441, Vector3(26.491, .153, .852), HULL, .051)
	box(Vector3(-.171, 11.227, .0), Vector3(3.782, 1.181, 6.167), NAVY, .139)
	box(Vector3(-.171, 12.148, .0), Vector3(3.36, .782, 5.979), EGG, .126)
	for n: int in 6:
		box(Vector3(-2.083, 11.21, (n - 2.5) * 1.01), Vector3(.18, .77, .77), GLASS)
	drum(Vector3(.794, 13.623, .316), .116, 2.314, SAFETY)
	drum(Vector3(.794, 14.812, .316), .193, .377, SHINE)
	for u: int in [-1, 1]:
		drum(Vector3(.0, 7.931, u * 1.637), .057, 6.343, COAL)
	box(Vector3(.0, 4.573, .0), Vector3(2.51, .672, 5.61), ASH, .05)
	box(Vector3(.0, 3.165, .0), Vector3(2.793, 2.169, 5.577), ORANGE, .056)
	return finish()
