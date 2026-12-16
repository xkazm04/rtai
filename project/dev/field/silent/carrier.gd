extends SilentArt06
## Rivet's body uses a larger basis on the crane deck. Preserve his
## round collar and shortened employee pass below the safety light.


func body() -> Mesh:
	box(Vector3(0., -.337, -.03), Vector3(.754, .343, .561), COAL, .132)
	for i: int in [-1, 1]:
		drum(Vector3(.389 * i, -.309, .031), .151, .123, ASH, AXLE)
		box(Vector3(.296 * i, -.289, .237), Vector3(.166, .174, .118), BONE, .031)
	box(Vector3(0., .012, 0.), Vector3(.938, .697, .671), RUBBER, .132)
	box(Vector3(0., .006, .067), Vector3(.851, .623, .724), ASH, .104)
	RivetShell3D.badge(self, Vector3(0, .059, .46), 1.58)
	RivetShell3D.collar(self, Vector3(0, .342, .023), .494)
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
