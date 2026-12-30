extends GutTest
## n45 blade-swing (`--blade-swing-n45`): the katana's cut drawn along the sim's sweep.

const DT: float = SimClock.TICK_DT
const KATANA: StringName = &"katana"
const CENTRE: Dictionary[String, float] = {"p70": 24.0, "p55": 40.0}  ## tools/art/rivet_cut.py
const HOLD: float = 0.5  ## Radians a drawn blade may lie off the sim's on a tick that cuts.

var _view_was: String


func before_each() -> void:
	_view_was = ViewMode.shared().id
	_view("p70")
	_flag("on")


func after_each() -> void:
	LaunchArgs.parse(PackedStringArray())
	ViewMode.select(_view_was)


func _flag(to: String) -> void:
	LaunchArgs.parse(PackedStringArray(["--blade-swing-n45=" + to]))


## The katana's hits as a normal launch plays them: the street's one cut and the boss chain.
func _hits() -> Array[MeleeHit]:
	var t: DataTable = DataTable.open(MeleeTable.WEAPONS, MeleeTable.WEAPONS_SCHEMA)
	var row: Dictionary = t.object(t.object(t.raw, "weapons"), "katana")
	var out: Array[MeleeHit] = [MeleeTable._read_hit(t, t.object(row, "swing"))]
	for raw: Dictionary in t.array(t.object(row, "duel"), "hits"):
		out.append(MeleeTable._read_hit(t, raw))
	return out


func _rig(o: int, h: MeleeHit, index: int, tick: int) -> CutRig:
	var rig: CutRig = add_child_autofree(CutRig.new())
	rig.plan = RivetPlan.build()
	for n: StringName in [&"head", &"body"]:
		var node: Node2D = Node2D.new()
		rig.add_child(node)
		rig.set(n, node)
	var card: Sprite2D = Sprite2D.new()
	card.centered = false
	rig.head.add_child(card)
	rig.head_card = card
	rig.head.rotation = o * PI * 0.25
	rig.face_to = o * PI * 0.25
	rig.gun_out = true
	rig.set_meta(RivetFrames.WEAPON, KATANA)
	RivetHalves.tell_hit(rig, index)
	rig.clips.strike_ph = Vector3(h.windup, h.active, h.recovery) * DT
	rig.clips.strike_t = (tick + RivetCut.LEAD) * DT
	return rig


func _view(art: String) -> void:
	ViewMode.select("tilt70" if art == "p70" else "tilt")


func _pose(rig: CutRig, art: String) -> void:
	RivetFrames.set_strip(rig.head_card, RivetCut.sheet(art, KATANA))
	assert_true(RivetCut.placed(rig, rig.head_card, 1.0, 110.0))


func test_off_draws_the_shipped_strips() -> void:
	_flag("off")
	var rig: CutRig = _rig(1, _hits()[0], 1, 7)
	assert_eq(RivetCut.path_of(rig, "p70", KATANA), "")
	assert_eq(RivetWindup.path_or(rig, "p70", KATANA, "x.png"), "x.png")


func test_only_a_swinging_katana_has_the_sheet() -> void:
	for art: String in ["p70", "p55"]:
		var rig: CutRig = _rig(6, _hits()[0], 1, 7)
		assert_string_ends_with(
			RivetWindup.path_or(rig, art, KATANA, "x.png"), "rivet_cut_katana.png"
		)
		assert_eq(RivetCut.path_of(rig, art, &"chainsaw"), "")
		rig.clips.strike_t = -1.0
		assert_eq(RivetCut.path_of(rig, art, KATANA), "")


func test_a_lunging_hit_keeps_its_thrust_strip() -> void:
	var was: Dictionary[StringName, Array] = RivetThrust._hits
	RivetThrust._hits = {KATANA: MeleeTable.weapon(KATANA)._chain}
	for i: int in 3:
		var h: MeleeHit = RivetThrust._hits[KATANA][i]
		var rig: CutRig = _rig(0, h, i + 1, 7)
		assert_eq(RivetCut.path_of(rig, "p70", KATANA) == "", h.lunge_ticks > 0, h.id)
	RivetThrust._hits = was


func test_the_half_arc_is_the_rows() -> void:
	for h: MeleeHit in _hits().slice(0, 3):
		assert_almost_eq(RivetCut.ARC, acos(h.cone_dot), 0.02, h.id)


