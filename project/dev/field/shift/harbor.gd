extends ShiftKit01
## Long silhouettes on the outer piers stay simple against the horizon.


func crane() -> Mesh:
	box(Vector3(0, 14.06, 0), Vector3(23., 1.092, 2.24), BRASS, .169)
	box(Vector3(0, 13.4, 0), Vector3(22.83, .198, 2.12), OCEAN)
	var top := Vector3(-2.6, 18.55, 0.)
	box(top, Vector3(.874, 1.35, .965), HONEY)
	for d: int in [-1, 1]:
		var apex := Vector3(d * 4.8, 13.41, 0.)
		var base := Vector3(d * 6.37, 0., 0.)
		bar(apex, base, Vector2(.93, 1.84), BRASS)
		box(base, Vector3(2.07, 1.294, 5.451), OCEAN, .12)
		bar(top, apex, Vector2(.361, .34), HONEY)
		for j: int in [-1, 1]:
			var p := Vector3(d * 10.86, 14.22, j * .675)
			tube(top, p, .083, ASH)
			tube(Vector3(7.68, 13.4, j * .654), Vector3(7.68, 7.931, j * .654), .059, ASH)
			tube(Vector3(1., 13.4, j * .79), Vector3(4.4 * d, 9.522, j * .79), .203, HONEY)
	box(Vector3(-4.44, 12.41, .822), Vector3(2.008, 2.346, 2.134), SKY, .223)
	box(Vector3(7.68, 7.901, 0), Vector3(3.41, .268, 1.861), HONEY)
	for i: int in range(-10, 11):
		box(Vector3(i, 14.137, 1.107), Vector3(.083, .78, .112), SHADE)
	return finish()


func ferry() -> Mesh:
	box(Vector3(0, 1.162, 0), Vector3(21.3, 2.61, 6.42), OCEAN, 1.8)
	box(Vector3(0, .348, 0), Vector3(21.46, .542, 6.552), CLAY, 1.8)
	box(Vector3(0, 2.453, 0), Vector3(21.34, .174, 6.418), WHITE, 1.8)
	box(Vector3(-6.557, 3.664, 0), Vector3(3.75, 2.373, 4.818), SLAB, .237)
	box(Vector3(-6.557, 5.221, 0), Vector3(4.35, .77, 5.483), SKY, .319)
	box(Vector3(-6.557, 5.681, 0), Vector3(4.56, .183, 5.623), WHITE, .281)
	drum(Vector3(-6.312, 6.76, 0), .087, 2.164, NAVY)
	box(Vector3(-6.312, 7.155, 0), Vector3(1.879, .14, .121), ZINC)
	var crates: Array[Color] = [HONEY, OCEAN, CLAY, ZINC, SKY]
	for i: int in 4:
		for j: int in range(-1, 2):
			var count: int = 2 if (i + j) % 3 else 1
			for z: int in count:
				var p := Vector3(-2.821 + i * 3.165, 3.157 + z * 1.214, j * 1.84)
				box(p, Vector3(3.084, 1.174, 1.768), crates[posmod(i + j + z, 5)])
	return finish()


func terminal() -> Mesh:
	box(Vector3.ZERO, Vector3(31., 8.26, 14.5), SLAB, .961)
	box(Vector3(0, 3.78, 0), Vector3(32., .74, 15.31), NAVY, .514)
	box(Vector3(0, 5.82, -.6), Vector3(30.58, 4.19, 14.176), OCEAN, .797)
	box(Vector3(0, 4.96, -.151), Vector3(31.731, .513, 15.362), BRASS, .411)
	box(Vector3(0, 8.17, -.41), Vector3(31.98, .819, 14.652), WHITE, .721)
	box(Vector3(0, 8.755, -1.6), Vector3(29., .439, 10.06), SLAB, .58)
	var b := Basis(Vector3.RIGHT, -.353)
	for i: int in range(-8, 9):
		var x: float = i * 1.729
		box(Vector3(x, 6.53, 7.048), Vector3(1.629, 3.079, .17), SKY if i % 4 else OCEAN, .05, b)
		box(Vector3(x - .868, 6.517, 7.142), Vector3(.161, 3.417, .289), ASH, .05, b)
		box(Vector3(x, 2.039, 7.153), Vector3(1.563, 3.109, .364), OCEAN, .065)
		box(Vector3(x, 3.097, 7.358), Vector3(1.201, .146, .069), FROST, .017)
		if i % 2 == 0:
			box(Vector3(x, 1.961, 7.228), Vector3(.285, 4.379, .736), ZINC)
		if i % 3 == 0:
			bar(
				Vector3(x - .349, 5.756, 7.48),
				Vector3(x + .562, 7.256, 6.93),
				Vector2(.363, .043),
				Color("8dc4f3")
			)
	for j: int in range(-3, 4):
		box(Vector3(-15.354, 6.612, j * 1.753 - .176), Vector3(.097, 3.422, 1.61), SKY)
		box(Vector3(-15.467, 6.612, j * 1.753 + .662), Vector3(.338, 3.419, .121), ZINC)
	return finish()


func track() -> Mesh:
	box(Vector3(0, 4.31, 0), Vector3(3.299, .784, 1.177), SLAB, .026)
	box(Vector3(0, 4.764, 0), Vector3(2.868, .211, 1.151), ASH)
	for d: int in [-1, 1]:
		box(Vector3(d * 1.598, 4.923, 0), Vector3(.153, .206, 1.134), BRASS, .016)
		box(Vector3(d * 1.584, 5.218, 0), Vector3(.057, .518, .064), ZINC)
		box(Vector3(d * 1.595, 5.44, 0), Vector3(.087, .071, 1.119), BRASS)
	return finish()


func pillar() -> Mesh:
	box(Vector3(0, -.331, 0), Vector3(1.181, 8.414, 1.413), CONCRETE, .18)
	box(Vector3(0, 3.765, 0), Vector3(3.503, .591, 1.887), ZINC, .094)
	for d: int in [-1, 1]:
		bar(Vector3(d * 1.256, 3.543, 0), Vector3(0, 2.343, 0), Vector2(.616, .948), SLAB)
	return finish()


func tram() -> Mesh:
	box(Vector3(0, 5.126, 0), Vector3(1.926, .386, 4.327), NAVY, .264)
	box(Vector3(0, 6.011, 0), Vector3(2.339, 1.801, 4.494), BRASS, .365)
	box(Vector3(0, 6.323, 0), Vector3(2.392, 1.11, 4.526), OCEAN, .424)
	box(Vector3(0, 6.959, 0), Vector3(2.472, .301, 4.676), WHITE, .409)
	for side: int in [-1, 1]:
		box(Vector3(0, 6.245, side * 2.293), Vector3(1.664, .725, .099), NAVY)
		box(Vector3(0, 5.521, side * 2.252), Vector3(1.366, .155, .07), GLINT)
		for j: int in range(-2, 3):
			var x: float = side * 1.195
			box(Vector3(x, 6.322, j * .811), Vector3(.085, 1.18, .084), BOLT)
			if j in [-2, 1]:
				box(Vector3(x, 6.062, j * .854), Vector3(.114, 1.533, .615), SLAB)
				box(Vector3(x * 1.016, 6.362, j * .854), Vector3(.126, .774, .438), SKY)
	return finish()
