class_name DuelSound3D
extends Node

const CUES: Dictionary[StringName, StringName] = {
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
	&"fire": &"shot_hand_cannon",
	&"spray": &"shot_gatling",
	&"slash": &"melee_cut",
	&"draw": &"foe_baton_draw",
	&"clang": &"foe_shield",
	&"pierce": &"impact_riposte",
	&"cocked": &"shotgun_pump",
	&"empty": &"foe_snap_catch",
	&"swing": &"foe_baton_draw",
	&"hit": &"hit_metal",
	&"impact": &"ghost_press_land"
}

# Give each physical release a distinct onset. Never play a hit on a whiff.
const RELEASE: Dictionary[StringName, StringName] = {
	&"shear": &"foe_snap",
	&"mailshot": &"shot_rivet_rifle",
	&"salvo": &"foe_war_cannon",
	&"drop": &"foe_lob",
	&"sort": &"foe_lob_swat",
	&"sweep": &"foe_winch_finish",
	&"pulse": &"ghost_press_land",
	&"rush": &"foe_shield",
	&"clamp": &"foe_snap",
	&"vent": &"foe_war_cannon"
}
const CONTACT: Array[StringName] = [&"hit_metal", &"melee_claw", &"melee_zap", &"foe_winch_punch"]
const TELLS: Dictionary[StringName, StringName] = {
	&"shear": &"foe_snap_tell",
	&"mailshot": &"foe_cannon_charge",
	&"salvo": &"ghost_press_tell",
	&"drop": &"foe_pounce_tell",
	&"sweep": &"foe_winch_cable",
	&"sort": &"foe_lob_tell",
	&"clamp": &"foe_snap_tell",
	&"rush": &"foe_winch_tell",
	&"pulse": &"ghost_press_tell",
	&"vent": &"foe_cannon_charge"
}

var service: AudioService = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
var _clock: int = 0
var _sample: int = -1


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
	if d.tick != _sample and d.tick >= d.INTRO and not d.broken and not d.ended():
		_sample = d.tick
		_settle(d)
	for cue: StringName in d.cues:
		if cue in [&"win", &"loss"]:
			service.loops.set_on(&"boss_loop", false)
		if CUES.has(cue):
			var sound: StringName = _sound(d, cue)
			var pos: Vector2 = d.boss if cue in [&"tell", &"phase", &"break"] else d.player
			@warning_ignore("return_value_discarded")
			service.cue(sound, pos, _clock)


func _sound(d: DuelState3D, cue: StringName) -> StringName:
	if cue == &"tell":
		return TELLS.get(d.move.id, CUES[cue])
	if cue == &"impact" and d.tick >= d.INTRO:
		return RELEASE.get(d.move.id, CUES[cue])
	if d.gear and cue == &"cocked" and d.gear.id == &"sword":
		return &"servo"
	if d.gear and cue == &"hit" and d.gear.id != &"sword":
		return &"hit_metal"
	if cue == &"hit":
		return CONTACT[d.striking]
	return CUES[cue]


func _settle(d: DuelState3D) -> void:
	var sound: StringName
	match d.move.id:
		&"clamp":
			if -d.left == DuelPattern3D.CLOSE:
				sound = &"foe_snap_catch"
		&"rush":
			if -d.left == d.RUSH_TICKS + 2:
				sound = &"foe_winch_piston"
		&"pulse":
			if -d.left in [20, 39]:
				sound = &"foe_pounce_break"
		&"sweep":
			if -d.left == DuelPattern3D.SWING:
				sound = &"foe_snap_clap"
	if not sound.is_empty():
		@warning_ignore("return_value_discarded")
		service.cue(sound, d.boss, _clock)
