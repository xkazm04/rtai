extends SceneTree
## Load the gauntlet code after the project's autoloads have registered for this -s entry.


func _initialize() -> void:
	var script: Script = get_script()
	var path: String = script.resource_path.get_base_dir().path_join("06b_gauntlet.gd")
	var probe: GDScript = load(path) as GDScript
	if probe == null or not probe.can_instantiate():
		quit(2)
		return
	var instance: RefCounted = probe.new()
	var code: int = instance.call("run")
	quit(code)
