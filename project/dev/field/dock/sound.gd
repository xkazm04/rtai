extends Node
## Cues respect the shared mixer limits. Fire, metal contact and a rocket hit
## each speak once even if an entire squad acts in the same frame.
const R = DockPiece08.Role
const March = preload("res://dev/field/dock/march.gd")
var _service: AudioService
var _score: March


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		return
	_service = AudioService.new(AudioTables.shipped(), BossMusic.SEED)
	add_child(_service)
	_service.loops.set_on(&"city_ambience", true, -21.)
	_score = March.new()
	add_child(_score)


func sync(s: DockFront08) -> void:
	if not _service:
		return
	_score.sync(s)
	if (
		(s.issued >= 0 and s.issued + 1 == s.tick)
		or (s.ops.last_buy >= 0 and s.ops.last_buy + 1 == s.tick)
	):
		_play(&"ui_click", 640., s.tick)
	if s.ops.discharge + 1 == s.tick:
		_play(&"ghost_slam", s.ops.emp.x, s.tick)
	for shot: DockFire08.Volley in s.fire.traces:
		var age: int = s.tick - shot.start
		if not age:
			var cue: StringName = &"shot_cop_pistol" if shot.enemy else &"shot_rivet_rifle"
			if shot.blast:
				cue = &"foe_rocket" if shot.enemy else &"shot_gunner_cannon"
			_play(cue, shot.source.x, s.tick)
		elif age == shot.flight and shot.impact:
			_play(&"blast" if shot.blast else &"hit_metal", shot.dest.x, s.tick)


func _play(id: StringName, x: float, tick: int) -> void:
	@warning_ignore("return_value_discarded")
	_service.cue(id, Vector2((x - 640.) * .024, 15.), tick)
