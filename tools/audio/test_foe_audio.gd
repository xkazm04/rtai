extends GutTest
## Run in the take's scratch project. The audio lane owns tools/audio and the cue routes.

const GUNS: Dictionary[StringName, StringName] = {
	&"rocket": &"foe_rocket",
	&"turret_gun": &"foe_turret",
	&"war_cannon": &"foe_war_cannon",
	&"shotgun": &"shotgun",
}


class Recorder:
	extends AudioService
	var ids: Array[StringName] = []
	var places: Array[Vector2] = []

	func cue(id: StringName, pos_m: Vector2, _tick: int) -> bool:
		ids.append(id)
		places.append(pos_m)
		return true


var arena: CombatArena
var audio: StageAudio
var log_cues: Recorder


func before_each() -> void:
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(3).stream(&"combat"))
	arena.guard_map = GuardRouteMap.new(Rect2(-20, -20, 40, 40), [], null, 0.45)
	arena.squad_ai = ArenaSquad.new(arena.guard_map)
	audio = add_child_autofree(StageAudio.new())
	audio.add_child(audio.hooks)
	audio.add_child(audio.voice)
	log_cues = Recorder.new(AudioTables.shipped(), 35)
	audio.add_child(log_cues)
	audio.service = log_cues
	audio.tell_cues = TellCues.make(log_cues.cue)


func member(kind: StringName) -> Fighter:
	var h: Fighter = arena.squad_ai.spawn_member(arena, Vector2(3, 1), kind)
	@warning_ignore("return_value_discarded")
	arena.squad_ai.mind_for(h)
	return h


func test_hostile_rounds_resolve_to_distinct_imported_sounds() -> void:
	for id: StringName in GUNS:
		var shot: Shot = Shot.new()
		shot.weapon = id
		shot.from_rivet = false
		assert_eq(StageAudio.shot_cue(shot), GUNS[id])
		var cue: AudioCue = log_cues.tables.cue(GUNS[id])
		assert_not_null(log_cues.bank.stream(cue, 0), String(id))
		shot.from_rivet = true
		assert_eq(StageAudio.shot_cue(shot), &"shot_assault_rifle")


func test_melee_release_once_even_when_the_render_skips_the_release_tick() -> void:
	for kind: StringName in [&"riot_cop", &"robot_thug", &"appliance_warden", &"shield_robot"]:
		var h: Fighter = member(kind)
		var e: EnemyAgent = arena.squad_ai.minds[h.id].agent
		h.swing_tick = arena.tick + 5
		arena.tick = h.swing_tick + e.arch.telegraph_ticks - 1
		audio._squad_attacks(arena)
		var before: int = log_cues.ids.size()
		arena.tick += 3
		e.cooldown = e.arch.weapon.cooldown_ticks
		if kind == &"shield_robot":
			audio._squad_attacks(arena)
			assert_eq(log_cues.ids.size(), before, "the shield has not finished its lunge")
			arena.tick += FoeShield.LUNGE_TICKS
			e.shot_tick = arena.tick
		audio._squad_attacks(arena)
		audio._squad_attacks(arena)
		assert_eq(log_cues.ids.size(), before + 1)
		assert_eq(log_cues.places[-1], h.pos)
	assert_eq(log_cues.ids, [&"foe_baton", &"foe_claw", &"foe_warden", &"foe_shield"])


func test_cancelled_and_dead_swings_make_no_release() -> void:
	var h: Fighter = member(&"riot_cop")
	var e: EnemyAgent = arena.squad_ai.minds[h.id].agent
	h.swing_tick = 2
	arena.tick = 2 + e.arch.telegraph_ticks
	audio._squad_attacks(arena)
	assert_true(log_cues.ids.is_empty())
	h.hp = 0.0
	e.cooldown = 1
	h.swing_tick = 3
	arena.tick += 1
	audio._squad_attacks(arena)
	assert_true(log_cues.ids.is_empty())


func test_two_tells_rearm_after_cancellation_and_ignore_stomps() -> void:
	var baton: Fighter = member(&"riot_cop")
	var cannon: Fighter = member(&"war_machine")
	baton.swing_left = 4
	cannon.swing_left = 6
	audio.tell_cues.foe_tells(arena)
	arena.tick += 1
	baton.swing_left -= 1
	cannon.swing_left = 0
	cannon.tell_left = 8
	audio.tell_cues.foe_tells(arena)
	audio.tell_cues.foe_tells(arena)
	arena.tick += 1
	baton.swing_left = 0
	audio.tell_cues.foe_tells(arena)
	arena.tick += 1
	baton.swing_left = 4
	audio.tell_cues.foe_tells(arena)
	assert_eq(log_cues.ids, [&"foe_baton_draw", &"foe_cannon_charge", &"foe_baton_draw"])
	assert_eq(log_cues.places, [baton.pos, cannon.pos, baton.pos])


func test_positional_tells_replace_only_the_matching_generic_warning() -> void:
	var bus: EventBus = autofree(EventBus.new())
	audio.hooks.attach(
		log_cues, bus, func() -> int: return 1, func() -> Vector2: return Vector2.ZERO
	)
	bus.attack_telegraphed.emit(&"baton")
	bus.attack_telegraphed.emit(&"war_cannon")
	bus.attack_telegraphed.emit(&"rocket")
	bus.attack_telegraphed.emit(&"robo-tazer")
	assert_eq(log_cues.ids, [&"attack_telegraphed", &"tazer_charge"])
