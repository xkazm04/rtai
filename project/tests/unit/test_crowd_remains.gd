extends GutTest
## n45 bystander-steps: a dead passer-by lies on after the sim has dropped him, as the fight's dead
## do, until Rivet is far off.

const SLOT: int = 7


static func _snap(mode: int) -> PackedFloat64Array:
	var row: PackedFloat64Array = PackedFloat64Array()
	@warning_ignore("return_value_discarded")
	row.resize(SimConst.SNAP_STRIDE)
	row[0] = SLOT
	row[1] = SimConst.K_PED
	row[2] = mode
	row[4] = 10.0
	row[5] = 20.0
	row[6] = 1.0
	return row


func _observe(remains: CrowdRemains, snap: PackedFloat64Array, near: Vector2) -> void:
	var looks: PackedByteArray = PackedByteArray()
	@warning_ignore("return_value_discarded")
	looks.resize(SimConst.CAP)
	var rest: StreetDeadRest = autofree(StreetDeadRest.new())
	remains.observe(snap, looks, near, rest, func(_id: int) -> CutRig: return null)


func test_a_body_the_sim_drops_is_kept() -> void:
	var remains: CrowdRemains = autofree(CrowdRemains.new())
	_observe(remains, _snap(SimConst.M_DEAD), Vector2.ZERO)
	assert_eq(remains.left.size(), 0, "the sim still draws it")
	_observe(remains, PackedFloat64Array(), Vector2.ZERO)
	assert_eq(remains.left.size(), 1)
	assert_eq(remains.left[0].at, Vector2(10.0, 20.0))


func test_his_slot_taken_by_somebody_new_does_not_take_the_body() -> void:
	var remains: CrowdRemains = autofree(CrowdRemains.new())
	_observe(remains, _snap(SimConst.M_DEAD), Vector2.ZERO)
	_observe(remains, _snap(SimConst.M_WALK), Vector2.ZERO)
	_observe(remains, _snap(SimConst.M_WALK), Vector2.ZERO)
	assert_eq(remains.left.size(), 1)


func test_it_goes_once_rivet_is_far_off() -> void:
	var remains: CrowdRemains = autofree(CrowdRemains.new())
	_observe(remains, _snap(SimConst.M_DEAD), Vector2.ZERO)
	_observe(remains, PackedFloat64Array(), Vector2.ZERO)
	_observe(remains, PackedFloat64Array(), Vector2(10.0 + CrowdRemains.FAR_M + 1.0, 20.0))
	assert_eq(remains.left.size(), 0)


func test_too_many_and_the_furthest_goes_first() -> void:
	var remains: CrowdRemains = autofree(CrowdRemains.new())
	for k: int in CrowdRemains.CAP + 1:
		var snap: PackedFloat64Array = _snap(SimConst.M_DEAD)
		snap[4] = 1.0 + (k if k > 0 else 80)
		snap[4] = 70.0 if k == 5 else snap[4] * 0.5
		_observe(remains, snap, Vector2(0.0, 20.0))
		_observe(remains, PackedFloat64Array(), Vector2(0.0, 20.0))
	assert_eq(remains.left.size(), CrowdRemains.CAP)
	var far: Array = remains.left.filter(func(b: CrowdRemains.Body) -> bool: return b.at.x > 60.0)
	assert_eq(far.size(), 0, "the one furthest off is gone")
	assert_eq(remains.left[0].at.x, 40.5, "the oldest, nearer, still lies there")


func test_the_dead_stay_with_the_switch_and_go_with_the_whole_night_off() -> void:
	LaunchArgs.parse(PackedStringArray(["--bystander-steps-n45=on"]))
	assert_true(CrowdRemains.on())
	LaunchArgs.parse(PackedStringArray(["--n45=off"]))
	assert_false(CrowdRemains.on(), "--n45=off is the game as it was")
	LaunchArgs.parse(PackedStringArray([]))


func test_a_kept_body_reads_as_the_dead_row_it_was() -> void:
	var remains: CrowdRemains = autofree(CrowdRemains.new())
	_observe(remains, _snap(SimConst.M_DEAD), Vector2.ZERO)
	assert_eq(remains.rows().size(), 0)
	_observe(remains, PackedFloat64Array(), Vector2.ZERO)
	var box: Rect2 = Rect2(9.0, 19.0, 2.0, 2.0)
	assert_eq(CityCrowdOcclusion.people_in(remains.rows(), box, 1.0), PackedInt32Array([0]))
	assert_eq(int(remains.rows()[2]), SimConst.M_DEAD, "a lying body's square is laid over him")
