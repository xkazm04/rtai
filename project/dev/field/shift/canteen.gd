extends ShiftKit01
## The break room sits in the middle of the playable square.


func lunch() -> Mesh:
	for d: int in [-1, 1]:
		var p := Vector3(d * .734, .41, 0)
		box(p, Vector3(.09, .86, .625), ASH, .032)
		for side: int in [-1, 1]:
			box(Vector3(d * .686, .238, side * .674), Vector3(.137, .47, .136), NAVY)
			box(Vector3(d * .633, .626, side * .053), Vector3(.154, .096, .166), CLAY)
	for j: int in range(-1, 2):
		box(Vector3(0, .886, j * .264), Vector3(2.071, .102, .259), Color("b26939"), .023)
	for j: int in [-1, 1]:
		box(Vector3(0, .466, j * .701), Vector3(2.05, .092, .331), Color("9b6036"))
		for i: int in range(-1, 2):
			var p := Vector3(i * .634 + .164 * j, 1.048, j * .211)
			drum(p, .103, .229, IVORY)
			drum(p + Vector3.UP * .116, .083, .012, CLAY)
			drum(p, .106, .064, HONEY)
	drum(Vector3(0, 1.558, 0), .044, 3.122, NAVY)
	return finish()


func shade() -> Mesh:
	drum(Vector3.ZERO, 1.644, .075, HONEY)
	for i: int in 16:
		var b := Basis(Vector3.UP, i * TAU / 16.)
		var tone: Color = BRASS if i % 4 else Color("ffdf88")
		var t: Basis = b * Basis(Vector3.RIGHT, .289)
		box(b * Vector3(0, .131, 1.212), Vector3(.545, .089, .959), tone, .021, t)
		box(b * Vector3(0, -.066, 1.586), Vector3(.616, .155, .091), tone, .036, b)
		tube(b * Vector3(0, -.041, 1.676), Vector3(0, .493, 0), .013, IVORY)
	drum(Vector3(0, .321, 0), .962, .083, BRASS)
	drum(Vector3(0, .424, 0), .592, .15, YELLOW)
	drum(Vector3(0, .549, 0), .103, .137, ASH)
	return finish()


func worker(tone: Color) -> Mesh:
	box(Vector3(0, .854, 0), Vector3(.533, .728, .513), tone, .093)
	box(Vector3(0, .863, .221), Vector3(.382, .354, .17), ASH, .031)
	box(Vector3(0, .924, .308), Vector3(.22, .038, .03), GLINT, .008)
	drum(Vector3(0, 1.234, 0), .117, .179, NAVY)
	box(Vector3(0, 1.47, 0), Vector3(.501, .418, .439), NAVY, .061)
	box(Vector3(0, 1.473, .151), Vector3(.434, .246, .247), COAL, .046)
	box(Vector3(0, 1.451, .282), Vector3(.249, .052, .03), MINT, .011)
	drum(Vector3(0, 1.66, 0), .34, .075, tone)
	drum(Vector3(0, 1.722, 0), .246, .112, tone)
	for d: int in [-1, 1]:
		var a := Vector3(d * .344, 1.087, 0.)
		var b := a + Vector3(d * .035, -.297, .143)
		var c := b + Vector3(-d * .095, .203, .236)
		drum(a, .103, .136, tone, AXLE)
		tube(a, b, .066, NAVY)
		tube(b, c, .074, tone)
		drum(c, .089, .106, ASH)
		drum(Vector3(d * .253, 1.472, .01), .104, .094, BOLT, AXLE)
		tube(Vector3(d * .136, .543, .098), Vector3(d * .136, .446, .306), .093, ASH)
		drum(Vector3(d * .136, .289, .302), .076, .356, NAVY)
		box(Vector3(d * .136, .104, .35), Vector3(.163, .19, .26), tone, .034)
	return finish()
