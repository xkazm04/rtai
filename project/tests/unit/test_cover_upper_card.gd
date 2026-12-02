extends GutTest
## 05 GA-09: the cover ink traces the drawn cell's alpha. Rivet's equipped sheets import as BC7,
## and `Image.get_region` refuses a compressed image, so the reader must decompress first.

const BC7_SHEET: String = "res://features/characters/art/view/p70/rivet_eq_pistol.png"


func _card(texture: Texture2D, hframes: int) -> Sprite2D:
	var card: Sprite2D = Sprite2D.new()
	card.texture = texture
	card.hframes = hframes
	card.centered = true
	add_child_autofree(card)
	return card


func _outline_points(lines: Array[PackedVector2Array]) -> int:
	var n: int = 0
	for line: PackedVector2Array in lines:
		n += line.size()
	return n


func test_the_shipped_sheet_is_bc7() -> void:
	var tex: Texture2D = load(BC7_SHEET)
	assert_true(tex.get_image().is_compressed(), "the equipped sheet this reader meets is BC7")


func test_a_bc7_cell_still_traces_an_outline() -> void:
	var tex: Texture2D = load(BC7_SHEET)
	var card: Sprite2D = _card(tex, 8)
	card.frame = 0
	var lines: Array[PackedVector2Array] = CoverUpperCard.outlines(card)
	assert_gt(lines.size(), 0, "a compressed cell gives a contour")
	assert_gt(_outline_points(lines), 8, "the contour is a figure, not a dot")


func test_a_lossless_cell_traces_the_same_as_before() -> void:
	var img: Image = Image.create_empty(40, 20, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(24, 4, 8, 12), Color.WHITE)
	var card: Sprite2D = _card(ImageTexture.create_from_image(img), 2)
	card.frame = 1
	var lines: Array[PackedVector2Array] = CoverUpperCard.outlines(card)
	assert_eq(lines.size(), 1, "one opaque block, one contour")
	var box: Rect2 = Rect2(lines[0][0], Vector2.ZERO)
	for p: Vector2 in lines[0]:
		box = box.expand(p)
	assert_almost_eq(box.size.x, 8.0, 1.01, "the block's width in cell space")
	assert_almost_eq(box.size.y, 12.0, 1.01, "the block's height in cell space")
