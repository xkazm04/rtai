extends GutTest
## n45 first-word: no page of the game shows the program's own words. The first page is built the
## way a fresh engine builds it (no gameplay action in the InputMap, then LaunchArgs' own _ready),
## every menu page is read, and every key the code puts together from a table's id has its text.

const RAW: String = "!!|[A-Z0-9]__[A-Z0-9]|\\{[a-z_0-9]+\\}|\\[(?!mouse\\])[a-z][a-z_0-9]*\\]"
const RESULT: Dictionary = {
	"seed": 1,
	"wave_reached": 5,
	"death": {"wave": 5, "by": "riot_cop"},
	"picks": [{"taken": "ghost_tonnage"}, {"taken": "weapon_chainsaw"}],
	"waves": [{"seconds": 21.0}, {"seconds": 14.0}],
}

var _raw: RegEx = RegEx.create_from_string(RAW)


func after_each() -> void:
	SettingsStore.shared().override(&"ux_title", false)
	_no_keys()  # as every test starts (gut_pre_run.gd)


func _no_keys() -> void:
	for row: Dictionary in PlayerActions.shipped().rows:
		var id: StringName = StringName(str(row["id"]))
		if InputMap.has_action(id):
			InputMap.erase_action(id)


## The InputMap as a fresh engine has it, then the boot autoload once more.
func _boot() -> void:
	_no_keys()
	assert_false(InputMap.has_action(&"melee"), "a fresh engine has no gameplay action")
	var script: GDScript = load("res://boot/launch_args.gd")
	var boot: Node = script.new()
	add_child_autofree(boot)


## Each text under `root`, with the ones a player could not read reported by `where`.
func _read(root: Node, where: String) -> int:
	var seen: int = 0
	for n: Node in root.find_children("*", "Control", true, false):
		var text: String = ""
		if n is RichTextLabel:
			text = (n as RichTextLabel).get_parsed_text()
		elif n is Label or n is Button:
			text = str(n.get(&"text"))
			if n is Button:  # a label may wait for its text (the Controls tab's prompt)
				assert_ne(text, "", "%s: %s says nothing" % [where, n.get_path()])
		if text != "":
			seen += 1
			assert_null(_raw.search(text), '%s: a raw word in "%s"' % [where, text])
	return seen


func test_the_first_page_names_the_keys_in_a_fresh_engine() -> void:
	for painted: bool in [false, true]:
		_boot()
		SettingsStore.shared().override(&"ux_title", painted)
		var card: Quest1Card = add_child_autofree(Quest1Card.new())
		card.show_title(true)
		assert_gt(_read(card, "the title, painted %s" % painted), 3)
		assert_string_contains(card.controls_text(), "[F]: quick claw")


func test_no_menu_page_shows_a_raw_word() -> void:
	_boot()
	var pages: Dictionary[String, MenuPage] = {
		"pause": PausePage.new(Loc.t(&"MENU__BACK_TO_TEST_MENU")),
		"confirm": ConfirmPage.new(Loc.t(&"MENU__LEAVE_ASK")),
		"results": ResultsPage.new(RESULT, Loc.t(&"MENU__MODE_SURVIVAL")),
		"title": TitlePage.new({"quest": "collect-call", "beat": "b3-toner-room"}, true),
	}
	var tabs: Array[String] = SettingsKeys.shipped().tabs
	for i: int in tabs.size():
		var options: OptionsPage = OptionsPage.new(SettingsStore.shared())
		options.show_tab(i)
		pages["options " + tabs[i]] = options
	for where: String in pages:
		add_child_autofree(pages[where])
		assert_gt(_read(pages[where], where), 1)


func test_every_foe_of_the_range_has_its_name() -> void:
	var kinds: Array[StringName] = EnemyRoster.shipped(EnemyRoster.TABLE, true).archetypes.keys()
	assert_gt(kinds.size(), 12)
	for kind: StringName in kinds:
		assert_ne(Loc.lookup(RangeRead.kind_key(kind)), "", "%s has a name" % kind)


func test_the_street_cards_have_their_words() -> void:
	var routes: Dictionary = _table("gauntlet_routes")
	var keys: Array[String] = []
	for row: Dictionary in routes["crowds"]:
		keys.append("ROUTE__CROWD__%s" % row["id"])
	for row: Dictionary in routes["rewards"]:
		keys.append("ROUTE__PAY__%s" % row["id"])
	for row: Dictionary in routes["goals"]:
		for part: String in ["GOAL", "ASK", "HUD"]:
			keys.append("ROUTE__%s__%s" % [part, row["id"]])
	for row: Dictionary in _table("gauntlet_bonuses")["rows"]:
		keys.append("GAUNTLET__%s__%s" % [row["kind"], row["ref"]])
	for row: Dictionary in _table("input_actions")["rows"]:
		keys.append("ACTION__%s" % row["id"])
	assert_gt(keys.size(), 60)
	for key: String in keys:
		assert_ne(Loc.lookup(StringName(key.to_upper())), "", "%s has its text" % key)


func _table(id: String) -> Dictionary:
	var path: String = "res://data/tables/%s.json" % id
	return JSON.parse_string(FileAccess.get_file_as_string(path))
