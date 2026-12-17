extends SilentArt06
## Rivet's short service pistol and the spring-loaded cable cutter.


func sidearm() -> Mesh:
	box(Vector3(0., -.08, -.04), Vector3(.186, .541, .213), COAL, .047)
	box(Vector3(0., .201, .179), Vector3(.219, .175, .729), ASH, .053)
	box(Vector3(0., .279, .193), Vector3(.227, .121, .772), EGG, .041)
	box(Vector3(0., .375, .461), Vector3(.051, .094, .046), COAL, .011)
	box(Vector3(0., .134, .315), Vector3(.182, .121, .29), RUBBER, .018)
	drum(Vector3(0., .22, .675), .116, .368, COAL, FACE)
	drum(Vector3(0., .22, .589), .125, .049, BONE, FACE)
	drum(Vector3(0., .22, .84), .13, .056, ASH, FACE)
	drum(Vector3(0., .22, .87), .079, .044, COAL, FACE)
	for side: int in [-1, 1]:
		for i: int in 4:
			box(Vector3(.11 * side, .27, .218 + i * .073), Vector3(.021, .082, .041), COAL, .01)
		box(Vector3(.114 * side, .226, -.043), Vector3(.024, .106, .187), NAVY, .01)
		drum(Vector3(.129 * side, .226, -.043), .037, .017, AQUA, AXLE)
	return finish()


func shear(side: int) -> Mesh:
	var body := Basis(Vector3.UP, side * .17)
	var bend := Basis(Vector3.UP, -side * .714)
	box(Vector3(side * .084, .0, .364), Vector3(.165, .165, .735), BONE, .048, body)
	box(Vector3(side * .049, .0, .844), Vector3(.128, .125, .426), EGG, .036, bend)
	box(Vector3(-side * .076, .0, 1.012), Vector3(.069, .086, .171), BONE, .018, bend)
	for edge: int in [-1, 1]:
		var place := Vector3(side * .089, edge * .083, .358)
		box(place, Vector3(.071, .024, .537), COAL, .017, body)
		drum(Vector3(.0, edge * .121, .0), .069, .031, AQUA)
	drum(Vector3.ZERO, .141, .221, COAL)
	drum(Vector3.ZERO, .102, .247, BOLT)
	return finish()
