extends GutTest

var _arena: GauntletCombat
var _cast: StreetPerformance


func before_each() -> void:
	LaunchArgs.parse(["--acting-n42=on"])
	var events: EventBus = autofree(EventBus.new())
	_arena = GauntletCombat.new(
		CombatTuning.shipped(), events, RngRegistry.new(7).stream(&"combat")
	)
	_arena.run = GauntletRun.new()
	_arena.run.begin_wave({})
	_arena.note_roster(&"gauntlet", [&"patrol_cop"])
	_arena.wave_live = true
	_arena.guard_map = GuardRouteMap.new(Rect2(-30, -30, 60, 60), [], null, 0.45)
	_arena.squad_ai = ArenaSquad.new(_arena.guard_map)
	_cast = autofree(StreetPerformance.new())
	_cast.arena = _arena


func after_each() -> void:
	LaunchArgs.parse()


func _member(kind: StringName) -> Fighter:
	var h: Fighter = _arena.squad_ai.spawn_member(_arena, Vector2.ZERO, kind)
	@warning_ignore("return_value_discarded")
	_arena.squad_ai.mind_for(h)
	return h
