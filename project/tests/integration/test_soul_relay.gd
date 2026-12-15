extends GutTest
## Re-run the filmed input in a real street session and compare hashes at the
## contact, forecast, reserved wind-up, live queue and completed cut.

const Take = preload("res://dev/soul_relay/relay_take.gd")

var _actions: Array[StringName]


func before_all() -> void:
	_actions = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)
	LaunchArgs.parse()


func _street(mode: String, scenario: String, bend: bool) -> Array[String]:
	LaunchArgs.parse(["--n40=on", "--relay-n41=" + mode])
	var entry: Take = Take.new()
	entry._open(3, scenario)
	var s: GauntletSession = entry.session
	var chain: KerfChain = s.pilot.ghosts.deploy.dump.kerf.chain
	var hashes: Array[String] = []
	for _i: int in Take.CAST + 30:
		s.step()
		if s.stage.tick in [52, 150, 188, 200, 217]:
			hashes.append(s.world.loop().state_hash())
		if s.stage.tick == 150:
			_preview(s, mode == "on", bend)
	assert_eq(chain.bent_index > 0, bend)
	assert_eq(chain.cut_ticks.size(), 3 if bend else 2)
	entry._close()
	entry.free()
	return hashes


func _preview(s: GauntletSession, contact: bool, bend: bool) -> void:
	var before: String = s.world.loop().state_hash()
	var host: GhostDeployView = GhostDeployView.new()
	host.stage = s.stage
	add_child(host)
	var checked: bool = false
	for node: Node in host.get_children():
		var view: KerfChainView = node as KerfChainView
		if view != null:
			view._process(0.0)
			assert_eq(view.visible, contact)
			assert_eq(view._idle, bend)
			if bend and view._route != null:
				assert_eq(view._route.targets.size(), 2)
			checked = true
	assert_true(checked)
	host.free()
	assert_eq(s.world.loop().state_hash(), before)


func test_matching_input_matches_at_all_five_checkpoints_and_only_an_aimed_cast_bends() -> void:
	var aimed: Array[String] = _street("on", "aim", true)
	assert_eq(aimed, _street("on", "aim", true))
	var control: Array[String] = _street("off", "aim", false)
	assert_ne(aimed[0], control[0])
	assert_ne(aimed[-1], control[-1])
	@warning_ignore("return_value_discarded")
	_street("on", "short", false)
