class_name MailSound
extends Node
## Two turbine fundamentals beat against a band of wind through the canopy.
## The city, weapons and score play through the game's existing mixer.

var _audio := AudioService.new(AudioTables.shipped(), 410)
var _turbine := AudioStreamPlayer.new()
var _hits: int
var _dodged: int


func _ready() -> void:
	add_child(_audio)
	_turbine.stream = _engine_loop()
	_turbine.bus = &"sfx"
	_turbine.volume_db = -17.
	add_child(_turbine)
	_turbine.play()
	_audio.loops.set_on(&"boss_loop", true, -6.4)
	_audio.loops.set_on(&"city_ambience", true, -13.6)


func update(f: MailFlight) -> void:
	var pitch := 1.174 + f.roll.strength() * .27 + f.bank.y * .097 + absf(f.bank.x) * .081
	_turbine.pitch_scale = pitch
	_turbine.volume_db = -17. + f.roll.strength() * 4.337
	_pilots(f)
	if f.roll.age == 0:
		_cue(&"ghost_seize", f.tick)
	if f.cannon == f.CYCLE:
		_cue(&"shot_gatling", f.tick)
	if _hits != f.landed:
		_hits = f.landed
		if f.landed % 3 == 0:
			_cue(&"hit_metal", f.tick)
	if _dodged != f.roll.landed:
		_dodged = f.roll.landed
		_cue(&"impact_perfect_thud", f.tick)
	if f.rack == f.RACK:
		_cue(&"foe_rocket", f.tick)
	if f.hurt == 30:
		_cue(&"impact_wreck_thud", f.tick)
	if not f.outcome.is_empty():
		_cue(&"ui_confirm" if f.cleared() else &"ui_back", f.tick)


func _pilots(f: MailFlight) -> void:
	for jet: MailInterceptor in f.squad:
		var pan := clampf((jet.p.x - f.p.x) * .163, -6., 6.)
		if jet.down == 1:
			_cue(&"blast", f.tick, pan)
		if jet.tell == jet.TELL:
			_cue(&"foe_cannon_charge", f.tick, pan)
		if jet.release:
			_cue(&"foe_war_cannon", f.tick, pan)
		if jet.pass_by == 21:
			_cue(&"ghost_lash", f.tick, pan)
	if f.ace_tick == f.tick:
		_cue(&"boss_stinger", f.tick)
		_audio.loops.set_on(&"boss_loop", true, -3.6)
	if f.tick == 8:
		_cue(&"ghost_lash", f.tick, -4.)


func _engine_loop() -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = 22050
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = 33075
	var data := PackedByteArray()
	@warning_ignore("return_value_discarded")
	data.resize(stream.loop_end * 2)
	var gust := .0
	var rumble := .0
	for i: int in stream.loop_end:
		var phase := i * TAU / stream.loop_end
		var noise := fposmod(sin(i * 616.4192) * 17179., 2.) - 1.
		gust = lerpf(gust, noise, .375)
		rumble = lerpf(rumble, noise, .091)
		var rotor := sin(phase * 131. + .741 * sin(phase * 7.)) + sin(phase * 136.)
		var hiss := sin(phase * 897. + .217 * sin(phase * 11.)) * .019
		var wind := (gust * .42 + rumble * 1.436) * (.8 + .14 * sin(phase * 2.))
		var fade := smoothstep(.0, 42., mini(i, stream.loop_end - i))
		var signal_level := clampf(rotor * .076 + wind + hiss, -.976, .976)
		data.encode_s16(i * 2, roundi(signal_level * fade * 31123.))
	stream.data = data
	return stream


func _cue(id: StringName, tick: int, pan: float = 0.) -> void:
	@warning_ignore("return_value_discarded")
	_audio.cue(id, Vector2(pan, 0.), tick)
