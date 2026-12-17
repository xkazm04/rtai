class_name ServoArm3D
extends RefCounted
## An equipped weapon is an action clock. Counters, movement and Ghost remain
## independent of its magazine, cooling or recovery. A miss still costs a use.
var id: StringName
var spec: ServoSpec3D.Weapon
var reply := ServoReply3D.new()
var stroke: ServoSpec3D.Stroke
var units: int
var reload: int
var focus: int
var precise: bool
var shots: int
var impacts: int
var focus_hits: int
var reloads: int
var bounced: int = -100
var breached: int = -100
var _warm: int
var _regain: int


func _init(key: StringName) -> void:
	id = key
	spec = ServoSpec3D.book().weapons[key]
	units = spec.capacity
	stroke = spec.strokes[0]
	focus = ServoSpec3D.book().focus


func age(d: DuelFighter3D) -> int:
	return stroke.duration - d.swing if d.swing else -1


func wind(d: DuelFighter3D) -> void:
	focus = mini(focus + 1, ServoSpec3D.book().focus)
	if reload:
		reload -= 1
		if not reload:
			units = spec.capacity
			d.cues.append(&"cocked")
	if d.swing:
		_warm = 5
		return
	_warm = maxi(0, _warm - 1)
	if id == &"pistol" or units >= spec.capacity or not units:
		return
	_regain += 1
	if _regain >= (6 if id == &"machine_gun" else 14):
		units += 1
		_regain = 0


func attack(d: DuelFighter3D, aim: Vector2, start: bool) -> void:
	if start and units:
		_begin(d)
	if not d.swing:
		return
	var beat: int = age(d)
	if id == &"sword" and beat < stroke.contact and d.distance() > 2.76:
		d.player += aim * (.29 if d.combo == 3 else .25)
	if beat != stroke.contact:
		return
	units -= 1
	shots += 1
	_regain = 0
	focus = 0
	d.cues.append(&"slash" if id == &"sword" else (&"fire" if id == &"pistol" else &"spray"))
	if units == 0:
		reload = spec.reload
		reloads += 1
		d.cues.append(&"empty")
	if d.distance() <= spec.reach:
		_land(d)


func _begin(d: DuelFighter3D) -> void:
	d.combo = 1
	if id == &"machine_gun" and _warm:
		d.combo = 2
	if id == &"sword":
		d.combo = clampi(1 + spec.capacity - units, 1, 3)
	stroke = spec.strokes[d.combo - 1]
	d.swing = stroke.duration
	precise = id == &"pistol" and focus >= ServoSpec3D.book().focus
	if id == &"sword":
		d.cues.append(&"draw")


func _land(d: DuelFighter3D) -> void:
	var vault: bool = id == &"sword" and d.height() > 1.
	var guarded: bool = reply.guard(d)
	if guarded and not (d.riposte or precise or vault or d.combo == 3):
		reply.blocked += 1
		bounced = d.tick
		d.cues.append(&"clang")
		if id != &"machine_gun":
			d.freeze = 2
		return
	if guarded:
		reply.pierced += 1
		breached = d.tick
		d.cues.append(&"pierce")
	var damage: int = stroke.damage
	var stress: int = stroke.stress
	if precise:
		focus_hits += 1
		damage += ServoSpec3D.book().bonus
		stress += 7
	elif vault:
		damage += 19
		stress += 4
	if d.riposte:
		damage += 31
		stress += 18
		d.riposte = 0
		d.cues.append(&"punish")
	impacts += 1
	if not d.broken:
		reply.struck(d)
	d.hit(damage, stress, 1 if id == &"machine_gun" else 5)
	d.striking = d.combo
	_response(d, stress)


func _response(d: DuelFighter3D, stress: int) -> void:
	if d.broken or d.hull <= 0 or stress >= 14:
		return
	if id == &"machine_gun":
		d.freeze = 0
		d.weight = .11
		d.recoil = 8
	elif id == &"pistol":
		d.freeze = 3 if precise else 1
		d.weight = .71 if precise else .36
