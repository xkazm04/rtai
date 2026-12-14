class_name RoamCam
extends Node
## Night n40 roam (view only): the free-roam camera's mode follows Rivet. The World snaps its rig
## to the car mode at boot and nothing switched it, so on foot he was framed at the car's 48 px/m.
## Under --roam-fight he fights on foot as on quest 1 and the gauntlet: the rig eases to the
## on_foot mode (camera.json: 32 px/m, the fight's width) when he stands, back to car when seated.

var rig: CameraRig = null
var stage: RoamStage = null
var clock: SimClock = null


static func attach(
	parent: Node, p_rig: CameraRig, p_stage: RoamStage, p_clock: SimClock
) -> RoamCam:
	var cam: RoamCam = RoamCam.new()
	cam.rig = p_rig
	cam.stage = p_stage
	cam.clock = p_clock
	parent.add_child(cam)
	return cam


static func mode_for(seated: bool) -> StringName:
	return &"car" if seated else &"on_foot"


func _process(_delta: float) -> void:
	if rig == null or stage == null:
		return
	var seated: bool = stage.arena.rivet.get_meta(ArenaCarSeat.SEATED, false)
	rig.set_mode(mode_for(seated), clock.tick() if clock != null else 0)
