class_name SquadFireFlags
extends RefCounted
## n32 foes b4: dev flags that sweep the squad's fire levers without editing enemies.json.
## `--foe-shooters=<share>[:<min>]` and `--foe-gun-damage=<pistol>:<rifle>`; both win over
## `--foe-fire`. A stage that writes `EnemyRoster.max_shooters` afterwards turns the share off.


## Also wk03 CB-03's `--war-stomp=floor` (WarStompFloor), on every roster read from table `t`.
static func from_launch(roster: EnemyRoster, production: bool, t: DataTable) -> void:
	WarStompFloor.apply(roster, t)
	FoeDodgeFit.apply(roster, t)  # wk03 CB-14 --foe-dodge=fit
	if production:
		apply(roster, LaunchArgs.value("--foe-shooters"), LaunchArgs.value("--foe-gun-damage"))


static func apply(roster: EnemyRoster, shooters: String, gun_damage: String) -> void:
	if not shooters.is_empty():
		var parts: PackedStringArray = shooters.split(":")
		if parts[0].is_valid_float():
			roster.max_shooters_share = parts[0].to_float()
		if parts.size() > 1 and parts[1].is_valid_int():
			roster.max_shooters_min = parts[1].to_int()
	if not gun_damage.is_empty():
		var dmg: PackedStringArray = gun_damage.split(":")
		if dmg.size() == 2 and dmg[0].is_valid_float() and dmg[1].is_valid_float():
			roster.own_damage[&"pistol"] = dmg[0].to_float()
			roster.own_damage[&"rifle"] = dmg[1].to_float()
