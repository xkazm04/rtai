class_name OrderCards
extends RefCounted
## The car cards of this frame as drawn (n45 draw-order, dev): which part of a person's box the
## card's own pixels cover, read from the card atlas and the transforms VehicleCards has written.

const PX: float = SimConst.PX_PER_M
const COLS: int = 5
const ROWS: int = 9

var _cards: VehicleCards = null
var _tex: Texture2D = null
var _image: Image = null


func bind(cards: VehicleCards) -> void:
	_cards = cards
	var tex: Texture2D = VehicleCards.atlas()
	if tex == _tex or tex == null:
		return
	_tex = tex
	_image = tex.get_image()
	if _image.is_compressed() and _image.decompress() != OK:
		_image = null


func ready() -> bool:
	return _image != null


func count() -> int:
	return _cards._xfs.size()


## The ground point of card `k` (m).
func at(k: int) -> Vector2:
	return _cards._xfs[k].origin / PX


func art(k: int) -> int:
	return floori(_cards._cds[k].r / _cards.cols())


func under(k: int) -> bool:
	return _cards._below[k] == 1


## The share of `box` (world m) that card `k` paints, by a grid of points.
func share(k: int, box: Rect2) -> float:
	var back: Transform2D = _cards._xfs[k].affine_inverse()
	var hit: int = 0
	for y: int in ROWS:
		for x: int in COLS:
			var f: Vector2 = Vector2((x + 0.5) / COLS, (y + 0.5) / ROWS)
			hit += int(_solid(k, back * ((box.position + box.size * f) * PX)))
	return float(hit) / (COLS * ROWS)


func _solid(k: int, local: Vector2) -> bool:
	var uv: Vector2 = local + Vector2(0.5, 0.5)
	if uv.x < 0.0 or uv.y < 0.0 or uv.x >= 1.0 or uv.y >= 1.0:
		return false
	var data: Color = _cards._cds[k]
	if data.g > 0.5:
		uv.x = 1.0 - uv.x
	var cell: int = int(data.r)
	var side: float = VehicleViews.CELL_PX
	var px: Vector2 = Vector2(cell % _cards.cols(), floori(float(cell) / _cards.cols())) * side
	px += uv * side
	return _image.get_pixelv(Vector2i(px).min(_image.get_size() - Vector2i.ONE)).a > 0.5
