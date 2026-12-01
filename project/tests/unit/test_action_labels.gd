extends GutTest
## ActionLabels (UX-07): the prompt labels moved out of boot. Golden: the 6 prologue lessons and
## 6 quest-1 hints read byte-identical to what ObjectiveHint produced before the move, for keys
## and for a pad, on the shipped bindings.

const HINTS: Array[String] = [
	"Answer the payphone: [use]",
	"Too hot to call. Hide: [use]",
	"Walk [move] to the dumpster, hide: [use]",
	"Stay hidden. Let the sirens pass. [pause] pauses.",
	"Hold Dock 9: aim [aim], [fire] to shoot, [melee] to shock, [slot2] for the blade",
	"Mertz: shoot him when he vents. [fire]",
]
const HINTS_KEYS: Array[String] = [
	"Answer the payphone: [E]",
	"Too hot to call. Hide: [E]",
	"Walk [W A S D] to the dumpster, hide: [E]",
	"Stay hidden. Let the sirens pass. [Escape] pauses.",
	"Hold Dock 9: aim [mouse], [LMB] to shoot, [F] to shock, [Tab] for the blade",
	"Mertz: shoot him when he vents. [LMB]",
]
const HINTS_PAD: Array[String] = [
	"Answer the payphone: [A]",
	"Too hot to call. Hide: [A]",
	"Walk [L-stick] to the dumpster, hide: [A]",
	"Stay hidden. Let the sirens pass. [Start] pauses.",
	"Hold Dock 9: aim [R-stick], [RT] to shoot, [X] to shock, [Back] for the blade",
	"Mertz: shoot him when he vents. [RT]",
]
const LESSONS_KEYS: Array[String] = [
	"Strike Dale [LMB]",
	"Quick claw [F]",
	"Hold [RMB] to guard",
	"Roll clear [Ctrl]",
	"Select pistol [Mouse Wheel Down]",
	"Aim [mouse] and fire [LMB]",
]
const LESSONS_PAD: Array[String] = [
	"Strike Dale [RT]",
	"Quick claw [X]",
	"Hold [LT] to guard",
	"Roll clear [B]",
	"Select pistol [Back]",
	"Aim [R-stick] and fire [RT]",
]


func before_each() -> void:
	PlayerActions.shipped().install()


func test_quest1_hints_golden_keys_and_pad() -> void:
	for i: int in HINTS.size():
		assert_eq(ActionLabels.with_keys(HINTS[i], false), HINTS_KEYS[i], "keys %d" % i)
		assert_eq(ActionLabels.with_keys(HINTS[i], true), HINTS_PAD[i], "pad %d" % i)
		assert_eq(ObjectiveHint.with_keys(HINTS[i], true), HINTS_PAD[i], "delegates %d" % i)


func test_prologue_lessons_golden_keys_and_pad() -> void:
	var ids: Array[String] = ProloguePrompts.COPY.keys()
	for i: int in ids.size():
		var p: ProloguePrompts = ProloguePrompts.new()
		p._current = ids[i]
		assert_eq(p.words(false), LESSONS_KEYS[i], "keys %s" % ids[i])
		assert_eq(p.words(true), LESSONS_PAD[i], "pad %s" % ids[i])


func test_action_name_reads_the_po_else_words() -> void:
	assert_eq(ActionLabels.action_name(&"no_such_action"), "No Such Action")


func test_unbound_action_is_named_by_its_id() -> void:
	assert_eq(ActionLabels.key_name(&"no_such_action"), "no_such_action")
	assert_eq(ActionLabels.pad_name(&"no_such_action"), "no_such_action")
