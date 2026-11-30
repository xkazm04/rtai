class_name GunCadence
extends RefCounted
## Rivet's cadence comparison. The previous table values apply only to the shipped light guns.


## Quest input and the rifle share a historical held-fire tape. Keep that path available
## on an unmarked session until the quest can identify its scripted pilot.
static func legacy_trigger() -> bool:
	return LaunchArgs.value("--gun-cadence") != "new"


static func old_profile() -> bool:
	return LaunchArgs.value("--gun-cadence") == "old"


static func restore_light_rates(table: WeaponTable) -> void:
	table.weapon(&"pistol").interval_ticks = 15
	table.weapon(&"machine_pistol").interval_ticks = 4


## Count rounds from the magazine's first shot. Releasing the trigger or switching away
## preserves the burst position. Picking up a fresh magazine starts a fresh burst.
static func rifle_delay(w: CombatTuning.Weapon, ammo_after: int, old: bool) -> int:
	if w.burst <= 1 or (not old and (w.magazine - ammo_after) % w.burst == 0):
		return w.cooldown_ticks
	return w.burst_gap_ticks
