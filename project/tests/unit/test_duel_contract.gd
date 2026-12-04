extends GutTest


func test_no_flag_means_no_duel() -> void:
	assert_null(Duel.make(false, false))
	assert_null(Duel.from_flags(), "both experiments start off")


func test_each_flag_brings_only_its_own_part() -> void:
	var d: Duel = Duel.make(true, false)
	assert_not_null(d.stance)
	assert_null(d.clock)


func test_the_flag_rows_read_on_only_when_asked() -> void:
	for flag: String in ["--stance", "--overclock", "--boss-pools", "--acid-look"]:
		assert_false(FlagRegistry.shared().on(flag, false, ""), "%s is off by default" % flag)
		assert_true(FlagRegistry.shared().on(flag, true, "on"), "%s=on" % flag)
		assert_false(FlagRegistry.shared().on(flag, true, "off"), "%s=off" % flag)


func test_stance_breaks_once_then_comes_back_full() -> void:
	var book: StanceBook = StanceBook.new()
	book.enrol(7, 10.0, 3, 0.0)
	assert_false(book.hit(7, 4.0))
	assert_almost_eq(book.share(7), 0.6, 0.0001)
	assert_true(book.hit(7, 6.0), "the breaking hit")
	assert_false(book.hit(7, 6.0), "already broken")
	book.step()
	book.step()
	assert_true(book.broken(7))
	book.step()
	assert_false(book.broken(7))
	assert_almost_eq(book.share(7), 1.0, 0.0001)


func test_stance_refills_while_standing() -> void:
	var book: StanceBook = StanceBook.new()
	book.enrol(7, 10.0, 3, 1.0)
	assert_false(book.hit(7, 5.0))
	book.step()
	assert_almost_eq(book.share(7), 0.6, 0.0001)


func test_an_unknown_fighter_has_no_stance() -> void:
	var book: StanceBook = StanceBook.new()
	assert_false(book.hit(9, 5.0))
	assert_false(book.broken(9))
	assert_eq(book.share(9), 1.0)
