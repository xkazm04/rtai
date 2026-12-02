extends GutTest
## UX-15 fit check: every menu page (pause, confirm, results, each options tab) lies inside the
## viewport at the Deck (1280x800), Switch handheld (1280x720), 1080p and 21:9 (2560x1080), and
## again under pseudo-localisation (LOC-05: +40 % text, accents) at the Deck size. A control's
## global rect outside the viewport is a clipped page.

const SIZES: Array[Vector2i] = [
	Vector2i(1280, 800), Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1080)
]


func _pages() -> Array[MenuPage]:
	var store: SettingsStore = SettingsStore.open("", "")
	var out: Array[MenuPage] = [PausePage.new("Back to the test menu"), ConfirmPage.new("Quit?")]
	var result: Dictionary = {
		"seed": 1,
		"wave_reached": 5,
		"death": {"wave": 5, "by": "war_cannon"},
		"picks": [{"taken": "ghost_tonnage"}, {"taken": "weapon_chainsaw"}],
		"waves": [{"seconds": 21.0}, {"seconds": 14.0}, {"seconds": 18.0}],
	}
	out.append(ResultsPage.new(result, "Survival"))
	for t: int in store.keys.tabs.size():
		var o: OptionsPage = OptionsPage.new(store)
		o.show_tab(t)
		out.append(o)
	return out


## Off-screen controls of `page` shown in a viewport of `size` ("" lines; [] = it fits).
func _offscreen(size: Vector2i, page: MenuPage) -> Array[String]:
	var vp: SubViewport = SubViewport.new()
	vp.size = size
	add_child_autofree(vp)
	var stack: MenuStack = MenuStack.new()
	vp.add_child(stack)
	stack.push(page)
	await wait_process_frames(2)
	var bounds: Rect2 = Rect2(Vector2.ZERO, Vector2(size))
	var out: Array[String] = []
	for c: Node in page.find_children("*", "Control", true, false):
		var ctl: Control = c
		if ctl.is_visible_in_tree() and not _inside(ctl, bounds, page):
			out.append("%s %s at %s" % [page.page_id, ctl.get_class(), ctl.get_global_rect()])
	return out


## Inside the viewport, or inside a scroll container's own clip (the scroll follows the focus).
func _inside(ctl: Control, bounds: Rect2, page: MenuPage) -> bool:
	var r: Rect2 = ctl.get_global_rect().grow(-0.5)
	if bounds.encloses(r):
		return true
	var p: Node = ctl.get_parent()
	while p != null and p != page:
		if p is ScrollContainer:
			return bounds.encloses((p as Control).get_global_rect().grow(-0.5))
		p = p.get_parent()
	return false


func test_pages_fit_at_four_sizes() -> void:
	var problems: Array[String] = []
	for size: Vector2i in SIZES:
		for page: MenuPage in _pages():
			problems.append_array(await _offscreen(size, page))
	assert_eq(problems, [] as Array[String])


func test_pages_fit_under_pseudo_localisation() -> void:
	ProjectSettings.set_setting("internationalization/pseudolocalization/expansion_ratio", 0.4)
	ProjectSettings.set_setting("internationalization/pseudolocalization/double_vowels", true)
	ProjectSettings.set_setting("internationalization/pseudolocalization/skip_placeholders", true)
	TranslationServer.pseudolocalization_enabled = true
	var problems: Array[String] = []
	for page: MenuPage in _pages():
		problems.append_array(await _offscreen(SIZES[0], page))
	TranslationServer.pseudolocalization_enabled = false
	assert_eq(problems, [] as Array[String])


func test_a_planted_overflow_is_reported() -> void:
	var page: MenuPage = MenuPage.new(&"planted")
	var wide: Label = UiTheme.label("x")
	wide.custom_minimum_size = Vector2(3000, 40)
	page.column.add_child(wide)
	var problems: Array[String] = await _offscreen(SIZES[0], page)
	assert_gt(problems.size(), 0, "a 3000 px row overflows 1280 px")
