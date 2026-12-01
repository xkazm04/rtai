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
		assert_eq(str(row.archetype), String(id))
		assert_eq(float(row.dist_m), distance)
		assert_eq(int(row.tell_ticks), span)
		assert_almost_eq(float(row.tell_s), span / 60.0, 0.00001)
		assert_false(bool(row.forced_state))
		assert_eq(int(row.ticks.strike) - int(row.ticks.onset), span)
		assert_eq(Vector2(photos["mid"]["pos"]), Studio.MARK)
		assert_eq(
			int(photos["strike"]["tick"]) - int(photos["mid"]["tick"]),
			int(row.ticks.strike) - int(row.ticks.mid)
		)
		if id != &"appliance_warden":
			assert_eq(int(photos["strike"]["tick"]) - int(photos["idle"]["tick"]), span + 1)
			assert_eq(int(row.ticks.strike) - int(row.ticks.mid), ceili(span * 0.5))
		if id == &"sergeant_mulroney":
			assert_eq(int(photos["strike"]["pump"]), 1)
