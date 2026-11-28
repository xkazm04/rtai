class_name MatrixFacts
extends RefCounted
## Observe the real damage, melee contact and signature-kill stream. A block or overload
## can leave HP unchanged. Stage tick identifies the rendered step even during pilot.drive.

var session: GauntletSession
var victim: Fighter
var weapon: StringName
var contact: int = -1
var death: int = -1
var hp_before: float
var hp_after: float
var origin: Vector2
var contact_ground: Vector2
var direction: Vector2
var blocked: bool = false
var stagger: int = 0
var style: StringName = &""
var signature_id: StringName = &""
var death_kind: StringName = &""
var serial: int = -1
var settle: int = -1
var oil_drops: bool = false
var blood_drops: bool = false
var panic_motion: Vector2 = Vector2.ZERO
var last_body_motion: int = 0
var held: bool = false
var _prev: Vector2
var _mind: SquadMind
var _panic_signal: bool = false


func bind(s: GauntletSession, f: Fighter, w: StringName) -> void:
	session = s
	victim = f
	weapon = w
	hp_before = f.hp
	hp_after = f.hp
	_prev = f.pos
	origin = f.pos
	contact_ground = f.pos
	var arena: CombatArena = s.stage.arena
	_mind = arena.squad_ai.mind_for(f)
	@warning_ignore("return_value_discarded")
	arena.wounded.connect(_wounded)
	@warning_ignore("return_value_discarded")
	arena.kill_landed.connect(_killed)
	@warning_ignore("return_value_discarded")
	s.kills_hook.kills.killed.connect(_signature)


func _touch() -> void:
	if contact < 0:
		contact = session.stage.tick
		direction = session.stage.arena.hit_dir.normalized()
		origin = _prev
		contact_ground = victim.pos


func _wounded(f: Fighter, by: StringName) -> void:
	if victim == f and (by == weapon or by == MeleeLethal.BLOCK):
		_touch()
		blocked = blocked or by == MeleeLethal.BLOCK
		var areas: FightAreas = session.stage.arena.areas
		if by == &"flamethrower" and areas != null and not _panic_signal:
			# The driver can also load this probe against a revision predating recoil.
			_panic_signal = areas.has_signal(&"panicked")
			if _panic_signal:
				@warning_ignore("return_value_discarded")
				areas.connect(&"panicked", _panicked)


func _panicked(f: Fighter, travel: Vector2) -> void:
	if f == victim:
		panic_motion += travel


func _killed(f: Fighter, by: StringName, _dir: Vector2, _at: Vector2, kind: StringName) -> void:
	if victim != f:
		return
	_touch()
	death = session.stage.tick
	death_kind = kind
	if style == &"":
		style = &"generic"
	if by != weapon and by != &"burn":
		Log.warn("matrix", "death attributed to %s while holding %s" % [by, weapon])


func _signature(id: int, number: int, row: SignatureKill, _at: Vector2, _dir: Vector2) -> void:
	if victim.id == id:
		serial = number
		style = row.style
		signature_id = row.id


func observe() -> void:
	var arena: CombatArena = session.stage.arena
	var now: int = session.stage.tick
	if contact < 0 and session.pilot.melee.last_land_tick >= arena.tick - 1:
		_touch()  # Electric overload/shutdown can bypass wounded.
	if contact >= 0:
		if contact == now:
			hp_after = victim.hp
		var fx: FighterFx = arena.areas.effect(victim) if arena.areas != null else null
		held = _mind.stun_until > arena.tick
		if fx != null:
			held = held or fx.stun_ticks > 0 or fx.down_ticks > 0 or fx.rise_ticks > 0
			if not _panic_signal and weapon == &"flamethrower" and fx.burn_ticks > 0:
				panic_motion += victim.pos - _prev
		if _mind.shield != null and _mind.shield.block_tick >= arena.tick - 1:
			blocked = true
		stagger += int(held and victim.alive())
	if death >= 0:
		if not victim.pos.is_equal_approx(_prev):
			last_body_motion = now - death
		_observe_rest(now)
	_prev = victim.pos


func _observe_rest(now: int) -> void:
	var gibs: GibSim = session.kills_hook.kills.gibs
	if serial < 0 or settle >= 0 or not gibs.kill_of.has(serial):
		return
	for i: int in GibSim.CAPACITY:
		if gibs.kill_of[i] == serial and (gibs.wait[i] > 0 or not gibs.at_rest(i)):
			return
	settle = now - death


func readings(rig: CutRig) -> Dictionary:
	var delta_m: Vector2 = victim.pos - origin - panic_motion
	var body_delta: Vector2 = body_position() - origin
	if victim.alive() and rig != null and rig.react != null:
		body_delta += rig.react.last_carry / SimConst.PX_PER_M
	return {
		"contact_tick": contact,
		"death_tick": death,
		"hp_before": hp_before,
		"hp_after": hp_after,
		"hp_final": victim.hp,
		"damage": hp_before - hp_after,
		"hit_direction": [direction.x, direction.y],
		"knockback_m": delta_m.length(),
		"knockback_vector_m": [delta_m.x, delta_m.y],
		"burn_panic_vector_m": [panic_motion.x, panic_motion.y],
		"along_hit_cos": _cosine(delta_m),
		"body_travel_m": body_delta.length(),
		"body_along_hit_cos": _cosine(body_delta),
		"blocked": blocked,
		"death_style": style,
		"signature_id": signature_id,
		"death_kind": death_kind,
		"metal_spray_observed": oil_drops,
		"blood_spray_observed": blood_drops,
	}


## Follow the body once it travels past the first 0.35 m of shove.
func crop_focus() -> Vector2:
	var body: Vector2 = body_position()
	return body - (body - contact_ground).limit_length(0.35)


func body_position() -> Vector2:
	if serial < 0:
		return victim.pos
	var gibs: GibSim = session.kills_hook.kills.gibs
	var sum: Vector2 = Vector2.ZERO
	var count: int = 0
	for i: int in GibSim.CAPACITY:
		var p: int = gibs.piece[i]
		if gibs.kill_of[i] == serial and p < SignatureKill.KIT and p != SignatureKill.HAT:
			sum += gibs.pos[i]
			count += 1
	return sum / float(count) if count > 0 else victim.pos


func settled() -> Variant:
	if death < 0:
		return null
	if serial >= 0 and session.kills_hook.kills.gibs.kill_of.has(serial):
		return settle if settle >= 0 else null
	return last_body_motion


func _cosine(travel: Vector2) -> Variant:
	if travel.is_zero_approx() or direction.is_zero_approx():
		return null
	return travel.normalized().dot(direction)
