extends "res://dev/field/exit/anatomy.gd"
## Expressive adult masks for the three competing clubs.


func head(style: int) -> Mesh:
	var complexion: Color = SKIN[style]
	cut(
		[
			Vector4(.005, .047, .061, .071),
			Vector4(.046, .098, .107, .041),
			Vector4(.123, .127, .148, .002),
			Vector4(.192, .135, .156, .003),
			Vector4(.267, .114, .139, -.004),
			Vector4(.297, .072, .077, -.003)
		],
		complexion,
		16
	)
	oval(Vector3(0, .222, -.023), Vector3(.142, .116, .157), BOOT, 14)
	oval(Vector3(0, .12, .143), Vector3(.032, .039, .037), complexion.lightened(.07), 10)
	for side: int in [-1, 1]:
		var ear := Vector3(.126 * side, .125, -.018)
		oval(ear, Vector3(.028, .046, .039), complexion, 8)
		coat(Finish.CHROME)
		oval(ear + Vector3(.008 * side, -.053, 0), Vector3(.014, .023, .013), GOLD, 7)
		coat(Finish.PAINT)
	_expression(style)
	if style == 0:
		_crest()
	elif style == 1:
		_bird()
	else:
		_tophat()
	return finish()


func _expression(style: int) -> void:
	if style != 1:
		var stash: Color = Color("7a422d") if style == 2 else BOOT
		oval(Vector3(0, .037, .081), Vector3(.102, .081, .081), stash, 12)
		for hand: int in [-1, 1]:
			var jaw := Vector3(.085 * hand, .077, .079)
			thread(jaw - jaw * .34, jaw + Vector3(hand * .016, .046, .006), .033, stash)
			thread(Vector3(0, .103, .155), Vector3(.087 * hand, .078, .147), .026, stash)
	oval(Vector3(0, .057, .159), Vector3(.056, .041, .018), DARK, 11)
	oval(Vector3(0, .073, .169), Vector3(.046, .016, .009), Color("fff2db"), 10)
	oval(Vector3(0, .036, .169), Vector3(.034, .011, .008), TIE, 8)
	for hand: int in [-1, 1]:
		var p := Vector3(.057 * hand, .17, .137)
		var tilt := Basis(Vector3.BACK, hand * .22)
		if style == 0:
			_shades(p, hand, tilt)
		else:
			oval(p, Vector3(.048, .038, .03), Color("ffecca"), 9, tilt)
			oval(p + Vector3(0, -.003, .026), Vector3(.02, .022, .012), BOOT, 8)
			oval(p + Vector3(.006, .006, .034), Vector3(.007, .009, .006), Color.WHITE, 6)
			thread(
				p + Vector3(-.04 * hand, .047, .006), p + Vector3(.042 * hand, .041, 0), .014, BOOT
			)


func _shades(p: Vector3, side: int, tilt: Basis) -> void:
	coat(Finish.GLASS)
	oval(p, Vector3(.079, .045, .045), DARK, 10, tilt)
	thread(p, Vector3(side * .132, .173, -.027), .009, BOOT)
	coat(Finish.SIGNAL)
	thread(p + Vector3(.047 * side, .012, .034), p + Vector3(-.041 * side, -.005, .044), .011, ACID)
	coat(Finish.PAINT)


func _crest() -> void:
	for j: int in range(-4, 4):
		var a: float = j * .277
		var root := Vector3(0, .136, 0)
		var shape := Basis(Vector3.RIGHT, a)
		var tip := Vector3(.032 * sin(j * 27.13), .427 + .061 * cos(a + .63), -.086)
		var feat: Color = PINK if j % 3 else Color("ad0e56")
		thread(root + shape.y * .133, root + shape * tip, .046, feat, 9)
		thread(root + shape.y * .207, root + shape * tip, .019, Color("ff826e"), 8)


func _bird() -> void:
	oval(Vector3(0, .245, -.031), Vector3(.168, .106, .181), PINK, 14)
	var tip := Vector3(0, .182, .371)
	var top := Vector3(0, .263, .173)
	oval(top, Vector3(.125, .057, .098), GOLD, 11)
	thread(top, tip, .075, GOLD, 10)
	thread(top - Vector3.UP * .021, tip - Vector3.UP * .023, .049, Color("d76622"), 10)
	for hand: int in [-1, 1]:
		var p := Vector3(.074 * hand, .318, .142)
		oval(p, Vector3(.071, .077, .056), Color("fff2dd"), 10)
		oval(p + Vector3(.027 * hand, 0, .044), Vector3(.036, .039, .021), DARK, 9)
		oval(p + Vector3(.032 * hand, .018, .061), Vector3.ONE * .011, Color.WHITE, 6)
		quill(Vector3(.092 * hand, .293, -.052), Vector3(.139 * hand, .184, -.067), .049, PINK)
	quill(Vector3(0, .318, 0), Vector3(0, .194, -.042), .044, PINK)


func _tophat() -> void:
	coat(Finish.FELT)
	oval(Vector3(0, .285, 0), Vector3(.223, .023, .203), BOOT, 16)
	cut(
		[
			Vector4(.277, .142, .166, 0),
			Vector4(.438, .139, .161, 0),
			Vector4(.503, .166, .182, 0),
			Vector4(.526, .159, .178, 0),
			Vector4(.531, .002, .003, 0)
		],
		INK,
		16
	)
	oval_band(.328, Vector2(.147, .173), .066, TIE)
	coat(Finish.CHROME)
	thread(Vector3(.118, .299, .127), Vector3(.114, .415, .121), .013, GOLD)
	oval(Vector3(.114, .398, .12), Vector3(.025, .034, .022), GOLD, 8)
