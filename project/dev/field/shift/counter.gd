extends ShiftKit01
## The desk is a distinct piece of the level, complete with the disputed paperwork.


func desk() -> Mesh:
	box(Vector3(0, .53, 0), Vector3(3.96, 1.031, 1.147), ZINC, .126)
	box(Vector3(0, 1.073, 0), Vector3(4.128, .162, 1.326), SLAB, .051)
	box(Vector3(0, .985, 0), Vector3(4.162, .041, 1.357), ASH, .022)
	for i: int in 5:
		var x: float = -1.534 + i * .767
		box(Vector3(x, .526, .576), Vector3(.749, .826, .072), CONCRETE, .012)
		studs(Vector3(x, .516, .623), .307, .347, ASH, .018)
	warning(Vector3(0, .225, .627), Vector2(2.678, .235), 8)
	for d: int in [-1, 1]:
		for z: int in [-1, 1]:
			box(Vector3(1.949 * d, 1.062, .555 * z), Vector3(.197, .186, .235), BRASS, .023)
			drum(Vector3(1.951 * d, 1.15, .569 * z), .037, .043, NAVY)
		drum(Vector3(d * 1.686, 1.156, -.13), .128, .043, IVORY)
	_box_file()
	_papers()
	return finish()


func _papers() -> void:
	var p := Vector3(-.657, 1.204, .333)
	var b := Basis(Vector3.UP, -.25) * Basis(Vector3.RIGHT, .127)
	box(p, Vector3(.794, .043, .766), CLAY, .02, b)
	box(p + b * Vector3(0, .026, 0), Vector3(.747, .024, .725), PAPER, .01, b)
	for j: int in 6:
		var w: float = .22 if j % 3 == 0 else .342
		box(p + b * Vector3(-.14, .043, -.19 + j * .069), Vector3(w, .009, .019), BOLT, .002, b)
	var stamp := p + b * Vector3(.181, .045, .141)
	drum(stamp, .134, .009, CLAY, b)
	drum(stamp + b.y * .007, .102, .008, PAPER, b)
	cog(stamp + b.y * .014, .067, CLAY, PAPER)
	for i: int in 4:
		box(
			Vector3(-1.527, 1.183 + .041 * i, -.069),
			Vector3(.566, .048, .369),
			PAPER if i % 2 else NAVY,
			.018,
			Basis(Vector3.UP, sin(i * 1.38) * .17)
		)
	box(Vector3(-.056, 1.199, -.132), Vector3(.395, .121, .338), COAL, .029)
	box(Vector3(-.056, 1.263, -.132), Vector3(.321, .039, .287), RUST, .024)
	drum(Vector3(-.056, 1.334, -.132), .038, .169, NAVY)
	drum(Vector3(-.056, 1.438, -.132), .104, .126, Color("d6422c"))


func _box_file() -> void:
	var brown := Color("a96841")
	box(Vector3(.779, 1.302, .336), Vector3(.583, .273, .431), brown, .031)
	for i: int in 6:
		var p := Vector3(.773, 1.443, .193 + i * .055)
		var b := Basis(Vector3.BACK, sin(i * 1.24) * .153)
		box(p, Vector3(.434, .267 + .081 * cos(i * .776), .031), IVORY if i % 2 else BOLT, .007, b)
	box(Vector3(.779, 1.377, .559), Vector3(.583, .043, .028), CLAY, .015)
	studs(Vector3(.779, 1.295, .557), .23, .093, COAL, .016)


func arch() -> Mesh:
	for d: int in [-1, 1]:
		var x: float = 2.084 * d
		box(Vector3(x, 1.989, -1.774), Vector3(.389, 4.117, .517), BRASS, .071)
		box(Vector3(x, .553, -1.774), Vector3(.595, 1.16, .693), ASH, .046)
		bar(Vector3(x, 3.064, -1.57), Vector3(x * .597, 3.927, -1.452), Vector2(.23, .27), COAL)
		bar(Vector3(x, 2.671, -1.739), Vector3(x, 3.928, -.082), Vector2(.183, .235), HONEY)
	box(Vector3(0, 4.117, -.969), Vector3(4.843, .503, 2.186), BRASS, .116)
	box(Vector3(0, 4.004, -.974), Vector3(4.869, .16, 2.211), HONEY, .067)
	box(Vector3(0, 4.076, .109), Vector3(1.649, .419, .173), NAVY, .029)
	box(Vector3(0, 4.076, .217), Vector3(1.14, .172, .074), GLINT, .023)
	studs(Vector3(0, 4.076, .213), .698, .121, BOLT, .022)
	drum(Vector3(.243, 3.714, -.587), .067, .42, ASH)
	drum(Vector3(.243, 3.487, -.587), .259, .147, NAVY)
	drum(Vector3(.243, 3.39, -.587), .212, .064, GLINT)
	_standard()
	return finish()


func _standard() -> void:
	var p := Vector3(1.926, 2.814, -.151)
	box(p, Vector3(.693, 1.68, .041), PAPER, .018)
	box(p + Vector3.UP * .812, Vector3(.848, .084, .093), NAVY, .022)
	bar(p + Vector3(-.302, -.746, .028), p + Vector3(.291, -.351, .028), Vector2(.118, .014), CLAY)
	bar(p + Vector3(-.111, -.784, .028), p + Vector3(.302, -.51, .028), Vector2(.053, .014), CLAY)
	cog(p + Vector3(0, .114, .021), .236, NAVY, PAPER)
	for d: int in [-1, 1]:
		tube(p + Vector3(.26 * d, .84, 0), p + Vector3(.26 * d, 1.079, 0), .024, BOLT)
