extends ShiftKit01
## The chipped enamel cap and heavy cable tie him to the port authority.


func head() -> Mesh:
	box(Vector3(0, 0., 0), Vector3(.874, .816, .802), HONEY, .142)
	box(Vector3(0, .026, .267), Vector3(.833, .491, .431), NAVY, .097)
	box(Vector3(0, .056, .486), Vector3(.691, .346, .108), COAL, .043)
	box(Vector3(0, .029, .541), Vector3(.508, .077, .034), GLINT, .018)
	box(Vector3(0, -.246, .307), Vector3(.684, .265, .338), BRASS, .058)
	box(Vector3(0, -.278, .49), Vector3(.44, .221, .067), COAL, .026)
	for i: int in 3:
		box(Vector3(0, -.356 + i * .071, .538), Vector3(.424, .032, .039), HONEY, .012)
	studs(Vector3(0, -.246, .487), .267, .073, ASH, .023)
	for d: int in [-1, 1]:
		drum(Vector3(.433 * d, .01, -.02), .221, .133, NAVY, AXLE)
		drum(Vector3(.525 * d, .01, -.02), .152, .074, BRASS, AXLE)
		drum(Vector3(.574 * d, .01, -.02), .073, .033, SHADE, AXLE)
	drum(Vector3(0, .343, 0), .534, .122, COAL)
	drum(Vector3(0, .415, 0), .562, .204, NAVY)
	drum(Vector3(0, .504, -.015), .607, .121, BRASS)
	drum(Vector3(0, .574, -.015), .574, .036, HONEY)
	box(Vector3(0, .297, .369), Vector3(.866, .066, .562), COAL, .177)
	box(Vector3(0, .331, .369), Vector3(.848, .025, .584), BRASS, .182)
	box(Vector3(0, .458, .546), Vector3(.411, .237, .089), NAVY, .059)
	cog(Vector3(0, .457, .601), .109, BRASS, COAL)
	return finish()


func torso() -> Mesh:
	drum(Vector3(0, 2.127, 0), .257, .345, COAL)
	box(Vector3(0, 1.3, 0), Vector3(1.002, 1.09, .791), ASH, .144)
	box(Vector3(0, 1.697, 0), Vector3(1.333, .795, .771), BRASS, .156)
	box(Vector3(0, 1.778, .385), Vector3(.896, .528, .081), NAVY, .104)
	box(Vector3(0, 1.773, .435), Vector3(.732, .276, .047), HONEY, .074)
	box(Vector3(0, 1.824, .477), Vector3(.31, .052, .025), GLINT, .009)
	studs(Vector3(0, 1.7, .397), .51, .224, NAVY, .037)
	arc(
		Vector3(.572, 1.674, -.26),
		Vector3(1.213, 3.027, -.616),
		Vector3(.22, 2.463, -.11),
		.102,
		COAL
	)
	for i: int in 4:
		drum(Vector3(0, 1.173 + i * .07, 0), .523, .052, COAL)
	return finish()


func shoulder() -> Mesh:
	drum(Vector3.ZERO, .307, .547, COAL, AXLE)
	box(Vector3(0, .097, 0), Vector3(.564, .538, .741), HONEY, .127)
	box(Vector3(0, .162, 0), Vector3(.566, .442, .755), BRASS, .132)
	box(Vector3(-.052, .168, 0), Vector3(.134, .45, .773), IVORY, .053)
	studs(Vector3(0, .164, .371), .179, .093, ASH, .033)
	drum(Vector3(0, -.246, 0), .188, .388, ASH)
	drum(Vector3(0, -.303, 0), .199, .109, BOLT)
	drum(Vector3(0, -.481, 0), .212, .412, COAL, AXLE)
	return finish()


func palm(pointing: bool) -> Mesh:
	drum(Vector3(0, 0, .261), .229, .511, NAVY, FACE)
	drum(Vector3(0, 0, .266), .257, .301, BRASS, FACE)
	drum(Vector3(0, 0, .478), .219, .105, BOLT, FACE)
	drum(Vector3(0, 0, .554), .216, .094, COAL, FACE)
	box(Vector3(0, .0, .733), Vector3(.422, .377, .383), NAVY, .074)
	for i: int in 3:
		var x: float = (i - 1) * .142
		box(Vector3(x, .122, .781), Vector3(.129, .138, .294), BOLT, .036)
		if pointing and i == 0:
			box(Vector3(x, .094, 1.092), Vector3(.133, .175, .461), SHADE, .035)
			box(Vector3(x, .065, 1.326), Vector3(.134, .171, .143), BOLT, .035)
		else:
			box(Vector3(x, -.036, .943), Vector3(.13, .236, .153), BOLT, .032)
	box(Vector3(-.24, -.042, .692), Vector3(.159, .196, .231), BOLT, .024)
	return finish()
