extends GutTest
## n39 --squad-tactics: quest 1 (collect-call) still plays from the dumpster to "paid" with the
## group layer on: the bot, headless, the same checks the quest scenario runs with the flag off.


func after_each() -> void:
	LaunchArgs.parse()


func test_quest_1_completes_with_squad_tactics_on() -> void:
	LaunchArgs.parse(["--squad-tactics=on"])
	var on: CollectCallRecord = CollectCallRecord.played()
	var failure: String = on.first_failure()
	gut.p("quest 1 with --squad-tactics=on: %d ticks, first failure '%s'" % [on.ticks, failure])
	assert_eq(failure, "", "every quest check holds with the wave fighting as a group")
	on.release()
