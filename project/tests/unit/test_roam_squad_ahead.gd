extends GutTest
## n45 riot-ready: the riot and SWAT officers' sheets are read one at a time from the wanted level
## on that sends them, so the first of them to come near finds them read.

const VIEW: String = "res://features/characters/art/view/p70/"
## Small sheets nothing else in this file touches.
const SMALL: PackedStringArray = [VIEW + "swat_head_card.png", VIEW + "thug_head_card.png"]

var _tex: Dictionary[String, Texture2D] = {}


func before_each() -> void:
	_tex = StreetStrips._tex.duplicate()


func after_each() -> void:
	TextureThreads.override = -1
	StreetStrips._tex = _tex


func _pocket(level: int) -> RoamPocket:
	var pocket: RoamPocket = RoamPocket.new()
	pocket.heat = CityHeat.new(null)
	pocket.heat.meter = HeatMeter.new(EventBus.new())
	pocket.heat.meter.set_level(level)
	return pocket


## A view with the fight's warm, which knows two small sheets as the riot officer's.
func _view() -> Node:
	var view: Node = add_child_autofree(Node.new())
	var warm: FightWarm = FightWarm.new()
	warm.name = "FightWarm"
	warm._lists[&"riot_cop"] = SMALL
	warm._lists[&"swat"] = PackedStringArray()
	view.add_child(warm)
	return view


func test_the_list_is_what_the_fight_would_ask_for() -> void:
	var warm: FightWarm = autofree(FightWarm.new())
	warm.view_art = "p70"
	var want: PackedStringArray = FightWarm.paths(&"riot_cop", "p70")
	want.append_array(FightWarm.paths(&"swat", "p70"))
	assert_gt(want.size(), 30)
	assert_eq(RoamSquadAhead.sheets(warm), want)
	assert_eq(RoamSquadAhead.sheets(null).size(), 0, "--warm-kills=off reads nothing ahead")


func test_nothing_is_read_below_the_squads_level_and_one_at_a_time_from_it() -> void:
	for path: String in SMALL:  # held here first, so no worker decodes under the headless renderer
		@warning_ignore("return_value_discarded")
		StreetStrips._tex.erase(path)
		assert_not_null(load(path))
	TextureThreads.override = 1
	var view: Node = _view()
	var pocket: RoamPocket = _pocket(RoamSquadAhead.SQUAD_LEVEL - 1)
	var ahead: RoamSquadAhead = RoamSquadAhead.attach(view, pocket)
	ahead._process(0.0)
	assert_false(StreetStrips.known(SMALL[0]), "no such crew yet")
	pocket.heat.meter.set_level(RoamSquadAhead.SQUAD_LEVEL)
	ahead._process(0.0)
	assert_true(StreetStrips.known(SMALL[0]))
	assert_false(StreetStrips.known(SMALL[1]), "one at a time")
	for k: int in 200:
		if ahead.is_processing():
			OS.delay_msec(1)
			ahead._process(0.0)
	assert_false(ahead.is_processing(), "done")
	for path: String in SMALL:
		assert_true(StreetStrips._tex.has(path), "kept: " + path)


func test_the_squads_level_is_the_one_the_crews_go_by() -> void:
	var looks: PackedFloat64Array = CityHeatTune.load_table().sim_tune
	var arts: Array[int] = []
	for k: int in 2:
		arts.append(int(looks[SimConst.PT_SQUAD_V0 + k]))
	arts.sort()
	assert_eq(arts, [RoamCops.RIOT_ART, RoamCops.SWAT_ART] as Array[int])


func test_headless_reads_nothing_ahead() -> void:
	var view: Node = add_child_autofree(Node.new())
	assert_null(RoamSquadAhead.attach(view, _pocket(3)))
