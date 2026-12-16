extends SilentArt06
## Rivet. The broad hydraulic cuffs and the handle above the visor carry the
## silhouette even in the overhead planning view.


func body() -> Mesh:
	box(Vector3(0., -.337, -.03), Vector3(.754, .343, .561), COAL, .132)
	for i: int in [-1, 1]:
		drum(Vector3(.389 * i, -.309, .031), .151, .123, ASH, AXLE)
		box(Vector3(.296 * i, -.289, .237), Vector3(.166, .174, .118), BONE, .031)
	box(Vector3(0., .012, 0.), Vector3(.938, .697, .671), RUBBER, .132)
	box(Vector3(0., .006, .067), Vector3(.851, .623, .724), ASH, .104)
	box(Vector3(0., -.046, .407), Vector3(.678, .486, .109), NAVY, .055)
	for n: int in 3:
		box(Vector3(0., .077 - n * .112, .468), Vector3(.407, .051, .041), COAL, .013)
	box(Vector3(0., -.247, .446), Vector3(.305, .103, .08), COAL, .017)
	box(Vector3(0., -.242, .494), Vector3(.207, .048, .045), AQUA, .011)
	box(Vector3(0., .322, .033), Vector3(1.015, .266, .843), COAL, .116)
	_stripes()
	box(Vector3(0., -.059, -.352), Vector3(.753, .529, .225), EGG, .094)
	box(Vector3(0., -.047, -.49), Vector3(.432, .358, .118), COAL, .063)
	for n: int in 3:
		box(
			Vector3(0., .041 - .089 * n, -.551),
			Vector3(.343, .047, .044),
			AQUA if n < 2 else NAVY,
			.01
		)
	drum(Vector3(0., .467, .024), .227, .222, NAVY)
	studs(Vector3(.0, -.035, .469), Vector2(.287, .159), BOLT, .022)
	return finish()


func helmet() -> Mesh:
	box(Vector3(0., .0, .0), Vector3(.764, .517, .636), EGG, .128)
	box(Vector3(0., -.013, .284), Vector3(.673, .371, .181), BONE, .084)
	box(Vector3(0., -.032, .383), Vector3(.476, .217, .078), RUBBER, .033)
	box(Vector3(0., -.032, .427), Vector3(.39, .118, .049), GLASS, .024)
	box(Vector3(0., -.023, .461), Vector3(.324, .074, .021), AQUA, .015)
	studs(Vector3(0., .0, .381), Vector2(.263, .131), ASH, .018)
	for d: int in [-1, 1]:
		drum(Vector3(.381 * d, .0, .0), .321, .121, COAL, AXLE)
		drum(Vector3(.453 * d, .0, .0), .256, .112, NAVY, AXLE)
		drum(Vector3(.515 * d, .0, .0), .171, .064, ASH, AXLE)
		drum(Vector3(.552 * d, .0, .0), .106, .054, SAFETY, AXLE)
		drum(Vector3(.582 * d, .0, .0), .04, .024, BRASS, AXLE)
		var pin := Vector3(.228 * d, .535, -.079)
		tube(Vector3(.298 * d, .164, -.14), pin, .052, COAL)
		drum(pin, .083, .101, COAL, AXLE)
		drum(pin + Vector3(.063 * d, 0., 0.), .037, .053, CLIP, AXLE)
	drum(Vector3(0., .535, -.079), .071, .366, SAFETY, AXLE)
	box(Vector3(0., .057, -.326), Vector3(.58, .222, .08), HULL, .031)
	for i: int in 4:
		box(Vector3((i - 1.5) * .088, .057, -.372), Vector3(.044, .103, .026), NAVY, .01)
	return finish()


func arm(side: int) -> Mesh:
	drum(Vector3.ZERO, .219, .321, NAVY, AXLE)
	box(Vector3(.063 * side, -.16, .0), Vector3(.324, .493, .385), BONE, .078)
	drum(Vector3(.247 * side, -.124, .0), .063, .041, COAL, AXLE)
	drum(Vector3(0., -.393, .016), .163, .343, COAL, AXLE)
	drum(Vector3(.19 * side, -.393, .016), .09, .079, ASH, AXLE)
	return finish()


func cuff(side: int) -> Mesh:
	drum(Vector3(0., -.21, .0), .26, .381, NAVY)
	drum(Vector3(0., -.21, .0), .272, .225, COAL)
	drum(Vector3(0., -.248, .0), .297, .113, AQUA)
	drum(Vector3(0., -.384, .0), .284, .154, BONE)
	box(Vector3(0., -.526, .02), Vector3(.432, .251, .414), RUBBER, .087)
	for i: int in 3:
		var p := Vector3((i - 1) * .142, -.654, .092)
		box(p, Vector3(.117, .157, .239), NAVY, .044)
		box(p + Vector3(0., -.072, .06), Vector3(.09, .124, .141), ASH, .031)
	box(Vector3(-.21 * side, -.511, .148), Vector3(.152, .204, .214), COAL, .046)
	return finish()


func thigh() -> Mesh:
	drum(Vector3(0., -.19, .0), .142, .374, NAVY)
	box(Vector3(0., -.182, .032), Vector3(.372, .317, .377), HULL, .062)
	drum(Vector3(0., -.431, .0), .165, .39, COAL, AXLE)
	drum(Vector3(0., -.431, .0), .097, .432, BOLT, AXLE)
	return finish()


func shin() -> Mesh:
	drum(Vector3(0., -.179, .0), .122, .392, COAL)
	box(Vector3(0., -.192, .024), Vector3(.343, .299, .371), EGG, .078)
	box(Vector3(0., -.196, .213), Vector3(.129, .099, .037), SAFETY, .008)
	drum(Vector3(0., -.379, .0), .131, .27, NAVY, AXLE)
	return finish()


func shoe() -> Mesh:
	box(Vector3(0., -.12, .063), Vector3(.432, .129, .643), COAL, .082)
	box(Vector3(0., -.012, .067), Vector3(.422, .272, .614), ASH, .075)
	box(Vector3(0., .044, .198), Vector3(.404, .223, .384), HULL, .052)
	box(Vector3(0., .022, .388), Vector3(.13, .129, .04), SAFETY, .02)
	studs(Vector3(0., .044, .398), Vector2(.155, .056), COAL, .022)
	return finish()


func _stripes() -> void:
	for i: int in range(-1, 2):
		box(
			Vector3(i * .31, .33, .447),
			Vector3(.174, .238, .062),
			ORANGE,
			.016,
			Basis(Vector3.BACK, -.42)
		)
		box(
			Vector3(i * .31, .33, -.379),
			Vector3(.161, .234, .051),
			ORANGE,
			.014,
			Basis(Vector3.BACK, .42)
		)