## What he is drawn hitting with is what the sim tests: on every cutting tick, in every facing,
## at both pitches, for a cut from either side.
func test_the_drawn_blade_lies_on_the_sims_sweep() -> void:
	for art: String in ["p70", "p55"]:
		_view(art)
		for h: MeleeHit in _hits().slice(0, 3):
			for turn: float in [1.0, -1.0]:
				_check_sweep(h, turn, art)


func _check_sweep(h: MeleeHit, turn: float, art: String) -> void:
	var window: Vector2i = MeleeSweep.window(h)
	var ph: Vector3 = Vector3(h.windup, h.active, h.recovery) * DT
	for tick: int in range(window.x, window.y + 1):
		var want: float = RivetCut.sweep(tick * DT, ph, turn)
		for o: int in 8:
			var rig: CutRig = _rig(o, h, 1, tick)
			rig.set_meta(RivetCut.SIDE, turn)
			var lies: float = RivetCut.lies(RivetCut.station(rig, o), o)
			var off: float = absf(angle_difference(lies, rig.face_to + want))
			assert_lt(off, HOLD, "%s %s tick %d octant %d" % [art, h.id, tick, o])


## The painted tip lies where the station says, mirrored facings too, and he stands on one spot.
func test_the_painted_tip_lies_where_its_station_says() -> void:
	for art: String in ["p70", "p55"]:
		_view(art)
		for o: int in 8:
			for tick: int in [5, 7, 11]:
				var rig: CutRig = _rig(o, _hits()[0], 1, tick)
				rig.position = Vector2(300.0, 200.0)
				_pose(rig, art)
				var chest: Vector2 = rig.global_position - Vector2(0.0, CENTRE[art] / RivetWalk.RES)
				var to: Vector2 = RivetCut.tip(rig.head_card) - chest
				var lies: float = RivetCut.lies(RivetCut.station(rig, o), o)
				assert_almost_eq(
					angle_difference(to.angle(), lies), 0.0, 0.02, "%s %d %d" % [art, o, tick]
				)
				assert_eq(rig.head_card.global_position, rig.global_position)


## The sim's own side: a first swing (nothing finished before it) runs from his left to his right.
func test_a_cut_from_his_left_runs_the_other_way() -> void:
	var h: MeleeHit = _hits()[0]
	var combo: MeleeCombo = MeleeCombo.new(MeleeTable.weapon(KATANA))
	combo.press()
	for o: int in 8:
		var coil: CutRig = _rig(o, h, 1, 1)
		var wide: CutRig = _rig(o, h, 1, 11)
		for rig: CutRig in [coil, wide]:
			RivetCut.tell(rig, combo)
			assert_eq(RivetCut.side(rig), MeleeSweep.side(combo))
		combo.tick_in = 1
		var from: float = RivetCut.lies(RivetCut.station(coil, o), o)
		combo.tick_in = 11  # the sim's own tick, not the clip's
		var to: float = RivetCut.lies(RivetCut.station(wide, o), o)
		assert_lt(angle_difference(o * PI * 0.25, from), -1.0, "drawn back on his left %d" % o)
		assert_gt(angle_difference(o * PI * 0.25, to), 1.0, "ends on his right %d" % o)


func test_the_boss_chains_third_goes_straight_in_without_an_arc() -> void:
	var h: MeleeHit = _hits()[3]
	for o: int in 8:
		var rig: CutRig = _rig(o, h, RivetCut.THRUST, h.windup)
		assert_eq(RivetCut.station(rig, o), RivetCut.Station.CONTACT)
		_pose(rig, "p55")
		assert_false(RivetSwipeView.smears(rig, o))
		assert_eq(RivetCut.station(_rig(o, h, RivetCut.THRUST, 1), o), RivetCut.Station.GUARD)


func test_he_is_back_in_guard_before_the_clip_ends() -> void:
	for h: MeleeHit in _hits():
		var rig: CutRig = _rig(3, h, 1, h.length())
		assert_eq(RivetCut.station(rig, 3), RivetCut.Station.GUARD, h.id)


## On the run the cut rides his legs: every drawn cell has its hips.
func test_every_cell_has_its_upper_half() -> void:
	for art: String in ["p70", "p55"]:
		var path: String = RivetCut.sheet(art, KATANA)
		for frame: int in RivetCut.COLS * RivetCut.ROWS:
			assert_not_null(RivetHips.cut(RivetHips.UPPER, path, frame), "%s %d" % [art, frame])
