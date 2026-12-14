extends GutTest
## n40 --squad-n40: the fallback's caller is the ordered man nearest CALL_M off Rivet (on screen),
## not the farthest (n39, often at the screen's edge).


func after_each() -> void:
	LaunchArgs.parse()


func _men() -> Array[EnemyAgent]:
	var arch: EnemyRoster.Archetype = EnemyRoster.shipped().archetype(&"patrol_cop")
	var out: Array[EnemyAgent] = []
	for x: float in [5.0, 9.5, 18.0]:
		out.append(EnemyAgent.make(out.size() + 1, arch, Vector2(x, 0)))
	return out


func test_n39_calls_by_the_farthest_and_n40_by_the_one_on_screen() -> void:
	var men: Array[EnemyAgent] = _men()
	LaunchArgs.parse([])
	var call: SquadCall = SquadCall.new()
	call.give(men, Vector2.ZERO, Vector2.LEFT, 10)
	assert_eq(call.caller, 3, "n39: the farthest")
	LaunchArgs.parse(["--n40=on"])
	call = SquadCall.new()
	call.give(men, Vector2.ZERO, Vector2.LEFT, 10)
	assert_eq(call.caller, 2, "n40: the one nearest 9 m")
