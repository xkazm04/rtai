extends Node
## Which foes a player meets most: the gauntlet's composed waves counted by kind (headless).
##   node tools/dev/run.mjs project/dev/tell_reader/tell_census.tscn

const SEEDS: int = 200
const WAVES: int = 10


func _ready() -> void:
	var met: Dictionary[StringName, int] = {}
	var early: Dictionary[StringName, int] = {}
	for salt: int in range(1, SEEDS + 1):
		var composer: GauntletComposer = GauntletComposer.shipped(RngRegistry.new(salt))
		composer.boss_rotation = GauntletBoss.rotation()
		for wave: int in range(1, WAVES + 1):
			for id: StringName in composer.compose(wave):
				met[id] = met.get(id, 0) + 1
				if wave <= WAVES / 2:
					early[id] = early.get(id, 0) + 1
	var ids: Array[StringName] = met.keys()
	ids.sort_custom(func(a: StringName, b: StringName) -> bool: return met[a] > met[b])
	for id: StringName in ids:
		var first: int = early.get(id, 0)
		var row: Array = [id, float(met[id]) / SEEDS, float(first) / SEEDS]
		Log.info("census", "%s: %.1f a run of ten waves, %.1f in the first five" % row)
	get_tree().quit(0)
