extends GutTest
## n32 b4: --foe-shooters and --foe-gun-damage set the squad's fire levers; absent = no change.


func _roster() -> EnemyRoster:
	return EnemyRoster.shipped(EnemyRoster.TABLE, true)


func test_absent_changes_nothing() -> void:
	var r: EnemyRoster = _roster()
	var share: float = r.max_shooters_share
	var min_n: int = r.max_shooters_min
	var dmg: Dictionary = r.own_damage.duplicate()
	SquadFireFlags.apply(r, "", "")
	assert_eq(r.max_shooters_share, share)
	assert_eq(r.max_shooters_min, min_n)
	assert_eq(r.own_damage, dmg)


func test_share_alone_keeps_min() -> void:
	var r: EnemyRoster = _roster()
	var min_n: int = r.max_shooters_min
	SquadFireFlags.apply(r, "0.9", "")
	assert_almost_eq(r.max_shooters_share, 0.9, 0.0001)
	assert_eq(r.max_shooters_min, min_n)


func test_share_and_min() -> void:
	var r: EnemyRoster = _roster()
	SquadFireFlags.apply(r, "1.0:4", "")
	assert_almost_eq(r.max_shooters_share, 1.0, 0.0001)
	assert_eq(r.max_shooters_min, 4)
	assert_eq(EnemySquad.shooter_slots(r, 2), 4)


func test_gun_damage() -> void:
	var r: EnemyRoster = _roster()
	SquadFireFlags.apply(r, "", "1.2:1.3")
	assert_almost_eq(r.own_damage[&"pistol"], 1.2, 0.0001)
	assert_almost_eq(r.own_damage[&"rifle"], 1.3, 0.0001)


func test_garbage_is_ignored() -> void:
	var r: EnemyRoster = _roster()
	var share: float = r.max_shooters_share
	SquadFireFlags.apply(r, "abc", "1.2")
	assert_eq(r.max_shooters_share, share)


func test_fixed_cap_roster_stays_fixed() -> void:
	var r: EnemyRoster = _roster()
	SquadFireFlags.apply(r, "1.0:4", "")
	r.max_shooters = 2
	assert_eq(EnemySquad.shooter_slots(r, 9), 2, "a stage's own cap turns the share off")


func test_gun_damage_with_one_bad_field_changes_nothing() -> void:
	var r: EnemyRoster = _roster()
	var dmg: Dictionary = r.own_damage.duplicate()
	SquadFireFlags.apply(r, "", "abc:1.3")
	assert_eq(r.own_damage, dmg, "a bad first field leaves both damages")
	SquadFireFlags.apply(r, "", "1.2:abc")
	assert_eq(r.own_damage, dmg, "a bad second field leaves both damages")
