extends GutTest


func test_reply_wells_match_one_two_and_three_way_mouse_selection() -> void:
	var hud := ShiftHUD01.new()
	autofree(hud)
	hud.state = ShiftCase01.new()
	for page: ShiftCase01.Page in [
		ShiftCase01.Page.CLEARED, ShiftCase01.Page.FAVOR, ShiftCase01.Page.CHALLENGE
	]:
		hud.state.talk(page)
		for index: int in hud.state.choices():
			var box := hud.row_box(index)
			assert_eq(hud.option(box.get_center()), index)
			assert_eq(hud.option(box.position + Vector2(8, 8)), index)
			assert_eq(hud.option(box.end - Vector2(9, 9)), index)
			assert_eq(hud.option(box.get_center() + Vector2(0, 23)), -1)
			assert_gt(box.position.x, 751.)
			assert_gt(box.position.y, 594.)
			assert_lt(box.end.y, 767.)


func test_portrait_order_does_not_change_with_mode_or_leader() -> void:
	var hud := ShiftHUD01.new()
	autofree(hud)
	hud.state = ShiftCase01.new()
	for mode: ShiftCase01.Mode in [
		ShiftCase01.Mode.TALK, ShiftCase01.Mode.WALK, ShiftCase01.Mode.WORK
	]:
		hud.state.mode = mode
		for i: int in 3:
			hud.state.choose_leader(i)
			var card := hud.portrait_box(i)
			assert_eq(hud.member_at(card.get_center()), i)
			assert_eq(hud.member_at(card.position + Vector2(8, 16)), i)
			assert_eq(hud.member_at(card.end - Vector2(6, 6)), i)
			assert_eq(hud.member_at(card.end + Vector2(-4, 8)), -1)
			assert_lt(card.end.x, 108.)


func test_letterbox_and_pillarbox_recover_the_same_selection() -> void:
	var hud := ShiftHUD01.new()
	autofree(hud)
	hud.state = ShiftCase01.new()
	for canvas: Vector2 in [Vector2(1920, 1080), Vector2(800, 600), Vector2(960, 600)]:
		hud.size = canvas
		hud.sync()
		var unit := minf(canvas.x / 1280., canvas.y / 800.)
		var offset := (canvas - Vector2(1280, 800) * unit) * .5
		for i: int in 3:
			var reply := hud.row_box(i).get_center()
			var card := hud.portrait_box(i).get_center()
			assert_eq(hud.option(hud.local(reply * unit + offset)), i)
			assert_eq(hud.member_at(hud.local(card * unit + offset)), i)
