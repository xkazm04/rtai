extends "res://dev/survival/survival.gd"
## Weekend lab trial ground for --stance: the survival yard with squads that come to Rivet and hit
## him. Wave 1 is thugs and riot police; the shield robot (its shove cannot be parried) joins from
## wave 2, a gunner and patrol cops from wave 3. He carries a pistol, so --stance-ammo shows.
## Run it with --stance=on, and off for the before.


class MeleeComposer:
	extends GauntletComposer

	func compose(wave: int) -> Array[StringName]:
		var out: Array[StringName] = [&"robot_thug", &"riot_cop", &"robot_thug", &"robot_thug"]
		for i: int in wave:
			out.append(&"riot_cop" if i % 2 == 0 else &"robot_thug")
		if wave >= 2:
			out.append(&"shield_robot")
		if wave >= 3:
			out.append_array([&"robot_gunner", &"patrol_cop", &"patrol_cop"] as Array[StringName])
		return out


func _arrange() -> void:
	var roster: DataTable = DataTable.open(EnemyRoster.TABLE, EnemyRoster.SCHEMA)
	waves._composer = MeleeComposer.new(
		session.world.context().rng, session.rules, roster.array(roster.raw, "archetypes")
	)
	@warning_ignore("return_value_discarded")
	session.bonuses.apply({"kind": "weapon", "ref": "pistol"})
