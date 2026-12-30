extends Scenario
## Torque beside parked cars and props: he goes through none and does not stand about, on a
## street without cars nobody draws. See TorqueDuelTrial.
## Watches: features/bosses/torque/ features/bosses/brain/ features/bosses/boss_
## Watches: features/gauntlet/gauntlet_boss.gd features/gauntlet/gauntlet_cars.gd
## Watches: features/gauntlet/street_car_solids.gd data/tables/torque.json data/tables/boss
## Watches: tests/scenarios/mend_watch.gd tests/scenarios/torque_duel_trial.gd

const SEEDS: Array[int] = [1]
const MENDS: Array[String] = ["--torque-walls-n45", "--street-wrecks-n45"]


func run(_tree: SceneTree) -> String:
	return MendWatch.judge(
		"torque_duel",
		SEEDS,
		MENDS,
		func(seed_value: int) -> PackedStringArray: return TorqueDuelTrial.new().play(seed_value)
	)
