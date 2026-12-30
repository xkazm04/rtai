class_name JumpChase
extends World
## One police chase of the body_jumps count: the free-roam World with its views, also without a
## window, on foot at a wanted level: he runs, stands and fights as n40's test player does.

var stage: RoamStage = null
var city: CitySystem = null
var heat: CityHeat = null


func _draws() -> bool:
	return true


func _ready() -> void:
	_register_features(true)
	for sys: WorldSystem in loop()._systems:
		stage = sys as RoamStage if sys is RoamStage else stage
		city = sys as CitySystem if sys is CitySystem else city
		heat = sys as CityHeat if sys is CityHeat else heat


func begin(level: int) -> void:
	city.spawner.targets = CityTargets.street(80, 0, 0)
	var hands: RoamTakeInput = RoamTakeInput.new(stage, stage.pilot.actions, &"average", false)
	hands.take = "chase"
	loop().set_input(hands)
	stage.arena.rivet.hp_floor = 1.0
	heat.last_seen = city.target
	heat.ever_seen = true
	heat.meter.set_level(level)


func people() -> CharacterRigs:
	return (vehicles.world as CityVehicleWorld).characters.rigs
