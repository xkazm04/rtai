extends "res://dev/field/exit/patron.gd"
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
	portrait(style, tone, face)
	for side: int in [-1, 1]:
		var shoulder := Vector3((width - .019) * side, 1.309, .047)
		_cheer(shoulder, side, style, face, tone)
		var pin := Vector3(.127 * side, .847, 0.)
		var knee := pin + Vector3(.014 * side, -.417, .061)
		var foot := pin + Vector3(.058 * side, -.818, posture * .147 * side)
		pipe([pin, knee, foot], .089, INK, 6)
		oval(foot + Vector3.BACK * .046, Vector3(.102, .102, .172), BOOT, 6)
	return finish()


func _cheer(p: Vector3, side: int, style: int, tone: Color, jacket: Color) -> void:
	var swing: float = .37 + .38 * sin(style * 6.86 + side * 2.176)
	var theta: float = swing * 3.73
	var elbow := p + Vector3(side * .25, cos(theta) * .302, .137)
	var palm := elbow + Vector3(side * .144, cos(theta * .7) * .317, .217)
	var sleeve: Color = jacket.lightened(.116) if style != 6 and style != 2 else tone
	pipe([p, elbow, palm], .061, tone, 6)
	thread(p, elbow, .092, sleeve, 6)
	thread(elbow, palm, .071, tone, 6)
	oval(p, Vector3.ONE * .098, sleeve, 6)
	oval(palm.lerp(elbow, .172), Vector3.ONE * .068, jacket, 6)
	oval(elbow, Vector3.ONE * .071, tone, 5)
	oval(palm, Vector3(.067, .093, .066), tone, 6)
	oval(palm + Vector3(-.052 * side, .016, .027), Vector3(.033, .039, .049), tone, 5)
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
