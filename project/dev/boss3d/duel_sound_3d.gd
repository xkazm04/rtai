class_name DuelSound3D
extends Node

const CUES: Dictionary[StringName,StringName] = {
	&"counter": &"impact_perfect_ring",
	&"slip": &"stance_parry",
	&"punish": &"foe_snap_clap",
	&"guard": &"foe_shield",
	&"dash": &"melee_cut",
	&"jump": &"servo",
	&"tell": &"servo",
	&"lock": &"tazer_charge",
	&"break": &"stance_break",
	&"hurt": &"impact_wreck_thud",
	&"burst": &"ghost_bolt",
	&"slam": &"ghost_slam",
	&"phase": &"servo_horn",
	&"win": &"stance_finish",
	&"loss": &"car_wreck",
	&"swing": &"melee_claw",
	&"hit": &"hit_metal",
	&"impact": &"ghost_press_land"
}

const TELLS: Dictionary[StringName, StringName] = {
	&"sweep": &"foe_winch_cable",
	&"sort": &"foe_lob_tell",
	&"clamp": &"foe_snap_tell",
	&"rush": &"foe_winch_tell",
	&"pulse": &"ghost_press_tell",
	&"vent": &"foe_cannon_charge"
}

var service: AudioService = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
var _clock: int = 0


func _ready() -> void:
	add_child(service)
	service.loops.set_on(&"city_ambience", true, -9.)


func play(d: DuelState3D) -> void:
	_clock += 1
	service.listener_m = d.player
	if d.tick == 1:
		service.loops.set_on(&"boss_loop", true)
		@warning_ignore("return_value_discarded")
		service.cue(&"boss_stinger", d.player, _clock)
	for cue: StringName in d.cues:
		if cue in [&"win", &"loss"]:
			service.loops.set_on(&"boss_loop", false)
		if CUES.has(cue):
			var sound: StringName = TELLS.get(d.move.id, CUES[cue]) if cue == &"tell" else CUES[cue]
			var pos: Vector2 = d.boss if cue in [&"tell", &"phase", &"break"] else d.player
			@warning_ignore("return_value_discarded")
			service.cue(sound, pos, _clock)
