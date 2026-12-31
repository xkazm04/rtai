extends GutTest
## n45 tool-truth: the kill lab fires the gun it was launched with although the weapon wheel starts
## with bare hands, and says so when it knows no such gun.

const TICKS: int = 420

var _actions: Array[StringName]


func before_all() -> void:
	_actions = InputMap.get_actions()


func after_all() -> void:
	for id: StringName in InputMap.get_actions():
		if not _actions.has(id):
			InputMap.erase_action(id)


## The kill lab as `--sig-lab --sig-gun=<gun>` opens it, after TICKS: [shots, dead guards].
func _lab(gun: StringName, drawn: bool) -> Vector2i:
	var s: ArenaSession = ArenaSession.open(Events, Data, 22)
	var hook: BrutalityHook = null
	for h: ArenaHook in s.stage.hooks:
		hook = h as BrutalityHook if h is BrutalityHook else hook
	hook.arm(s.stage, s.world.context(), gun)
	hook._gun = gun if drawn else &""
	hook.open_lab(s.stage, gun)
	for tick: int in TICKS:
		s.step()
	var out: Vector2i = Vector2i(hook._lab.shots, hook.kills.consumed.size())
	s.close()
	return out


func test_the_lab_fires_the_gun_the_wheel_put_away() -> void:
	assert_eq(_lab(&"electro_gun", false), Vector2i.ZERO, "the fault: the wheel's bare hands")
	var fired: Vector2i = _lab(&"electro_gun", true)
	assert_gt(fired.x, 0, "shots")
	assert_gt(fired.y, 0, "signature deaths")


func test_an_unknown_gun_is_named_and_a_blade_is_not() -> void:
	var table: SignatureKillTable = SignatureKillTable.load_table()
	assert_true(KillLabTurn.is_unknown(table, "mini_nuke_launcher"))
	for id: String in ["", "katana", "plasma_sword", "claw_shock"]:
		assert_false(KillLabTurn.is_unknown(table, id), id)
