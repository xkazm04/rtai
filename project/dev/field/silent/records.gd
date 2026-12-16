extends SilentArt06
## A ledger reader, rubber sorting belts and a suspended filing capsule.


func kiosk(size: Vector2) -> Mesh:
	var w: float = size.x
	box(Vector3(.0, .746, .0), Vector3(w, 1.493, size.y), ASH, .156)
	box(Vector3(.0, .67, .0), Vector3(w + .054, 1.123, size.y + .046), SKY, .125)
	box(Vector3(.0, 1.489, .0), Vector3(w + .108, .162, size.y + .096), EGG, .074)
	box(Vector3(.0, .948, size.y * .51), Vector3(1.474, .241, .138), COAL, .061)
	box(Vector3(.0, .973, size.y * .573), Vector3(1.112, .047, .061), AQUA, .026)
	for i: int in [-1, 1]:
		var p := Vector3(.98 * i, .847, size.y * .508)
		box(p, Vector3(.389, 1.167, .116), HULL, .036)
		studs(p + Vector3(.0, .0, .062), Vector2(.095, .445), NAVY, .034)
	_screen(Vector3(0., 2.026, -.074))
	return finish()


func _screen(q: Vector3) -> void:
	drum(q - Vector3.UP * .416, .156, .396, COAL)
	box(q, Vector3(1.756, .982, .384), NAVY, .131)
	box(q + Vector3(0., .0, .065), Vector3(1.644, .836, .317), HULL, .082)
	box(q + Vector3(0., .0, .231), Vector3(1.43, .687, .135), COAL, .046)
	for i: int in [-1, 0, 1]:
		var width: float = .62 - i * .074
		box(q + Vector3(-.557 + width * .5, .144 * i, .318), Vector3(width, .042, .034), AQUA, .013)
		box(q + Vector3(.501, .122 * i, .318), Vector3(.089, .078, .034), GLASS, .009)
	box(q + Vector3(0., -.427, .446), Vector3(1.254, .075, .384), ASH, .017)
	for i: int in range(-3, 4):
		var key := Vector3(.154 * i, -.37, .455)
		box(q + key, Vector3(.136, .071, .173), BOLT if i < 3 else SAFETY, .008)


func conveyor(size: Vector2) -> Mesh:
	var w: float = size.x
	box(Vector3(0., .478, .0), Vector3(w, .957, size.y), NAVY, .1)
	var n: int = floori(w / .442)
	for i: int in n:
		var x: float = (i - (n - 1) * .5) * .443
		drum(Vector3(x, 1.019, .0), .205, size.y - .071, ASH, FACE)
		drum(Vector3(x, 1.019, .0), .102, size.y + .12, COAL, FACE)
	for j: int in [-1, 1]:
		var p := Vector3(0., .768, size.y * .49 * j)
		box(p, Vector3(w + .094, .413, .18), SAFETY, .047)
		for i: int in range(-2, 3):
			var q := p + Vector3(w * .179 * i, -.249, .0)
			box(q, Vector3(.146, 1.047, .241), SKY, .041)
			drum(q + Vector3(0., .189, .0), .065, .255, HULL, FACE)
		stripe(p + Vector3(0., .0, .105 * j), 14, .484, .413)
	return finish()


func capsule() -> Mesh:
	box(Vector3(.0, .731, .0), Vector3(4.427, 1.51, 2.744), TANGERINE, .218)
	box(Vector3(.0, 1.756, .0), Vector3(3.803, 1.038, 2.31), EGG, .229)
	box(Vector3(.0, 1.863, .0), Vector3(3.896, .611, 2.398), GLASS, .246)
	box(Vector3(.0, 2.273, .0), Vector3(4.047, .216, 2.454), BONE, .115)
	for d: int in [-1, 1]:
		var p := Vector3(d * 1.862, 1.21, .0)
		box(p, Vector3(.313, 2.526, 2.813), ASH, .096)
		box(p + Vector3(0., .0, 1.452), Vector3(.151, .326, .153), AQUA, .043)
		drum(Vector3(d * 1.827, 7.15, .0), .054, 9.52, NAVY)
		drum(Vector3(d * 1.827, 2.53, .0), .179, .48, LEMON)
	box(Vector3(0., .779, 1.267), Vector3(2.462, 1.58, .309), NAVY, .087)
	for i: int in [-1, 1]:
		box(Vector3(i * .529, .781, 1.414), Vector3(1.009, 1.38, .081), SKY, .036)
		box(Vector3(i * .173, .804, 1.479), Vector3(.086, .608, .066), AQUA, .024)
	return finish()
