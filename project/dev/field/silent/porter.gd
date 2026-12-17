extends SilentArt06
## Port authority surveyor. Long-legged camera rigs, distinct from the squat
## courier in both height and cadence.


func body() -> Mesh:
	drum(Vector3.ZERO, .134, .573, NAVY, AXLE)
	drum(Vector3.ZERO, .196, .183, COAL, AXLE)
	drum(Vector3(0., .145, .0), .144, .244, ASH)
	drum(Vector3(0., .259, .0), .184, .079, SAFETY)
	box(Vector3(0., .224, -.327), Vector3(.496, .387, .564), RUBBER, .064)
	return finish()


func optic() -> Mesh:
	box(Vector3(.0, .0, .021), Vector3(.673, .437, .759), NAVY, .069)
	box(Vector3(.0, -.022, .369), Vector3(.612, .328, .315), COAL, .083)
	box(Vector3(.0, .0, .544), Vector3(.517, .187, .047), BRASS, .032)
	box(Vector3(.0, .005, .572), Vector3(.447, .096, .043), SHINE, .025)
	box(Vector3(.0, -.247, .214), Vector3(.286, .197, .455), ASH, .053)
	drum(Vector3(.0, -.314, .521), .124, .637, COAL, FACE)
	drum(Vector3(.0, -.314, .635), .136, .068, EGG, FACE)
	drum(Vector3(.0, -.314, .835), .129, .049, BOLT, FACE)
	drum(Vector3(.0, -.314, .869), .081, .053, COAL, FACE)
	box(Vector3(.0, .194, .081), Vector3(.625, .068, .489), ASH, .037)
	studs(Vector3(0., -.004, .527), Vector2(.266, .121), BOLT, .015)
	box(Vector3(0., -.099, -.492), Vector3(.638, .831, .547), COAL, .063)
	box(Vector3(0., -.078, -.504), Vector3(.725, .777, .516), EGG, .061)
	box(Vector3(.0, -.11, -.781), Vector3(.466, .424, .078), ASH, .032)
	for i: int in 3:
		box(Vector3(.0, .0 - i * .111, -.825), Vector3(.361, .041, .04), COAL, .011)
	for side: int in [-1, 1]:
		drum(Vector3(.358 * side, .0, .037), .157, .143, RUBBER, AXLE)
		drum(Vector3(.428 * side, .0, .037), .126, .065, SAFETY, AXLE)
		drum(Vector3(.469 * side, .0, .037), .064, .035, COAL, AXLE)
		for h: int in [-1, 1]:
			drum(Vector3(.369 * side, h * .276 - .064, -.49), .052, .046, ASH, AXLE)
	box(Vector3(0., .323, -.467), Vector3(.332, .113, .154), COAL, .016)
	drum(Vector3(-.12, .299, .09), .068, .116, RUBBER)
	drum(Vector3(-.12, .532, .09), .026, .472, COAL)
	drum(Vector3(-.12, .804, .09), .076, .164, COAL)
	drum(Vector3(-.12, .817, .09), .081, .075, SAFETY)
	return finish()


func thigh() -> Mesh:
	drum(Vector3.ZERO, .142, .25, RUBBER, AXLE)
	drum(Vector3(0., -.383, .0), .078, .758, ASH)
	box(Vector3(0., -.444, .0), Vector3(.154, .478, .203), SAFETY, .037)
	drum(Vector3(0., -.711, .0), .163, .192, COAL, AXLE)
	drum(Vector3(0., -.711, .0), .116, .245, ASH, AXLE)
	drum(Vector3(0., -.711, .0), .063, .269, NAVY, AXLE)
	return finish()


func shin() -> Mesh:
	drum(Vector3(0., -.334, .0), .078, .638, COAL)
	box(Vector3(.0, -.287, .014), Vector3(.196, .423, .271), DEEP, .051)
	box(Vector3(.0, -.289, .159), Vector3(.115, .294, .046), NAVY, .023)
	drum(Vector3(.0, -.481, .0), .102, .089, SAFETY)
	drum(Vector3(.0, -.663, .0), .124, .254, COAL, AXLE)
	drum(Vector3(.0, -.663, .0), .068, .279, LEMON, AXLE)
	return finish()


func shoe() -> Mesh:
	box(Vector3(0., -.134, .064), Vector3(.364, .116, .57), COAL, .083)
	box(Vector3(0., -.064, .15), Vector3(.32, .204, .433), NAVY, .044)
	box(Vector3(0., -.035, .297), Vector3(.308, .144, .139), ASH, .04)
	box(Vector3(0., .0, -.141), Vector3(.317, .223, .233), RUBBER, .048)
	drum(Vector3(0., -.181, .057), .256, .032, SAFETY)
	return finish()
