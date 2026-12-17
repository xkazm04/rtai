class_name CloudScore03
extends Node
## Cues are keyed to the same contact frames as the input window.
const WINDUP: Array[StringName] = [
	&"servo",
	&"ghost_press_tell",
	&"foe_shield",
	&"kronk_slam",
	&"foe_pounce_tell",
	&"servo_horn",
	&"foe_cannon_charge"
]
const RUSH: Array[StringName] = [&"servo", &"ghost_bolt", &"foe_winch_throw"]
const HIT: Array[StringName] = [&"shot_hand_cannon", &"ghost_lash", &"kronk_slam"]

var _audio := AudioService.new(AudioTables.shipped(), BossMusic.SEED)
var _step: int
var _cursor: int = -1
var _taps: int
var _phase: bool
var _hard: bool


func _ready() -> void:
	add_child(_audio)
	_audio.loops.set_on(&"engine_loop", true, -16.)
	_audio.loops.set_on(&"boss_loop", true, -4.)
	_audio.loops.set_pitch(&"engine_loop", 1.17)


func update(d: CloudBattle03) -> void:
	_step = d.tick
	if d.stage == d.Stage.CHOOSE:
		if _cursor != d.cursor:
			_play(&"ui_click")
		if _hard != d.flight.active:
			_hard = d.flight.active
			_play(&"servo_horn" if _hard else &"ui_back")
		_cursor = d.cursor
		if d.error == 35:
			_play(&"ui_back")
	elif d.stage == d.Stage.CAST:
		_act(d)
	elif d.age == 0:
		_audio.loops.set_on(&"boss_loop", false)
		_play(&"stance_finish" if d.finisher == &"win" else &"car_wreck")
	elif d.age == 29 and d.healed:
		_play(&"ui_confirm")
	elif d.age in [13, 34] and not d.healed and d.finisher == &"win":
		_play(&"impact_wreck_thud", 1.)
	elif d.age == 51 and d.finisher == &"win":
		_play(&"objective_ping")


func _act(d: CloudBattle03) -> void:
	var enemy: bool = d.actor == d.FOE
	if d.age == 0:
		_play(WINDUP[d.kind], 2. if enemy else -2.)
		if not enemy:
			_play(&"ui_confirm")
	if not _phase and d.angry:
		_phase = true
		_play(&"boss_stinger")
		_audio.loops.set_pitch(&"boss_loop", 1.054)
	if d.age == d.contact - 22:
		if enemy:
			_play(&"tazer_charge", 3.)
		elif d.kind != d.Action.COVER:
			_play(RUSH[d.actor], -2.)
	if _taps != d.taps:
		_taps = d.taps
		if d.perfect:
			_play(&"stance_parry" if enemy else &"impact_perfect_ring")
	if d.age > d.contact and CloudRifle03.report(d):
		_play(&"shot_assault_rifle", -2.)
	if d.age != d.contact:
		return
	if enemy:
		_play(&"impact_wreck_thud", -1.7)
		if d.flight.transfer != 0:
			_play(&"objective_ping" if d.flight.transfer > 0 else &"ghost_lash")
	elif d.kind == d.Action.SCRAP:
		_play(&"car_wreck", 2.)
		_play(HIT[d.actor], 2.)
	elif d.kind == d.Action.COVER:
		_play(&"stance_parry", -2.)
	elif d.kind == d.Action.LINK and d.actor == 1:
		_play(&"objective_ping", -3.)
	else:
		_play(HIT[d.actor], 3.)
		_play(&"hit_metal", 3.)


func _play(id: StringName, offset: float = 0.) -> void:
	@warning_ignore("return_value_discarded")
	_audio.cue(id, Vector2(offset, 0), _step)
