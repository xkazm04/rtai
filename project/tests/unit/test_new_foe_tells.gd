extends GutTest
## n39 foes round 4: each new kind's tell has a sound of its own, the snapper's armed jaw ticks,
## and none of their cues borrows another kind's sound (NewFoeTells, audio_cues.json).

## Two cues on one sample this close in pitch would be heard as one sound.
const PITCH_APART: float = 0.15
const KINDS: Array[String] = ["foe_pounce", "foe_winch", "foe_lob", "foe_snap"]


func _snapper() -> SnapperBrain:
	var brain: SnapperBrain = SnapperBrain.new()
	brain.row = NewFoeTable.shipped().row(NewFoes.SNAPPER)
	return brain


func test_a_first_attack_sounds_its_kinds_tell_once() -> void:
	var tells: NewFoeTells = NewFoeTells.new()
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 7, Vector2.ZERO, 8.0)
	var brain: PouncerBrain = PouncerBrain.new()
	brain.row = NewFoeTable.shipped().row(NewFoes.POUNCER)
	assert_eq(tells.cues(brain, h, Vector2(30, 0), 10), [] as Array[StringName], "walking: none")
	brain.attack_no = 1
	brain.pose = NewFoeBrain.TELL_A
	assert_eq(tells.cues(brain, h, Vector2(30, 0), 11), [NewFoeTells.POUNCE] as Array[StringName])
	assert_eq(tells.cues(brain, h, Vector2(30, 0), 12), [] as Array[StringName], "once a crouch")
	brain.attack_no = 2
	brain.pose = NewFoeBrain.TELL_B
	assert_eq(tells.cues(brain, h, Vector2(30, 0), 40), [] as Array[StringName], "a rake: no tell")


func test_each_kind_has_its_own_tell() -> void:
	var seen: Dictionary[StringName, bool] = {}
	for brain: NewFoeBrain in [PouncerBrain.new(), WinchBrain.new(), LobberBrain.new(), _snapper()]:
		var cue: StringName = NewFoeTells.tell_cue(brain)
		assert_ne(cue, &"")
		assert_false(seen.has(cue), "%s is one kind's" % cue)
		seen[cue] = true


func test_the_armed_jaw_ticks_only_while_set_and_rivet_is_in_its_watch() -> void:
	var tells: NewFoeTells = NewFoeTells.new()
	var h: Fighter = Fighter.make(Fighter.Kind.GUARD, 9, Vector2.ZERO, 8.0)
	var brain: SnapperBrain = _snapper()
	var near: Vector2 = Vector2(brain.row.num("watch_m") - 0.5, 0)
	var far: Vector2 = Vector2(brain.row.num("watch_m") + 0.5, 0)
	assert_true(brain.armed(100))
	assert_eq(tells.cues(brain, h, far, 100), [] as Array[StringName], "out of its watch")
	assert_eq(tells.cues(brain, h, near, 100), [NewFoeTells.ARMED] as Array[StringName])
	assert_eq(tells.cues(brain, h, near, 101), [] as Array[StringName], "a tick, not a buzz")
	var next: int = 100 + NewFoeTells.ARMED_EVERY
	assert_eq(tells.cues(brain, h, near, next), [NewFoeTells.ARMED] as Array[StringName])
	brain.cooldown_until = next + 80  # it snapped and re-cocks
	var quiet: Array[StringName] = tells.cues(brain, h, near, next + NewFoeTells.ARMED_EVERY)
	assert_eq(quiet, [] as Array[StringName], "silent while it re-cocks")


func test_no_cue_of_theirs_borrows_another_sound() -> void:
	var table: DataTable = DataTable.open("res://data/tables/audio_cues.json", "gtai.audio-cues/1")
	assert_true(table.ok())
	var rows: Array = table.array(table.raw, "cues")
	var ids: Dictionary[String, Dictionary] = {}
	for r: Dictionary in rows:
		ids[str(r["id"])] = r
	var tells: Array[StringName] = [NewFoeTells.POUNCE, NewFoeTells.WINCH, NewFoeTells.LOB]
	tells.append_array([NewFoeTells.SNAP, NewFoeTells.ARMED])
	for cue: StringName in tells:
		assert_true(ids.has(String(cue)), "%s is a shipped cue" % cue)
	for r: Dictionary in rows:
		if not _theirs(str(r["id"])):
			continue
		assert_false(str(r["sound"]).begins_with("foe_"), "%s: no other kind's sample" % r["id"])
		for o: Dictionary in rows:
			if o == r or str(o["sound"]) != str(r["sound"]):
				continue
			var o_pitch: float = o["pitch"]
			var r_pitch: float = r["pitch"]
			var apart: float = absf(o_pitch - r_pitch)
			assert_gte(apart, PITCH_APART - 0.001, "%s vs %s on one sample" % [r["id"], o["id"]])


func _theirs(id: String) -> bool:
	for k: String in KINDS:
		if id.begins_with(k):
			return true
	return false
