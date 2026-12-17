extends "res://dev/field/exit/anatomy.gd"
## Faces in the grandstand are small in the chase view. Broad shapes and
## off-centre hats distinguish the brass band, club regulars and deckhands.
const HAIR: Array[Color] = [
	Color("41271f"),
	Color("d4b28b"),
	Color("542044"),
	Color("27212d"),
	Color("4c2117"),
	Color("371b29"),
	Color("401522"),
	Color("7a3215")
]
const WHITE := Color("ddd2ba")
const LENS := Color("071727")
const TICKET := Color("eab740")


func portrait(style: int, tone: Color, face: Color) -> void:
	var head := Vector3(0, 1.594, .078)
	var thick: float = .136 if style % 3 == 0 else .119
	oval(head, Vector3(thick, .183, .143), face, 8)
	oval(head + Vector3(.0, -.074, .042), Vector3(thick * .94, .104, .108), face, 7)
	oval(head + Vector3(0, .084, -.027), Vector3(.142, .134, .161), HAIR[style], 8)
	oval(head + Vector3(.0, -.003, .139), Vector3(.034, .042, .044), face, 6)
	oval(head + Vector3(.0, -.062, .148), Vector3(.043, .027, .014), DARK, 5)
	if style in [0, 2, 4, 6]:
		oval(head + Vector3(.0, -.055, .158), Vector3(.038, .009, .009), WHITE, 5)
	if style in [3, 7]:
		oval(head + Vector3(.0, -.107, .097), Vector3(.123, .101, .091), HAIR[style], 7)
		for side: int in [-1, 1]:
			var jaw := head + Vector3(side * .121, -.059, .047)
			oval(jaw, Vector3(.028, .089, .057), HAIR[style], 5)
	if style in [1, 4]:
		for side: int in [-1, 1]:
			var lip := head + Vector3(side * .044, -.047, .149)
			oval(lip, Vector3(.061, .026, .02), HAIR[style], 6, Basis(Vector3.BACK, -side * .37))
	_eyes(style, head, face)
	_headwear(style, tone)
	_collars(style, tone)


func _eyes(style: int, head: Vector3, face: Color) -> void:
	for side: int in [-1, 1]:
		var p := head + Vector3(side * .056, .03, .127)
		var rot := Basis(Vector3.UP, side * .341)
		var ear := head + Vector3(side * .127, 0, .0)
		oval(ear, Vector3(.031, .059, .047), face, 5)
		if style in [0, 3, 6]:
			coat(Finish.GLASS)
			var lens := Vector3(.071, .047, .029)
			oval(p, lens, LENS, 6, rot)
			coat(Finish.PAINT)
			continue
		oval(p, Vector3(.031, .027, .013), WHITE, 5, rot)
		oval(p + Vector3(.0, .0, .013), Vector3(.016, .017, .007), BOOT, 5, rot)
		oval(p + Vector3(.0, .041, -.013), Vector3(.046, .014, .017), HAIR[style], 5, rot)
		if style in [2, 5]:
			coat(Finish.CHROME)
			oval(ear + Vector3(0, -.072, .013), Vector3(.027, .039, .028), TICKET, 5)
			coat(Finish.PAINT)


func _headwear(style: int, tone: Color) -> void:
	var p := Vector3(0, 1.744, .054)
	var cap: Color = tone.lightened(.154)
	match style:
		0, 3:
			oval(p, Vector3(.161, .107, .166), cap, 7)
			oval(p + Vector3(0, -.041, .146), Vector3(.144, .019, .132), cap, 7)
			if not style:
				oval(p + Vector3(.0, .047, .147), Vector3(.037, .037, .023), TICKET, 5)
		1, 4:
			oval(p, Vector3(.214, .027, .213), DARK, 8)
			thread(p, p + Vector3(.0, .202, -.027), .15, tone, 7)
			oval(p + Vector3.UP * .039, Vector3(.152, .028, .141), TICKET, 7)
			if style == 1:
				quill(p, Vector3(.171, .292, .0), .071, GOLD)
		2:
			oval(p, Vector3(.166, .151, .184), HAIR[style], 8)
			for side: int in [-1, 1]:
				oval(p + Vector3(.126 * side, .043, -.043), Vector3.ONE * .117, HAIR[style], 6)
			quill(p, Vector3(.123, .245, -.044), .069, PINK)
		5:
			oval(p + Vector3(0, .121, -.083), Vector3(.114, .1, .109), HAIR[style], 6)
			thread(p, p + Vector3(0, -.511, -.247), .094, HAIR[style], 6)
		6:
			for i: int in 5:
				quill(p, Vector3(.0, .276 - absf(i - 2) * .048, .13 - i * .056), .067, PINK)
		7:
			oval(p, Vector3(.18, .113, .168), Color("62205e"), 7)
			oval(p + Vector3.UP * .103, Vector3.ONE * .073, WHITE, 6)


func _collars(style: int, tone: Color) -> void:
	var collar := Vector3(0, 1.417, .075)
	if style % 3 == 0:
		oval(collar, Vector3(.181, .064, .149), TIE, 7)
		pipe(
			[
				collar + Vector3(.047, .0, .136),
				Vector3(.089, 1.268, .216),
				Vector3(.081, 1.09, .206)
			],
			.048,
			TIE
		)
		return
	if style in [1, 4]:
		for side: int in [-1, 1]:
			var tip := Vector3(side * .131, 1.364, .164)
			pipe([tip, Vector3(side * .051, 1.244, .226), Vector3(.0, 1.09, .193)], .036, WHITE, 5)
		oval(Vector3(.0, 1.333, .219), Vector3(.094, .046, .039), TIE, 6)
		return
	oval(collar, Vector3(.17, .032, .141), tone.lightened(.43), 7)
	coat(Finish.CHROME)
	oval(Vector3(.0, 1.161, .2), Vector3(.051, .062, .032), TICKET, 6)
	coat(Finish.PAINT)
