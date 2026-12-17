extends "res://dev/field/exit/anatomy.gd"
## Parade gear, including safety padding and two layers of dyed quills.


func harness(style: int) -> void:
	for hand: int in [-1, 1]:
		var shoulder := Vector3(.144 * hand, .432, .127)
		var clip := Vector3(.061 * hand, .131, .126)
		var buckle := Vector3(.086 * hand, .262, .146)
		var line := PackedVector3Array([clip, buckle, shoulder])
		coat(Finish.LEATHER)
		pipe(line, .019, BOOT)
		coat(Finish.CHROME)
		oval(buckle, Vector3(.034, .048, .021), GOLD if style else STEEL, 9)
		var seam := Vector3(.147 * hand, .359, .131)
		thread(shoulder, seam, .012, IRON)
		for j: int in 3:
			var p := Vector3(.162 * hand, .328 - j * .037, .103)
			oval(p, Vector3(.023, .011, .021), GOLD if style else STEEL, 7)
		coat(Finish.LEATHER)
		var belt := Vector3(.126 * hand, .087, .108)
		oval(belt, Vector3(.052, .047, .046), BOOT, 7)
		coat(Finish.CHROME)
		oval(belt + Vector3.BACK * .041, Vector3(.017, .016, .009), GOLD, 6)
	coat(Finish.PAINT)


func wings() -> void:
	var pack := Vector3(0, .253, -.124)
	oval(pack, Vector3(.157, .196, .072), Color("681431"), 9)
	for j: int in range(-5, 6):
		var a: float = j * .236
		var point := Vector3(sin(a), cos(a), -.193) * (.816 - .126 * absf(a))
		var trim := Color("bd1543") if j % 2 else Color("e75718")
		_surface.set_uv2(Vector2(15., j))
		quill(pack, point, .071, PINK if j % 3 else trim)
		var p2 := Vector3(sin(a), cos(a), -.443) * .483
		quill(pack, p2, .059, GOLD if j % 2 else trim)
	coat(Finish.CHROME)
	oval_band(.467, Vector2(.137, .124), .042, GOLD)
	for j: int in 7:
		var theta: float = (j - 3.) * .312
		var p := Vector3(sin(theta) * .14, .453, cos(theta) * .132)
		oval(p, Vector3(.018, .021, .017), GOLD, 7)


func kneepad(style: int) -> void:
	coat(Finish.LEATHER)
	oval_band(-.386, Vector2(.091, .091), .051, BOOT)
	oval(Vector3(0, -.409, .069), Vector3(.079, .093, .047), BOOT, 9)
	coat(Finish.ENAMEL)
	oval(Vector3(0, -.412, .097), Vector3(.061, .074, .028), INK, 9)
	coat(Finish.CHROME)
	for side: int in [-1, 1]:
		var p := Vector3(side * .052, -.398, .108)
		oval(p, Vector3(.009, .011, .009), GOLD if style == 1 else STEEL, 6)


func wristband(style: int) -> void:
	coat(Finish.LEATHER)
	oval_band(-.243, Vector2(.072, .071), .067, BOOT)
	for j: int in 2:
		coat(Finish.CHROME)
		oval_band(-.226 - j * .034, Vector2(.073, .073), .013, GOLD if style == 1 else STEEL)
	var patch := Vector3(0, -.327, -.018)
	coat(Finish.LEATHER)
	oval(patch, Vector3(.066, .082, .041), BOOT, 9)
	coat(Finish.PAINT)
	for i: int in 3:
		oval(patch + Vector3((i - 1) * .026, -.036, -.032), Vector3(.009, .019, .009), STEEL, 6)
