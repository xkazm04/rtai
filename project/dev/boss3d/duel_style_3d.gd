class_name DuelStyle3D
extends Node3D
## Art is bound to this stage's sockets. No global scene queries, including during preview swaps.
var rig: DuelRig3D
var hero: DuelWorker3D
var lens: DuelCamera3D
var preview: bool


func setup(_deck: MeshInstance3D, _armor: Array[ShaderMaterial], _camera: Camera3D) -> void:
	pass


func update(_duel: DuelState3D) -> void:
	pass


func make_lettering() -> DuelPrint3D:
	return null
