extends Node3D
## Only the three active shift slots are animated.
var runner := SilentActor06.new()
var crew: Array[SilentActor06] = []
var _debris := preload("res://dev/field/silent/debris.gd").new()
var _press := preload("res://dev/field/silent/press.gd").new()


func build(paint: ShaderMaterial, motion: bool) -> void:
	add_child(_debris)
	_debris.setup(motion)
	add_child(_press)
	_press.build(paint, motion)
	add_child(runner)
	runner.build(false, paint, motion)
	for i: int in 3:
		var member := SilentActor06.new()
		add_child(member)
		member.build(true, paint, motion)
		crew.append(member)


func sync(s: SilentRun06, target: int = -1) -> void:
	runner.carry(s, target)
	for i: int in crew.size():
		var member: SilentActor06 = crew[i]
		member.visible = i < s.watch.guards.size()
		if member.visible:
			member.scan(s.watch.guards[i], s.tick)
	_press.sync(s.recall, crew)
	_debris.sync(s, crew, runner)
