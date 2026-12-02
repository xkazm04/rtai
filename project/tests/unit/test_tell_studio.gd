extends GutTest
## Step the production triggers between exposures. Only the camera is replaced.

const DEFINITIONS: GDScript = preload("res://dev/foes_n33/tell_stills.gd")


class Studio:
	extends "res://dev/foes_n33/tell_studio.gd"

	func _step() -> void:
		_arena.step(_arena.tick + 1)
		_subject.pos = MARK

	func _snap(foe: Fighter) -> Dictionary:
		return {"tick": _arena.tick, "pos": foe.pos, "pump": foe.get_meta(FoeCastView.PUMP, -1)}


func test_exposures_frame_a_real_first_round_at_the_table_deadline() -> void:
	for kind: Array in DEFINITIONS.KINDS:
		var id: StringName = kind[1]
		var label: String = kind[0]
		if label.ends_with("_close"):  # wk 05 GA-19: 04 AI-02's strikes, not a round
			continue
		if id not in RangedTell.STREET and id not in [&"sergeant_mulroney", &"appliance_warden"]:
			continue
		var studio: Studio = autofree(Studio.new())
		studio._board.free()
		var arena: CombatArena = CombatArena.new(
			CombatTuning.shipped(), Events, RngRegistry.new(11).stream(&"combat")
		)
		arena.guard_map = GuardRouteMap.new(
			Rect2(Studio.MARK - Vector2.ONE * 30, Vector2.ONE * 60), [], null, 0.45
		)
		arena.squad_ai = ArenaSquad.new(arena.guard_map)
		studio._arena = arena
		var distance: float = kind[2]
		await studio._one(String(id), id, distance)
		var row: Dictionary = studio._plate.rows[String(id)]
		var photos: Dictionary = studio._plate.shots[String(id)]
		var span: int = arena.squad_ai.pit.roster.archetype(id).telegraph_ticks
		_check_exposures(row, photos, id, distance, span)


func _check_exposures(
	row: Dictionary, photos: Dictionary, id: StringName, distance: float, span: int
) -> void:
	var measured_distance: float = row.dist_m
	var measured_span: int = row.tell_ticks
	var seconds: float = row.tell_s
	var forced: bool = row.forced_state
	var strike: int = row.ticks.strike
	var onset: int = row.ticks.onset
	var mid: int = row.ticks.mid
	var idle_photo: int = photos.idle.tick
	var mid_photo: int = photos.mid.tick
	var strike_photo: int = photos.strike.tick
	var position: Vector2 = photos.mid.pos
	assert_eq(str(row.archetype), String(id))
	assert_eq(measured_distance, distance)
	assert_eq(measured_span, span)
	assert_almost_eq(seconds, span / 60.0, 0.00001)
	assert_false(forced)
	assert_eq(strike - onset, span)
	assert_eq(position, Studio.MARK)
	assert_eq(strike_photo - mid_photo, strike - mid)
	if id != &"appliance_warden":
		assert_eq(strike_photo - idle_photo, span + 1)
		assert_eq(strike - mid, ceili(span * 0.5))
	if id == &"sergeant_mulroney":
		var pump: int = photos.strike.pump
		assert_eq(pump, 1)
