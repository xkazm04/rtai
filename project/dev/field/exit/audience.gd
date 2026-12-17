extends "res://dev/field/exit/anatomy.gd"
## Individual supporters along the rail. The silhouette is different
## even from behind. Each has a separate cheering rhythm in the shader.


func spectator(style: int) -> Mesh:
	var jackets: Array[Color] = [
		Color("651139"),
		Color("226171"),
		Color("615c78"),
		Color("253148"),
		Color("443147"),
		Color("93411b"),
		Color("ca993f"),
		Color("375052")
	]
	var tone: Color = jackets[style]
	var face: Color = SKIN[(style + 1) % 3]
	var posture: float = sin(style * 8.94)
	var width: float = .245 + posture * .046
	cut(
		[
			Vector4(.789, .196, .156, 0),
			Vector4(.882, .178, .149, 0),
			Vector4(1.262, width, .185, .023),
			Vector4(1.381, width, .126, .041),
			Vector4(1.469, .095, .113, .054)
		],
		tone,
		7
	)
	oval(Vector3(0, 1.569, .077), Vector3(.128, .188, .139), face, 7)
	oval(Vector3(0, 1.671, .044), Vector3(.14, .125, .163), BOOT, 7)
	oval(Vector3(0, 1.53, .218), Vector3(.036, .024, .016), BOOT, 6)
	_attire(style, tone)
	for side: int in [-1, 1]:
		var shoulder := Vector3((width - .019) * side, 1.309, .047)
		_cheer(shoulder, side, style, face)
		var pin := Vector3(.127 * side, .847, 0.)
		var knee := pin + Vector3(.014 * side, -.417, .061)
		var foot := pin + Vector3(.058 * side, -.818, posture * .147 * side)
		pipe([pin, knee, foot], .089, INK, 6)
		oval(foot + Vector3.BACK * .046, Vector3(.102, .102, .172), BOOT, 6)
	return finish()


func _attire(style: int, tone: Color) -> void:
	var crown := Vector3(0, 1.741, .054)
	var cap: Color = tone.lightened(.154)
	match style:
		0, 3:
			oval(crown, Vector3(.157, .107, .166), cap, 7)
			oval(crown + Vector3(0, -.041, .146), Vector3(.144, .019, .132), cap, 7)
		1, 4:
			oval(crown, Vector3(.216, .026, .186), INK, 8)
			thread(crown, crown + Vector3(0, .202, -.027), .15, tone, 7)
		2:
			oval(crown, Vector3(.167, .188, .195), BOOT, 8)
			quill(crown, Vector3(.123, .245, -.044), .069, PINK)
		5:
			oval(crown + Vector3(0, .114, -.106), Vector3(.114, .1, .109), BOOT, 6)
			thread(crown, crown + Vector3(0, -.511, -.247), .094, BOOT, 6)
		6:
			oval(crown, Vector3(.082, .181, .207), PINK, 7)
		7:
			oval(crown, Vector3(.18, .113, .168), Color("62205e"), 7)
	for side: int in [-1, 1]:
		oval(Vector3(side * .061, 1.612, .195), Vector3(.069, .038, .028), DARK, 5)
	if style % 3 == 0:
		oval(Vector3(0, 1.422, .089), Vector3(.179, .066, .148), TIE, 7)


func _cheer(p: Vector3, side: int, style: int, tone: Color) -> void:
	var swing: float = .37 + .38 * sin(style * 6.86 + side * 2.176)
	var theta: float = swing * 3.73
	var elbow := p + Vector3(side * .25, cos(theta) * .302, .137)
	var palm := elbow + Vector3(side * .144, cos(theta * .7) * .317, .217)
	pipe([p, elbow, palm], .067, tone, 6)
	thread(p, elbow, .089, tone, 6)
	oval(elbow, Vector3.ONE * .071, tone, 5)
	oval(palm, Vector3(.067, .093, .066), tone, 6)
	if side < 0:
		return
	if style in [0, 5]:
		coat(Finish.SIGNAL)
		thread(palm, palm + Vector3(.097, .365, -.081), .017, ACID if style else PINK, 5)
		coat(Finish.PAINT)
	if style in [3, 6]:
		var phone := palm + Vector3(-.043, .051, .035)
		box(phone, Vector3(.095, .174, .017), INK, .004)
		coat(Finish.SIGNAL)
		oval(phone + Vector3(0, .056, .013), Vector3(.014, .017, .007), ACID, 5)
		coat(Finish.PAINT)
