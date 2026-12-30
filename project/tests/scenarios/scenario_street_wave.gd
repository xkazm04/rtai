extends Scenario
## A street wave among wrecks: the mends of run 45 that nothing else plays. See StreetWaveTrial
## and WreckRingTrial.
## Watches: features/gauntlet/ features/combat/squad/ features/player/player_vault.gd
## Watches: features/player/player_gap.gd features/player/vault_ features/vehicles/vehicle_cover.gd
## Watches: data/tables/gauntlet data/tables/enemies.json data/tables/squad_conductor.json
## Watches: dev/fuzz/wave_ dev/fuzz/fuzz_car_watch.gd dev/together/p
## Watches: tests/scenarios/mend_watch.gd tests/scenarios/street_wave_trial.gd
## Watches: tests/scenarios/wreck_ring_trial.gd

const SEEDS: Array[int] = [1]
const MENDS: Array[String] = ["--walk-in-n45", "--street-wrecks-n45", "--torque-walls-n45"]


func run(_tree: SceneTree) -> String:
	return MendWatch.judge("street_wave", SEEDS, MENDS, _play)


func _play(seed_value: int) -> PackedStringArray:
	var faults: PackedStringArray = StreetWaveTrial.new().play(seed_value)
	var ring: int = WreckRingTrial.new().play(seed_value)
	Log.info("street_wave", "seed %d: out of a ring of wrecks in %d ticks" % [seed_value, ring])
	if ring > WreckRingTrial.OUT:
		@warning_ignore("return_value_discarded")
		faults.append("street-wrecks: Rivet was %d ticks in a ring of wrecks" % ring)
	return faults
