extends "res://dev/field/exit/loft.gd"
## Emboss a closed, three-dimensional papier-mache mask. Its painted surface
## uses the frontal projection, so cheeks and brow stay registered on turns.
const LATITUDES := 96
const SEGMENTS := 144


func float_mask() -> Mesh:
	coat(Finish.PAINT)
	var rows: Array[PackedVector3Array] = []
	for j: int in LATITUDES + 1:
		var elevation: float = (float(j) / LATITUDES - .5) * 3.14
		var rim := PackedVector3Array()
		for i: int in SEGMENTS:
			var a: float = i * TAU / SEGMENTS
			var p := Vector3(sin(a) * cos(elevation), sin(elevation), cos(a) * cos(elevation))
			if p.z > .0:
				p.z += smoothstep(.0, .48, p.z) * _relief(p.x, p.y)
			@warning_ignore("return_value_discarded")
			rim.append(p)
		rows.append(rim)
	skin(rows, Color.WHITE, true)
	return finish()


func _relief(x: float, y: float) -> float:
	var cheek: float = absf(x)
	var n: float = _lobe(x - .037, y - .317, .164, .312) * .197
	n += _lobe(x - .064, y - .211, .104, .128) * .229
	n += _lobe(cheek - .203, y - .287, .108, .103) * .129
	var forehead: float = y - .587 + (cheek - .42) * (cheek - .42) * 1.206
	n += _lobe(cheek - .413, forehead, .299, .113) * .138
	n -= _lobe(cheek - .412, forehead + .063, .287, .038) * .097
	n += _lobe(cheek - .661, y - .259, .253, .186) * .174
	var lip: float = y - .026 - .181 * (cheek - .299) * (cheek - .299)
	n += _lobe(x, lip, .61, .063) * .123
	n += _lobe(cheek - .244, lip - .046, .127, .056) * .087
	var gum: float = y + .192 - .407 * x * x
	n += _lobe(x, gum, .582, .167) * (.085 + .031 * cos((x - .064) * 26.98))
	var grin: float = y + .449 - .786 * x * x
	n -= _lobe(x, grin, .551, .172) * .317
	n += _lobe(x, y + .698 - 1.339 * x * x, .466, .084) * .139
	return n


func _lobe(x: float, y: float, a: float, b: float) -> float:
	return exp(-x * x / (a * a) - y * y / (b * b))
