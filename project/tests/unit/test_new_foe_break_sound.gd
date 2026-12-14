extends GutTest
## n40 foes: each kind's own break and finisher cue over the stance book's shared ones.

var arena: CombatArena
var heard: Array[StringName] = []


func before_each() -> void:
	heard.clear()
	LaunchArgs.parse(["--foes-n40=on"])
	var bus: EventBus = autofree(EventBus.new())
	arena = CombatArena.new(CombatTuning.shipped(), bus, RngRegistry.new(4).stream(&"combat"))
	arena.duel = Duel.make(true, false)


func after_each() -> void:
	LaunchArgs.parse()


func _record(id: StringName, _at: Vector2, _tick: int) -> void:
	heard.append(id)


func _foe(kind: StringName) -> Fighter:
	var f: Fighter = Fighter.new()
	f.archetype = kind
	return f


func test_each_kind_breaks_and_dies_with_its_own_cue() -> void:
	NewFoeBreakSound.attach(arena, _record)
	var tally: StanceTally = arena.duel.stance.tally
	for kind: StringName in NewFoes.KINDS:
		tally.note_break(_foe(kind))
		tally.note_finish(_foe(kind), 10, 180)
	assert_eq(heard.size(), 4, "the breaks at once")
	await wait_seconds(NewFoeBreakSound.PART_DELAY_S + 0.1)
	assert_eq(heard.size(), 8, "the finishers' parts a few frames after the blow")
	var own: Dictionary[StringName, bool] = {}
	for id: StringName in heard:
		own[id] = true
	assert_eq(own.size(), 8, "eight different cues")
	var table: DataTable = DataTable.open("res://data/tables/audio_cues.json", "gtai.audio-cues/1")
	var ids: Dictionary[String, bool] = {}
	for r: Dictionary in table.array(table.raw, "cues"):
		ids[str(r["id"])] = true
	for id: StringName in heard:
		assert_true(ids.has(String(id)), "%s is a shipped cue" % id)


func test_other_kinds_and_the_flag_off_stay_silent() -> void:
	NewFoeBreakSound.attach(arena, _record)
	arena.duel.stance.tally.note_break(_foe(&"robot_thug"))
	assert_eq(heard.size(), 0, "the cops and thugs keep the shared crack")
	LaunchArgs.parse([])
	var bus: EventBus = autofree(EventBus.new())
	var other: CombatArena = CombatArena.new(
		CombatTuning.shipped(), bus, RngRegistry.new(4).stream(&"combat")
	)
	other.duel = Duel.make(true, false)
	NewFoeBreakSound.attach(other, _record)
	other.duel.stance.tally.note_break(_foe(NewFoes.WINCH))
	assert_eq(heard.size(), 0, "flag off: nothing wired")
