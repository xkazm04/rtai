extends GutTest
## n39 round 4: with --warm-kills on (the default) a strip's pixels are read back once and kept for
## the next outline on it; off, every outline reads them again. Same pixels either way.


func before_each() -> void:
	StripReadback.clear()


func after_each() -> void:
	StripReadback.clear()
	LaunchArgs.parse()


func _strip() -> ImageTexture:
	var img: Image = Image.create(8, 4, false, Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(1, 1, 3, 2), Color.WHITE)
	return ImageTexture.create_from_image(img)


func test_the_default_keeps_the_last_strip() -> void:
	LaunchArgs.parse([])
	var tex: ImageTexture = _strip()
	var first: Image = StripReadback.image(tex)
	assert_true(StripReadback.kept())
	assert_same(StripReadback.image(tex), first, "the second outline reads no pixels")
	assert_eq(first.get_pixel(2, 1), Color.WHITE)


func test_a_new_strip_replaces_the_kept_one() -> void:
	LaunchArgs.parse([])
	var a: ImageTexture = _strip()
	var b: ImageTexture = _strip()
	var first: Image = StripReadback.image(a)
	var other: Image = StripReadback.image(b)
	assert_ne(other, first)
	assert_same(StripReadback.image(b), other, "one image kept: the last strip read")


func test_warm_kills_off_reads_every_time() -> void:
	LaunchArgs.parse(["--warm-kills=off"])
	var tex: ImageTexture = _strip()
	var first: Image = StripReadback.image(tex)
	assert_false(StripReadback.kept())
	assert_eq(StripReadback.image(tex).get_pixel(2, 1), first.get_pixel(2, 1))
	assert_false(StripReadback.kept(), "the before: nothing kept, every outline reads back")
